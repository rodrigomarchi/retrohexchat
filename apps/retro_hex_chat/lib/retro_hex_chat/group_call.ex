defmodule RetroHexChat.GroupCall do
  @moduledoc """
  Public API for the channel-scoped group call bounded context.
  """
  use Gettext, backend: RetroHexChat.Gettext

  require Logger

  alias RetroHexChat.Channels
  alias RetroHexChat.Channels.Membership
  alias RetroHexChat.Observability

  alias RetroHexChat.GroupCall.{
    Audit,
    Config,
    Policy,
    Queries,
    RateLimiter,
    Registry,
    RoomServer,
    RoomSupervisor
  }

  alias RetroHexChat.GroupCall.Schema.{Participant, Room, Track}
  alias RetroHexChat.Topics

  @pubsub RetroHexChat.PubSub

  @type actor :: %{
          required(:user_id) => integer(),
          required(:nickname) => String.t()
        }

  @spec create_channel_call(String.t(), actor(), keyword()) ::
          {:ok, %{room: Room.t(), token: String.t()}} | {:error, String.t()}
  def create_channel_call(channel_name, actor, opts \\ []) do
    observe_group_call([:create], %{"chat.channel" => channel_name}, fn ->
      do_create_channel_call(channel_name, actor, opts)
    end)
  end

  defp do_create_channel_call(channel_name, actor, opts) do
    config = Config.from_application_env()

    with :ok <- check_enabled(config),
         :ok <- RateLimiter.check_create_rate(actor.user_id),
         {:ok, channel_state} <- Channels.Server.get_state(channel_name),
         membership = Membership.from_members(channel_state.members),
         :ok <-
           Policy.can_create_channel_call?(
             actor.user_id,
             actor.nickname,
             channel_name,
             membership
           ),
         {:ok, room} <- insert_channel_room(channel_name, actor, config, opts),
         {:ok, _pid} <- ensure_room_server(room) do
      broadcast_channel_call_started(room)
      {:ok, %{room: room, token: room.token}}
    else
      # Two members opening the same channel's call at once both pass the
      # "no active room" check; the unique index lets one insert through, and
      # the other belongs in that room, not in front of an error.
      {:error, %Ecto.Changeset{errors: [channel_name: _taken]}} ->
        case active_room_for_channel(channel_name) do
          nil -> {:error, dgettext("group_call", "Could not create group call")}
          room -> {:ok, %{room: room, token: room.token}}
        end

      {:error, %Ecto.Changeset{} = changeset} ->
        Logger.warning("Group call room insert failed: #{inspect(changeset.errors)}")
        {:error, dgettext("group_call", "Could not create group call")}

      {:error, {:already_started, _pid}} ->
        case active_room_for_channel(channel_name) do
          nil -> {:error, dgettext("group_call", "Could not start group call")}
          room -> {:ok, %{room: room, token: room.token}}
        end

      {:error, :not_found} ->
        {:error, dgettext("group_call", "Channel not found")}

      {:error, {:rate_limited, seconds}} ->
        {:error,
         dngettext(
           "group_call",
           "Group call rate limit reached. Try again in %{count} second.",
           "Group call rate limit reached. Try again in %{count} seconds.",
           seconds
         )}

      {:error, reason} when is_binary(reason) ->
        {:error, reason}

      {:error, reason} ->
        {:error, inspect(reason)}
    end
  end

  @doc """
  The channel's live room, or a new one, and which of the two it was.

  Opening a conference is the act that creates it, because the address has to
  exist before the card carrying it can be written. `created?` is what the
  caller needs and cannot ask afterwards: a second person opening a channel
  that already has a room lands in the same room, and must not mint a second
  address for it.
  """
  @spec get_or_create_channel_call(String.t(), actor()) ::
          {:ok, %{room: Room.t(), token: String.t(), created?: boolean()}} | {:error, String.t()}
  def get_or_create_channel_call(channel_name, actor) do
    case active_room_for_channel(channel_name) do
      nil ->
        with {:ok, %{room: room, token: token}} <- create_channel_call(channel_name, actor) do
          {:ok, %{room: room, token: token, created?: true}}
        end

      room ->
        {:ok, %{room: room, token: room.token, created?: false}}
    end
  end

  @spec ensure_room_server(Room.t()) :: {:ok, pid()} | {:error, term()}
  def ensure_room_server(%Room{} = room) do
    case Registry.lookup_room({:room, room.token}) do
      {:ok, pid} ->
        {:ok, pid}

      {:error, :not_found} ->
        case RoomSupervisor.start_child(room.token) do
          {:ok, pid} -> {:ok, pid}
          {:error, {:already_started, pid}} -> {:ok, pid}
          other -> other
        end
    end
  end

  @spec ensure_room_server(String.t()) :: {:ok, pid()} | {:error, :not_found | term()}
  def ensure_room_server(token) do
    case Queries.get_room_by_token(token) do
      nil -> {:error, :not_found}
      room -> ensure_room_server(room)
    end
  end

  @spec join_call(String.t(), actor(), pid(), map(), map()) ::
          {:ok, map()} | {:error, term()}
  def join_call(token, actor, signal_pid, client_info \\ %{}, media_constraints \\ %{}) do
    observe_group_call([:join], media_metadata(media_constraints), fn ->
      with {:ok, _pid} <- ensure_room_server(token) do
        RoomServer.join(token, actor, signal_pid, client_info, media_constraints)
      end
    end)
  end

  @spec rejoin_call(String.t(), actor(), integer() | nil, pid(), map(), map()) ::
          {:ok, map()} | {:error, term()}
  def rejoin_call(
        token,
        actor,
        previous_participant_id,
        signal_pid,
        client_info \\ %{},
        media_constraints \\ %{}
      ) do
    observe_group_call([:join], media_metadata(media_constraints), fn ->
      with {:ok, _pid} <- ensure_room_server(token) do
        RoomServer.rejoin(
          token,
          actor,
          previous_participant_id,
          signal_pid,
          client_info,
          media_constraints
        )
      end
    end)
  end

  @spec leave_call(String.t(), integer(), String.t()) :: :ok | {:error, term()}
  def leave_call(token, participant_id, reason \\ "left") do
    observe_group_call(
      [:leave],
      %{"group_call.participant.id" => participant_id, reason: normalize_reason(reason)},
      fn ->
        with {:ok, _pid} <- ensure_room_server(token) do
          RoomServer.leave(token, participant_id, reason)
        end
      end
    )
  end

  @spec disconnect_call(String.t(), integer(), pid(), String.t()) :: :ok | {:error, term()}
  def disconnect_call(token, participant_id, signal_pid, reason \\ "channel_closed") do
    observe_group_call(
      [:leave],
      %{"group_call.participant.id" => participant_id, reason: normalize_reason(reason)},
      fn ->
        with {:ok, _pid} <- ensure_room_server(token) do
          disconnect_or_already_gone(token, participant_id, signal_pid, reason)
        end
      end
    )
  end

  # A closing channel tells its room that it is gone, and the room may have
  # gone first: the last peer leaving empties it, and an empty room shuts
  # itself down, so the call lands on a process already on its way out. That
  # exit is the outcome the caller asked for — the participant is not in the
  # room, because the room is not there — and crashing the channel over it
  # logged two GenServer terminations every time a conference ended.
  #
  # Only an orderly shutdown counts. Any other exit is a fault and still
  # propagates, because a room that dies for a reason nobody planned is exactly
  # what this must not swallow.
  @spec disconnect_or_already_gone(String.t(), integer(), pid(), String.t()) ::
          :ok | {:error, term()}
  defp disconnect_or_already_gone(token, participant_id, signal_pid, reason) do
    RoomServer.disconnect(token, participant_id, signal_pid, reason)
  catch
    :exit, {shutdown, {GenServer, :call, _args}}
    when shutdown in [:normal, :noproc, :shutdown] ->
      :ok
  end

  @spec answer(String.t(), integer(), String.t(), String.t() | nil) :: :ok | {:error, term()}
  def answer(token, participant_id, sdp_answer, offer_id \\ nil) do
    observe_group_call(
      [:signaling, :answer],
      %{"group_call.participant.id" => participant_id},
      fn ->
        with {:ok, _pid} <- ensure_room_server(token) do
          RoomServer.apply_answer(token, participant_id, sdp_answer, offer_id)
        end
      end
    )
  end

  @spec add_ice_candidate(String.t(), integer(), map()) :: :ok | {:error, term()}
  def add_ice_candidate(token, participant_id, candidate) do
    observe_group_call(
      [:signaling, :ice_candidate],
      %{
        "group_call.participant.id" => participant_id
      },
      fn ->
        with {:ok, _pid} <- ensure_room_server(token) do
          RoomServer.add_ice_candidate(token, participant_id, candidate)
        end
      end
    )
  end

  @spec request_offer(String.t(), integer()) :: :ok | {:error, term()}
  def request_offer(token, participant_id) do
    observe_group_call(
      [:signaling, :offer_request],
      %{
        "group_call.participant.id" => participant_id
      },
      fn ->
        with {:ok, _pid} <- ensure_room_server(token) do
          RoomServer.request_offer(token, participant_id)
        end
      end
    )
  end

  @spec set_media_state(String.t(), integer(), map()) :: :ok | {:error, term()}
  def set_media_state(token, participant_id, media_state) do
    observe_group_call([:media, :state], media_metadata(media_state), fn ->
      with {:ok, _pid} <- ensure_room_server(token) do
        RoomServer.set_media_state(token, participant_id, media_state)
      end
    end)
  end

  @spec set_screen_share_state(String.t(), integer(), boolean(), map()) ::
          {:ok, map()} | {:error, term()}
  def set_screen_share_state(token, participant_id, active?, screen_info \\ %{}) do
    observe_group_call(
      [:media, :screen_share],
      %{
        "group_call.participant.id" => participant_id,
        enabled: active?
      },
      fn ->
        with {:ok, _pid} <- ensure_room_server(token) do
          RoomServer.set_screen_share_state(token, participant_id, active?, screen_info)
        end
      end
    )
  end

  @spec close_call(String.t(), actor(), String.t()) :: :ok | {:error, term()}
  def close_call(token, actor, reason \\ "moderation") do
    observe_group_call([:moderation, :close], %{reason: normalize_reason(reason)}, fn ->
      with {:ok, _pid} <- ensure_room_server(token) do
        RoomServer.close(token, actor, reason)
      end
    end)
  end

  @spec kick_participant(String.t(), actor(), integer()) :: :ok | {:error, term()}
  def kick_participant(token, actor, participant_id) do
    observe_group_call(
      [:moderation, :kick],
      %{"group_call.participant.id" => participant_id},
      fn ->
        with {:ok, _pid} <- ensure_room_server(token) do
          RoomServer.kick_participant(token, actor, participant_id)
        end
      end
    )
  end

  @spec force_kick_participant(String.t(), actor(), integer(), String.t()) ::
          :ok | {:error, term()}
  def force_kick_participant(token, actor, participant_id, reason \\ "kicked") do
    observe_group_call(
      [:moderation, :force_kick],
      %{"group_call.participant.id" => participant_id, reason: normalize_reason(reason)},
      fn ->
        with {:ok, _pid} <- ensure_room_server(token) do
          RoomServer.force_kick_participant(token, actor, participant_id, reason)
        end
      end
    )
  end

  @spec mute_participant(String.t(), actor(), integer()) ::
          {:ok, Participant.t()} | {:error, term()}
  def mute_participant(token, actor, participant_id) do
    set_participant_media(token, actor, participant_id, :audio, false)
  end

  @spec unmute_participant(String.t(), actor(), integer()) ::
          {:ok, Participant.t()} | {:error, term()}
  def unmute_participant(token, actor, participant_id) do
    set_participant_media(token, actor, participant_id, :audio, true)
  end

  @spec block_participant_video(String.t(), actor(), integer()) ::
          {:ok, Participant.t()} | {:error, term()}
  def block_participant_video(token, actor, participant_id) do
    set_participant_media(token, actor, participant_id, :video, false)
  end

  @spec unblock_participant_video(String.t(), actor(), integer()) ::
          {:ok, Participant.t()} | {:error, term()}
  def unblock_participant_video(token, actor, participant_id) do
    set_participant_media(token, actor, participant_id, :video, true)
  end

  @spec block_participant_screen_share(String.t(), actor(), integer()) ::
          {:ok, Participant.t()} | {:error, term()}
  def block_participant_screen_share(token, actor, participant_id) do
    set_participant_media(token, actor, participant_id, :screen_share, false)
  end

  @spec unblock_participant_screen_share(String.t(), actor(), integer()) ::
          {:ok, Participant.t()} | {:error, term()}
  def unblock_participant_screen_share(token, actor, participant_id) do
    set_participant_media(token, actor, participant_id, :screen_share, true)
  end

  @spec mute_all_participants(String.t(), actor()) :: {:ok, map()} | {:error, term()}
  def mute_all_participants(token, actor) do
    set_all_participants_media(token, actor, :audio, false)
  end

  @spec block_all_participant_videos(String.t(), actor()) :: {:ok, map()} | {:error, term()}
  def block_all_participant_videos(token, actor) do
    set_all_participants_media(token, actor, :video, false)
  end

  @spec lock_call(String.t(), actor()) :: {:ok, map()} | {:error, term()}
  def lock_call(token, actor) do
    set_call_lock(token, actor, true)
  end

  @spec unlock_call(String.t(), actor()) :: {:ok, map()} | {:error, term()}
  def unlock_call(token, actor) do
    set_call_lock(token, actor, false)
  end

  @spec set_hand_raised(String.t(), actor(), integer(), boolean()) ::
          {:ok, Participant.t()} | {:error, term()}
  def set_hand_raised(token, actor, participant_id, raised?) do
    observe_group_call(
      [:moderation, :hand_raise],
      %{
        "group_call.participant.id" => participant_id,
        enabled: raised?
      },
      fn ->
        with {:ok, _pid} <- ensure_room_server(token) do
          RoomServer.set_hand_raised(token, actor, participant_id, raised?)
        end
      end
    )
  end

  @spec allow_participant_speak(String.t(), actor(), integer()) ::
          {:ok, Participant.t()} | {:error, term()}
  def allow_participant_speak(token, actor, participant_id) do
    observe_group_call(
      [:moderation, :allow_speak],
      %{
        "group_call.participant.id" => participant_id
      },
      fn ->
        with {:ok, _pid} <- ensure_room_server(token) do
          RoomServer.allow_participant_speak(token, actor, participant_id)
        end
      end
    )
  end

  @spec send_reaction(String.t(), actor(), integer(), String.t()) ::
          {:ok, map()} | {:error, term()}
  def send_reaction(token, actor, participant_id, reaction) do
    observe_group_call(
      [:reaction, :send],
      %{
        "group_call.participant.id" => participant_id,
        reaction: normalize_reason(reaction)
      },
      fn ->
        with {:ok, _pid} <- ensure_room_server(token),
             :ok <- RateLimiter.check_reaction_rate(token, actor.user_id) do
          RoomServer.send_reaction(token, actor, participant_id, reaction)
        end
      end
    )
  end

  @spec get_summary(String.t()) :: {:ok, map()} | {:error, :not_found}
  def get_summary(token), do: summary_or_rows(RoomServer.summary(token), token)

  @doc """
  The summary every reader of the channel needs — who is in, who waits, which
  tracks flow — without the stats only the call's own panel reads.
  """
  @spec get_channel_summary(String.t()) :: {:ok, map()} | {:error, :not_found}
  def get_channel_summary(token), do: summary_or_rows(RoomServer.channel_summary(token), token)

  defp summary_or_rows(answer, token) do
    case answer do
      {:ok, _summary} = ok ->
        ok

      {:error, :not_found} ->
        with {:ok, room} <- get_room(token) do
          participants = Queries.list_active_participants(room.id)
          tracks = Queries.list_active_tracks(room.id)

          {:ok,
           %{
             room: %{
               id: room.id,
               token: room.token,
               channel_name: room.channel_name,
               status: room.status,
               max_participants: room.max_participants,
               metadata: room.metadata,
               inserted_at: room.inserted_at,
               opened_at: room.opened_at,
               activated_at: room.activated_at
             },
             participants: participants,
             pending_participants: [],
             tracks: tracks,
             server_stats: persisted_server_stats(room, participants, tracks)
           }}
        end
    end
  end

  @spec create_room(map()) :: {:ok, Room.t()} | {:error, Ecto.Changeset.t()}
  defdelegate create_room(attrs), to: Queries, as: :insert_room

  @spec get_room(String.t()) :: {:ok, Room.t()} | {:error, :not_found}
  def get_room(token) do
    case Queries.get_room_by_token(token) do
      nil -> {:error, :not_found}
      room -> {:ok, room}
    end
  end

  @doc """
  Whether the room is holding a seat for this nickname: they are in it, or
  their tab went and the reconnect window is still open. A locked room lets
  them back in; the lock is for newcomers.
  """
  @spec seat_held?(Room.t(), String.t()) :: boolean()
  def seat_held?(%Room{id: room_id}, nickname) when is_binary(nickname),
    do: Queries.get_active_participant(room_id, nickname) != nil

  @spec active_room_for_channel(String.t()) :: Room.t() | nil
  defdelegate active_room_for_channel(channel_name), to: Queries, as: :get_active_room_for_channel

  @doc "The live room of each of these channels, in one query."
  @spec active_rooms_for_channels([String.t()]) :: %{String.t() => Room.t()}
  defdelegate active_rooms_for_channels(channel_names), to: Queries

  @spec active_room_exists?(String.t()) :: boolean()
  defdelegate active_room_exists?(channel_name), to: Queries

  @spec update_room_status(Room.t(), String.t(), map()) ::
          {:ok, Room.t()} | {:error, Ecto.Changeset.t()}
  defdelegate update_room_status(room, new_status, extra_attrs \\ %{}), to: Queries

  @spec add_participant(map()) :: {:ok, Participant.t()} | {:error, Ecto.Changeset.t()}
  defdelegate add_participant(attrs), to: Queries, as: :insert_participant

  @spec active_participant(integer(), String.t()) :: Participant.t() | nil
  defdelegate active_participant(room_id, nickname), to: Queries, as: :get_active_participant

  @spec list_active_participants(integer()) :: [Participant.t()]
  defdelegate list_active_participants(room_id), to: Queries

  @spec count_visitors(integer()) :: non_neg_integer()
  defdelegate count_visitors(room_id), to: Queries

  @spec update_participant_status(Participant.t(), String.t(), map()) ::
          {:ok, Participant.t()} | {:error, Ecto.Changeset.t()}
  defdelegate update_participant_status(participant, new_status, extra_attrs \\ %{}), to: Queries

  @spec add_track(map()) :: {:ok, Track.t()} | {:error, Ecto.Changeset.t()}
  defdelegate add_track(attrs), to: Queries, as: :insert_track

  @spec list_active_tracks(integer()) :: [Track.t()]
  defdelegate list_active_tracks(room_id), to: Queries

  @spec update_track_status(Track.t(), String.t(), map()) ::
          {:ok, Track.t()} | {:error, Ecto.Changeset.t()}
  defdelegate update_track_status(track, new_status, extra_attrs \\ %{}), to: Queries

  defp set_participant_media(token, actor, participant_id, kind, enabled?) do
    observe_group_call(
      [:moderation, :participant_media],
      %{
        "group_call.participant.id" => participant_id,
        media_kind: kind,
        enabled: enabled?
      },
      fn ->
        with {:ok, _pid} <- ensure_room_server(token) do
          update_participant_media(token, actor, participant_id, kind, enabled?)
        end
      end
    )
  end

  defp update_participant_media(token, actor, participant_id, :audio, enabled?) do
    RoomServer.set_participant_audio(token, actor, participant_id, enabled?)
  end

  defp update_participant_media(token, actor, participant_id, :video, enabled?) do
    RoomServer.set_participant_video(token, actor, participant_id, enabled?)
  end

  defp update_participant_media(token, actor, participant_id, :screen_share, enabled?) do
    RoomServer.set_participant_screen_share(token, actor, participant_id, enabled?)
  end

  defp set_all_participants_media(token, actor, kind, enabled?) do
    observe_group_call(
      [:moderation, :all_participant_media],
      %{
        media_kind: kind,
        enabled: enabled?
      },
      fn ->
        with {:ok, _pid} <- ensure_room_server(token) do
          RoomServer.set_all_participants_media(token, actor, kind, enabled?)
        end
      end
    )
  end

  defp set_call_lock(token, actor, locked?) do
    observe_group_call([:moderation, :lock], %{enabled: locked?}, fn ->
      with {:ok, _pid} <- ensure_room_server(token) do
        RoomServer.set_locked(token, actor, locked?)
      end
    end)
  end

  defp observe_group_call(operation, metadata, fun) when is_list(operation) do
    Observability.span([:retro_hex_chat, :group_call] ++ operation, metadata, fun)
  end

  defp media_metadata(media) when is_map(media) do
    %{
      audio: truthy?(Map.get(media, "audio") || Map.get(media, :audio)),
      video: truthy?(Map.get(media, "video") || Map.get(media, :video)),
      screen: truthy?(Map.get(media, "screen") || Map.get(media, :screen))
    }
  end

  defp media_metadata(_media), do: %{}

  defp truthy?(value) when value in [true, "true", 1, "1"], do: true
  defp truthy?(_value), do: false

  defp normalize_reason(reason) when is_atom(reason), do: Atom.to_string(reason)
  defp normalize_reason(reason) when is_binary(reason), do: String.slice(reason, 0, 40)
  defp normalize_reason(_reason), do: "unknown"

  defp persisted_server_stats(room, participants, tracks) do
    %{
      updated_at_ms: System.os_time(:millisecond),
      room: %{
        status: room.status,
        max_participants: room.max_participants,
        participant_count: length(participants),
        pending_count: 0,
        track_count: length(tracks),
        audio_track_count: Enum.count(tracks, &(&1.kind == "audio")),
        video_track_count: Enum.count(tracks, &(&1.kind == "video")),
        screen_track_count: Enum.count(tracks, &(&1.kind == "video" and &1.source == "screen"))
      },
      peers: [],
      totals: %{
        peer_count: 0,
        connected_peer_count: 0,
        connecting_peer_count: 0,
        failed_peer_count: 0,
        inbound_track_count: 0,
        outbound_peer_count: 0,
        subscriber_count: 0,
        inbound_packets: 0,
        inbound_bytes: 0,
        outbound_packets: 0,
        outbound_bytes: 0,
        nack_count: 0,
        pli_count: 0,
        candidate_pair_count: 0,
        nominated_pair_count: 0,
        valid_pair_count: 0,
        ice_packets_sent: 0,
        ice_packets_received: 0,
        ice_bytes_sent: 0,
        ice_bytes_received: 0
      }
    }
  end

  defp check_enabled(%{enabled?: true}), do: :ok
  defp check_enabled(_config), do: {:error, dgettext("group_call", "Group calls are disabled")}

  defp insert_channel_room(channel_name, actor, config, opts) do
    token = Keyword.get_lazy(opts, :token, &generate_token/0)
    title = Keyword.get(opts, :title)
    now = DateTime.utc_now()

    Queries.insert_room(%{
      token: token,
      channel_name: channel_name,
      creator_id: actor.user_id,
      creator_nick: actor.nickname,
      title: title,
      status: "open",
      max_participants: config.max_participants,
      media_policy: %{"audio" => true, "video" => true},
      codec_policy: %{"audio" => "opus", "video" => "vp8"},
      ice_policy: %{"transport_policy" => Atom.to_string(config.ice_transport_policy)},
      metadata:
        Audit.append(%{}, :conference_started, %{
          actor: actor.nickname,
          channel: channel_name
        }),
      opened_at: now,
      last_activity_at: now
    })
  end

  defp generate_token do
    32
    |> :crypto.strong_rand_bytes()
    |> Base.url_encode64(padding: false)
  end

  defp broadcast_channel_call_started(room) do
    Observability.span(
      [:retro_hex_chat, :group_call, :broadcast],
      %{"chat.channel" => room.channel_name, event: "group_call_started"},
      fn ->
        Phoenix.PubSub.broadcast(@pubsub, Topics.channel_calls(room.channel_name), {
          :group_call_started,
          %{
            channel: room.channel_name,
            token: room.token,
            event: Audit.last_event(room.metadata)
          }
        })
      end
    )
  end
end
