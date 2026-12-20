defmodule RetroHexChat.Channels.Server do
  @moduledoc """
  GenServer managing state for a single IRC channel.
  Process-per-channel architecture (Constitution III).

  Each channel gets its own process that tracks membership, modes,
  bans, and topic. All mutations go through this process to ensure
  serialized access to channel state.
  """
  use Gettext, backend: RetroHexChat.Gettext
  use GenServer, restart: :transient

  require Logger

  alias RetroHexChat.Channels.{
    Categories,
    Directory,
    Events,
    Masks,
    Membership,
    Memberships,
    Modes,
    Mutes,
    Pins,
    Policy,
    Queries,
    Registry,
    ScheduledEvents,
    Snapshots
  }

  alias RetroHexChat.Channels.Supervisor, as: ChannelSupervisor
  alias RetroHexChat.Chat
  alias RetroHexChat.Chat.{Attachments, Content, MessageFacts, SendOptions}
  alias RetroHexChat.Locales
  alias RetroHexChat.Nickname
  alias RetroHexChat.Notifications
  alias RetroHexChat.Observability
  alias RetroHexChat.Repo
  alias RetroHexChat.Services.ChanServ
  alias RetroHexChat.Services.Policy, as: ServicesPolicy
  alias RetroHexChat.Services.Queries, as: ServiceQueries
  alias RetroHexChat.Topics

  @type state :: %{
          name: String.t(),
          topic: String.t(),
          topic_set_by: String.t() | nil,
          topic_set_at: DateTime.t() | nil,
          locale: String.t() | nil,
          category: String.t() | nil,
          membership: Membership.t(),
          modes: Modes.t(),
          bans: MapSet.t(String.t()),
          ban_exceptions: MapSet.t(String.t()),
          invite_exceptions: MapSet.t(String.t()),
          channel_mutes: MapSet.t(String.t()),
          registered: boolean(),
          created_at: DateTime.t(),
          join_timestamps: [DateTime.t()],
          last_activity_touched_at: DateTime.t() | nil,
          watchers: %{pid() => {reference(), String.t()}},
          guests: %{String.t() => {String.t(), pos_integer()}}
        }

  @pubsub RetroHexChat.PubSub

  # What a founder draws beside the channel's name: its language and its
  # category, both kept on the registration row.
  @badges [:locale, :category]

  # ──────────────────────────────────────────────────────────────
  # Public API
  # ──────────────────────────────────────────────────────────────

  @spec start_link(String.t()) :: GenServer.on_start()
  def start_link(channel_name) do
    GenServer.start_link(__MODULE__, channel_name, name: Registry.via_tuple(channel_name))
  end

  @doc """
  Join a channel. The first user to join becomes owner.
  Returns `{:ok, state_map}` on success.
  """
  @spec join(String.t(), String.t(), String.t() | nil, keyword()) ::
          {:ok, map()} | {:error, String.t()}
  def join(channel_name, nickname, password \\ nil, opts \\ []) do
    identified = Keyword.get(opts, :identified, false)
    bot = Keyword.get(opts, :bot, false)

    Observability.span(
      [:retro_hex_chat, :channels, :membership, :join],
      %{"chat.channel" => channel_name, identified: identified, bot: bot},
      fn -> GenServer.call(via(channel_name), {:join, nickname, password, identified, bot}) end
    )
  end

  @doc """
  Leave a channel. If the channel becomes empty and is not registered,
  the process will stop itself.
  """
  @spec part(String.t(), String.t(), String.t() | nil) :: :ok | {:error, String.t()}
  def part(channel_name, nickname, reason \\ nil) do
    Observability.span(
      [:retro_hex_chat, :channels, :membership, :part],
      %{"chat.channel" => channel_name, has_reason: is_binary(reason) and reason != ""},
      fn ->
        try do
          case Registry.lookup(channel_name) do
            {:ok, pid} -> GenServer.call(pid, {:part, nickname, reason})
            {:error, :not_found} -> {:error, dgettext("channels", "Channel not found")}
          end
        catch
          :exit, _reason -> {:error, dgettext("channels", "Channel not found")}
        end
      end
    )
  end

  @doc """
  Send a message to the channel. The message is broadcast via PubSub.

  On success returns `{:ok, id}` with the persisted message id, so a caller can
  render an optimistic row keyed by the same id the PubSub echo will carry — the
  echo then updates that row in place instead of appending a duplicate.
  """
  @spec send_message(
          String.t(),
          String.t(),
          String.t(),
          atom() | String.t() | keyword(),
          keyword()
        ) ::
          {:ok, term()} | {:error, String.t()}
  def send_message(channel_name, nickname, content, type_or_opts \\ :message, opts \\ [])

  def send_message(channel_name, nickname, content, type_or_opts, opts)
      when is_list(type_or_opts) and opts == [] do
    send_message(channel_name, nickname, content, :message, type_or_opts)
  end

  def send_message(channel_name, nickname, content, type, opts) do
    type = normalize_send_type(type)

    Observability.span(
      [:retro_hex_chat, :chat, :message, :send],
      message_metadata(type, content, opts, %{"chat.channel" => channel_name}),
      fn -> GenServer.call(via(channel_name), {:send_message, nickname, content, type, opts}) end
    )
  end

  @doc """
  Get the current state of a channel.

  A channel nobody is left in stops on its own, so it can be found and then be
  gone before it answers. That is the same answer as never finding it; any
  other failure still fails.
  """
  @spec get_state(String.t()) :: {:ok, map()} | {:error, :not_found}
  def get_state(channel_name) do
    case Registry.lookup(channel_name) do
      {:ok, _pid} -> published_or_asked(channel_name)
      {:error, :not_found} -> {:error, :not_found}
    end
  catch
    :exit, {reason, {GenServer, :call, _args}} when reason in [:noproc, :normal, :shutdown] ->
      {:error, :not_found}

    :exit, {{:shutdown, _detail}, {GenServer, :call, _args}} ->
      {:error, :not_found}
  end

  @doc """
  Set channel modes. Requires appropriate privilege level.
  """
  @spec set_mode(String.t(), String.t(), String.t(), [String.t()]) ::
          :ok | {:error, String.t()}
  def set_mode(channel_name, nickname, mode_string, params \\ []) do
    Observability.span(
      [:retro_hex_chat, :channels, :mode, :set],
      %{
        "chat.channel" => channel_name,
        "irc.mode" => mode_string,
        parameter_count: length(params)
      },
      fn -> GenServer.call(via(channel_name), {:set_mode, nickname, mode_string, params}) end
    )
  end

  @doc """
  Kick a user from the channel. Requires sufficient rank.
  """
  @spec kick(String.t(), String.t(), String.t(), String.t() | nil) ::
          :ok | {:error, String.t()}
  def kick(channel_name, operator_nick, target_nick, reason \\ nil) do
    Observability.span(
      [:retro_hex_chat, :channels, :moderation, :kick],
      %{"chat.channel" => channel_name, has_reason: is_binary(reason) and reason != ""},
      fn -> GenServer.call(via(channel_name), {:kick, operator_nick, target_nick, reason}) end
    )
  end

  @doc """
  Ban a user from the channel. Requires operator or owner.
  """
  @spec ban(String.t(), String.t(), String.t(), String.t() | nil) ::
          :ok | {:error, String.t()}
  def ban(channel_name, operator_nick, target_nick, reason \\ nil) do
    Observability.span(
      [:retro_hex_chat, :channels, :moderation, :ban],
      %{"chat.channel" => channel_name, has_reason: is_binary(reason) and reason != ""},
      fn -> GenServer.call(via(channel_name), {:ban, operator_nick, target_nick, reason}) end
    )
  end

  @doc """
  Rename a user in the channel membership (for nick changes).
  """
  @spec rename_user(String.t(), String.t(), String.t()) :: :ok
  def rename_user(channel_name, old_nick, new_nick) do
    GenServer.call(via(channel_name), {:rename_user, old_nick, new_nick})
  end

  @doc """
  Set the channel topic. Respects topic_lock mode.
  """
  @spec set_topic(String.t(), String.t(), String.t()) :: :ok | {:error, String.t()}
  def set_topic(channel_name, nickname, topic) do
    Observability.span(
      [:retro_hex_chat, :channels, :topic, :set],
      %{"chat.channel" => channel_name, topic_size_bytes: byte_size(topic)},
      fn -> GenServer.call(via(channel_name), {:set_topic, nickname, topic}) end
    )
  end

  @doc """
  Keeps a message in view for the channel. Requires operator privilege.

  Goes through the channel process because the membership lives there: whether
  somebody may pin is a question about this channel right now, and the process
  is the only thing that knows.
  """
  @spec pin_message(String.t(), String.t(), integer()) :: :ok | {:error, String.t()}
  def pin_message(channel_name, nickname, message_id) do
    Observability.span(
      [:retro_hex_chat, :channels, :pin, :set],
      %{"chat.channel" => channel_name},
      fn -> GenServer.call(via(channel_name), {:pin_message, nickname, message_id}) end
    )
  end

  @doc """
  Whether `nickname` may react to a line of this channel.

  Adding a reaction follows the rule for speaking, with one difference: it
  always needs a seat in the room, even where outside messages are allowed. A
  moderated room asks for voice, and a member the operators muted is muted
  here too. Taking one's own reaction back (`:remove`) only needs the seat —
  nobody is kept stuck behind an answer they no longer mean.

  Goes through the channel process because the membership, the modes and the
  mutes all live there.
  """
  @spec can_react?(String.t(), String.t(), :add | :remove) :: :ok | {:error, String.t()}
  def can_react?(channel_name, nickname, intent \\ :add) do
    case Registry.lookup(channel_name) do
      {:ok, pid} -> GenServer.call(pid, {:can_react, nickname, intent})
      {:error, :not_found} -> {:error, dgettext("channels", "You are not in this channel")}
    end
  catch
    # The room stopped before or while answering: nobody is in it.
    :exit, {reason, {GenServer, :call, _args}} when reason in [:noproc, :normal, :shutdown] ->
      {:error, dgettext("channels", "You are not in this channel")}

    :exit, {{:shutdown, _detail}, {GenServer, :call, _args}} ->
      {:error, dgettext("channels", "You are not in this channel")}

    # A timeout or a crash is not an empty room; the reader is told it failed.
    :exit, reason ->
      Logger.error("Reaction check failed for #{channel_name}: #{inspect(reason)}")
      {:error, dgettext("channels", "The channel did not answer. Try again.")}
  end

  @doc """
  Sets the language the channel is spoken in, or clears it with `nil`.
  Founder only, so only a registered channel has one.

  Goes through the channel process because the language is drawn beside the
  channel's name wherever it is listed: the room, its tab on every member's
  screen and the channel list all have to hear about it.
  """
  @spec set_locale(String.t(), String.t(), String.t() | nil) :: :ok | {:error, String.t()}
  def set_locale(channel_name, nickname, locale) do
    with {:ok, locale} <- offered_locale(locale) do
      set_badge(channel_name, :locale, nickname, locale)
    end
  end

  @doc """
  Sets what the channel is about — one of `RetroHexChat.Channels.Categories`
  — or clears it with `nil`. Founder only, and told to every screen that
  draws the channel's name, as its language is.
  """
  @spec set_category(String.t(), String.t(), String.t() | nil) :: :ok | {:error, String.t()}
  def set_category(channel_name, nickname, category) do
    with {:ok, category} <- offered_category(category) do
      set_badge(channel_name, :category, nickname, category)
    end
  end

  defp set_badge(channel_name, key, nickname, value) do
    case Registry.lookup(channel_name) do
      {:ok, pid} -> GenServer.call(pid, {:set_badge, key, nickname, value})
      {:error, :not_found} -> {:error, dgettext("channels", "Channel not found")}
    end
  catch
    :exit, {:noproc, _call} ->
      {:error, dgettext("channels", "Channel not found")}

    :exit, reason ->
      Logger.error("Channel #{key} change failed for #{channel_name}: #{inspect(reason)}")
      {:error, dgettext("channels", "The channel did not answer. Try again.")}
  end

  defp offered_category(nil), do: {:ok, nil}

  defp offered_category(category) do
    case Categories.normalize(category) do
      nil -> {:error, dgettext("channels", "Unknown category: %{code}", code: category)}
      code -> {:ok, code}
    end
  end

  # Only a language the chat speaks, however it was written; nil clears it.
  defp offered_locale(nil), do: {:ok, nil}

  defp offered_locale(locale) do
    case Locales.normalize(locale) do
      nil -> {:error, dgettext("channels", "Unknown language: %{code}", code: locale)}
      code -> {:ok, code}
    end
  end

  @doc """
  Puts something on the channel's calendar and tells the room.

  Requires operator privilege, checked here rather than at the command: whether
  somebody may schedule is a question about this channel right now.
  """
  @spec schedule_event(String.t(), String.t(), map()) ::
          {:ok, map()} | {:error, String.t()}
  def schedule_event(channel_name, nickname, attrs) do
    Observability.span(
      [:retro_hex_chat, :channels, :events, :schedule],
      %{"chat.channel" => channel_name},
      fn -> GenServer.call(via(channel_name), {:schedule_event, nickname, attrs}) end
    )
  end

  @doc "Calls off something on the calendar. The operator who runs the channel, or whoever scheduled it."
  @spec cancel_event(String.t(), String.t(), integer()) :: {:ok, map()} | {:error, String.t()}
  def cancel_event(channel_name, nickname, event_id) do
    Observability.span(
      [:retro_hex_chat, :channels, :events, :cancel],
      %{"chat.channel" => channel_name},
      fn -> GenServer.call(via(channel_name), {:cancel_event, nickname, event_id}) end
    )
  end

  @doc "Stops keeping a message in view. Requires operator privilege."
  @spec unpin_message(String.t(), String.t(), integer()) :: :ok | {:error, String.t()}
  def unpin_message(channel_name, nickname, message_id) do
    Observability.span(
      [:retro_hex_chat, :channels, :pin, :remove],
      %{"chat.channel" => channel_name},
      fn -> GenServer.call(via(channel_name), {:unpin_message, nickname, message_id}) end
    )
  end

  @doc "Add a ban exception. Requires operator privilege."
  @spec add_ban_exception(String.t(), String.t(), String.t()) :: :ok | {:error, String.t()}
  def add_ban_exception(channel_name, operator_nick, target_nick) do
    GenServer.call(via(channel_name), {:add_ban_exception, operator_nick, target_nick})
  end

  @doc "Remove a ban exception. Requires operator privilege."
  @spec remove_ban_exception(String.t(), String.t(), String.t()) :: :ok | {:error, String.t()}
  def remove_ban_exception(channel_name, operator_nick, target_nick) do
    GenServer.call(via(channel_name), {:remove_ban_exception, operator_nick, target_nick})
  end

  @doc "Add an invite exception. Requires operator privilege."
  @spec add_invite_exception(String.t(), String.t(), String.t()) :: :ok | {:error, String.t()}
  def add_invite_exception(channel_name, operator_nick, target_nick) do
    GenServer.call(via(channel_name), {:add_invite_exception, operator_nick, target_nick})
  end

  @doc "Remove an invite exception. Requires operator privilege."
  @spec remove_invite_exception(String.t(), String.t(), String.t()) :: :ok | {:error, String.t()}
  def remove_invite_exception(channel_name, operator_nick, target_nick) do
    GenServer.call(via(channel_name), {:remove_invite_exception, operator_nick, target_nick})
  end

  @doc "Remove a ban (unban). Requires operator privilege."
  @spec unban(String.t(), String.t(), String.t()) :: :ok | {:error, String.t()}
  def unban(channel_name, operator_nick, target_nick) do
    GenServer.call(via(channel_name), {:unban, operator_nick, target_nick})
  end

  @doc "Knock on an invite-only channel. Channel must be +i and not +K."
  @spec knock(String.t(), String.t(), String.t() | nil) :: :ok | {:error, String.t()}
  def knock(channel_name, nickname, message \\ nil) do
    GenServer.call(via(channel_name), {:knock, nickname, message})
  end

  @doc "Set the welcome message for a channel."
  @spec set_welcome(String.t(), String.t(), String.t()) :: :ok | {:error, String.t()}
  def set_welcome(channel_name, message, set_by) do
    GenServer.call(via(channel_name), {:set_welcome, message, set_by})
  end

  @doc "Clear the welcome message for a channel."
  @spec clear_welcome(String.t(), String.t()) :: :ok | {:error, String.t()}
  def clear_welcome(channel_name, cleared_by) do
    GenServer.call(via(channel_name), {:clear_welcome, cleared_by})
  end

  @doc "Get the welcome message for a channel."
  @spec get_welcome(String.t()) :: {:ok, %{message: String.t(), set_by: String.t()}} | {:ok, nil}
  def get_welcome(channel_name) do
    case get_state(channel_name) do
      {:ok, state} -> {:ok, state.welcome_message}
      {:error, :not_found} -> {:ok, nil}
    end
  end

  @doc "Mute a user in the channel. Requires operator privilege."
  @spec channel_mute(String.t(), String.t(), String.t(), non_neg_integer() | :permanent) ::
          :ok | {:error, String.t()}
  def channel_mute(channel_name, operator_nick, target_nick, duration \\ :permanent) do
    GenServer.call(via(channel_name), {:channel_mute, operator_nick, target_nick, duration})
  end

  @doc "Unmute a user in the channel. Requires operator privilege."
  @spec channel_unmute(String.t(), String.t(), String.t()) :: :ok | {:error, String.t()}
  def channel_unmute(channel_name, operator_nick, target_nick) do
    GenServer.call(via(channel_name), {:channel_unmute, operator_nick, target_nick})
  end

  @doc false
  @spec apply_channel_mute_expired(String.t(), String.t(), pos_integer()) :: :ok
  def apply_channel_mute_expired(channel_name, target_nick, mute_id) do
    case Registry.lookup(channel_name) do
      {:ok, pid} -> GenServer.call(pid, {:channel_mute_expired, mute_id, target_nick})
      {:error, :not_found} -> :ok
    end
  catch
    :exit, _reason -> :ok
  end

  @doc "Transfer channel ownership to another member."
  @spec transfer_ownership(String.t(), String.t(), String.t()) :: :ok | {:error, String.t()}
  def transfer_ownership(channel_name, current_owner, new_owner) do
    GenServer.call(via(channel_name), {:transfer_ownership, current_owner, new_owner})
  end

  @doc "Mark a live channel process as registered after ChanServ registration."
  @spec mark_registered(String.t()) :: :ok | {:error, String.t()}
  def mark_registered(channel_name) do
    case Registry.lookup(channel_name) do
      {:ok, pid} -> GenServer.call(pid, :mark_registered)
      {:error, :not_found} -> {:error, dgettext("channels", "Channel not found")}
    end
  catch
    :exit, _reason -> {:error, dgettext("channels", "Channel not found")}
  end

  @doc """
  Tells a running channel its registration was dropped: what only a registered
  channel keeps — its language among them — goes with it.
  """
  @spec mark_unregistered(String.t()) :: :ok | {:error, String.t()}
  def mark_unregistered(channel_name) do
    case Registry.lookup(channel_name) do
      {:ok, pid} -> GenServer.call(pid, :mark_unregistered)
      {:error, :not_found} -> :ok
    end
  catch
    :exit, _reason -> :ok
  end

  # Read from the channel's published snapshot (`Snapshots`) — never queued
  # behind the lines the channel is writing. A channel still starting has none
  # yet, and is asked.
  defp published_or_asked(channel_name) do
    case Snapshots.get(channel_name) do
      {:ok, snapshot} -> {:ok, snapshot}
      :none -> {:ok, GenServer.call(via(channel_name), :get_state)}
    end
  end

  @doc "The channel every chat opens on — a member's first join, a visitor's first look."
  @spec default_channel() :: String.t()
  def default_channel, do: Application.get_env(:retro_hex_chat, :default_channel, "#lobby")

  @doc """
  Let `pid` — a visitor without an account — watch the channel as `guest_name`.

  A watcher is listed apart from the members, under its guest name — once, and
  counted once, however many of its tabs watch under that name — and never
  joins: it is not in the member list, holds no role, broadcasts no join and
  cannot speak. The channel monitors it, so a watcher whose process ends drops
  off the list without saying goodbye — and a room nobody registered stays up
  while somebody is watching it, stopping when the last member and the last
  watcher are both gone.

  A registered channel nobody has entered since the node started has no process
  yet, and watching starts it; so does the default channel, which is where
  every visitor lands. Any other channel without a process does not exist, and
  watching never brings one into being. A channel a stranger may not see
  (`Modes.watchable?/1`) refuses.
  """
  @spec watch(String.t(), pid(), String.t()) ::
          {:ok, map()} | {:error, :not_found | :not_watchable}
  def watch(channel_name, pid, guest_name)
      when is_binary(channel_name) and is_pid(pid) and is_binary(guest_name) do
    Observability.span(
      [:retro_hex_chat, :channels, :visitor, :watch],
      %{"chat.channel" => channel_name},
      fn ->
        try do
          with {:ok, channel_pid} <- watchable_process(channel_name) do
            GenServer.call(channel_pid, {:watch, pid, guest_name})
          end
        catch
          :exit, _reason -> {:error, :not_found}
        end
      end
    )
  end

  @doc "Stop counting `pid` as watching the channel. A no-op when it was not."
  @spec unwatch(String.t(), pid()) :: :ok
  def unwatch(channel_name, pid) when is_binary(channel_name) and is_pid(pid) do
    Observability.span(
      [:retro_hex_chat, :channels, :visitor, :unwatch],
      %{"chat.channel" => channel_name},
      fn ->
        try do
          case Registry.lookup(channel_name) do
            {:ok, channel_pid} -> GenServer.call(channel_pid, {:unwatch, pid})
            {:error, :not_found} -> :ok
          end
        catch
          :exit, _reason -> :ok
        end
      end
    )
  end

  defp watchable_process(channel_name) do
    with {:error, :not_found} <- Registry.lookup(channel_name),
         true <- startable_for_watching?(channel_name),
         {:ok, pid} <- ChannelSupervisor.ensure_started(channel_name) do
      {:ok, pid}
    else
      {:ok, pid} -> {:ok, pid}
      _not_startable -> {:error, :not_found}
    end
  end

  defp startable_for_watching?(channel_name) do
    channel_name == default_channel() or
      ServiceQueries.find_registered_channel(channel_name) != nil
  end

  # ──────────────────────────────────────────────────────────────
  # GenServer Callbacks
  # ──────────────────────────────────────────────────────────────

  @impl true
  def init(channel_name) do
    state = %{
      name: channel_name,
      topic: "",
      topic_set_by: nil,
      topic_set_at: nil,
      locale: nil,
      category: nil,
      membership: Membership.new(),
      modes: Modes.new(),
      bans: MapSet.new(),
      ban_exceptions: MapSet.new(),
      invite_exceptions: MapSet.new(),
      registered: false,
      created_at: DateTime.utc_now(),
      join_timestamps: [],
      channel_mutes: MapSet.new(),
      welcome_message: nil,
      last_activity_touched_at: nil,
      watchers: %{},
      # The watchers' names, each with how many of its tabs watch: a visitor
      # reading in several tabs is several watchers and one guest.
      guests: %{},
      # What the last published snapshot was built from (`publish_snapshot/1`).
      published: nil
    }

    {:ok,
     state
     |> load_persisted_state()
     |> load_channel_mutes()
     |> load_welcome_message()
     |> refresh_directory()}
  end

  @impl true
  def handle_call({:join, nickname, password, identified, bot}, _from, state) do
    with :ok <- check_not_banned(state, nickname),
         :ok <- check_not_member(state, nickname),
         :ok <-
           (if bot do
              :ok
            else
              Policy.can_join?(
                state.modes,
                state.membership,
                password,
                nickname,
                state.invite_exceptions,
                identified
              )
            end),
         :ok <- if(bot, do: :ok, else: check_join_throttle(state)) do
      role = if bot, do: :bot, else: determine_join_role(state, nickname, identified)
      new_membership = Membership.add(state.membership, nickname, role)
      new_timestamps = [DateTime.utc_now() | state.join_timestamps]
      new_state = %{state | membership: new_membership, join_timestamps: new_timestamps}

      broadcast(
        state.name,
        {:user_joined, %{channel: state.name, nickname: nickname, role: role}}
      )

      new_state = maybe_touch_activity(new_state)
      reply_with_state(new_state)
    else
      {:error, _} = err -> reply(err, state)
    end
  end

  # Backwards-compatible 4-arg join (no bot flag)
  def handle_call({:join, nickname, password, identified}, _from, state)
      when is_boolean(identified) do
    handle_call({:join, nickname, password, identified, false}, {:join_compat, nil}, state)
  end

  # Backwards-compatible 3-arg join (no identified flag)
  def handle_call({:join, nickname, password}, _from, state) do
    handle_call({:join, nickname, password, false, false}, {:join_compat, nil}, state)
  end

  def handle_call({:part, nickname, reason}, _from, state) do
    if Membership.member?(state.membership, nickname) do
      new_membership = Membership.remove(state.membership, nickname)
      new_state = %{state | membership: new_membership}

      broadcast(
        state.name,
        {:user_left, %{channel: state.name, nickname: nickname, reason: reason}}
      )

      membership_lost(state.name, nickname, "channel_part")

      if abandoned?(new_state) do
        {:stop, :normal, :ok, new_state}
      else
        reply(:ok, new_state)
      end
    else
      reply({:error, dgettext("channels", "Not in channel")}, state)
    end
  end

  def handle_call({:send_message, nickname, content, type, opts}, _from, state) do
    Observability.span(
      [:retro_hex_chat, :chat, :message, :handle],
      message_metadata(type, content, opts, %{"chat.channel" => state.name}),
      fn -> do_handle_send_message(nickname, content, type, opts, state) end
    )
  end

  # Backward compat: old 4-element tuple without opts
  def handle_call({:send_message, nickname, content, type}, from, state) do
    handle_call({:send_message, nickname, content, type, []}, from, state)
  end

  def handle_call({:can_react, nickname, :remove}, _from, state) do
    {:reply, seated(state, nickname), state}
  end

  def handle_call({:can_react, nickname, :add}, _from, state) do
    result =
      with :ok <- seated(state, nickname),
           :ok <- voiced_if_moderated(state, nickname) do
        check_channel_mute(state, nickname)
      end

    {:reply, result, state}
  end

  def handle_call(:get_state, _from, state) do
    reply_published(state)
  end

  def handle_call({:watch, pid, guest_name}, _from, state) do
    cond do
      not Modes.watchable?(state.modes) ->
        reply({:error, :not_watchable}, state)

      Map.has_key?(state.watchers, pid) ->
        reply_with_state(state)

      true ->
        watcher = {Process.monitor(pid), guest_name}

        new_state = %{
          state
          | watchers: Map.put(state.watchers, pid, watcher),
            guests: add_guest(state.guests, guest_name)
        }

        maybe_broadcast_arrival(state, new_state, guest_name)
        reply_with_state(new_state)
    end
  end

  def handle_call({:unwatch, pid}, _from, state) do
    new_state = drop_watcher(state, pid)

    if abandoned?(new_state),
      do: {:stop, :normal, :ok, new_state},
      else: reply(:ok, new_state)
  end

  def handle_call({:set_mode, nickname, mode_string, params}, _from, state) do
    params = show_user_mode_targets(state, mode_string, params)

    {ban_ops, clean_mode_string, clean_params} =
      extract_ban_operations(mode_string, params)

    with :ok <- check_mode_permissions(state.membership, nickname, mode_string, params),
         {:ok, new_state} <- apply_ban_operations(ban_ops, nickname, state),
         {:ok, new_membership} <-
           apply_user_modes(new_state.membership, nickname, clean_mode_string, clean_params),
         {:ok, new_modes} <-
           Modes.apply_changes(new_state.modes, clean_mode_string, clean_params) do
      new_state =
        close_watch_unless_watchable(%{new_state | modes: new_modes, membership: new_membership})

      maybe_persist_channel_settings(new_state)

      Events.emit_mode_changed(state.name, mode_string, nickname)

      broadcast(
        state.name,
        {:mode_changed,
         %{
           channel: state.name,
           nickname: nickname,
           mode_string: mode_string,
           params: params,
           modes: Modes.to_string(new_state.modes)
         }}
      )

      reply(:ok, new_state)
    else
      {:error, _} = err -> reply(err, state)
    end
  end

  def handle_call({:kick, actor_nick, target_nick, reason}, _from, state) do
    case Policy.can_kick?(state.membership, actor_nick, target_nick) do
      :ok ->
        target_nick = as_shown(state, target_nick)
        new_membership = Membership.remove(state.membership, target_nick)
        new_state = %{state | membership: new_membership}

        broadcast(
          state.name,
          {:user_kicked,
           %{
             channel: state.name,
             operator: actor_nick,
             target: target_nick,
             reason: reason
           }}
        )

        membership_lost(state.name, target_nick, "channel_kick")

        if abandoned?(new_state) do
          {:stop, :normal, :ok, new_state}
        else
          reply(:ok, new_state)
        end

      {:error, _} = err ->
        reply(err, state)
    end
  end

  def handle_call({:ban, actor_nick, target_nick, reason}, _from, state) do
    case Policy.can_ban?(state.membership, actor_nick, target_nick) do
      :ok ->
        target_nick = as_shown(state, target_nick)
        new_bans = Nickname.put(state.bans, target_nick)
        new_state = %{state | bans: new_bans}

        maybe_persist_ban(:add, state.name, target_nick, actor_nick, reason, state)

        broadcast(
          state.name,
          {:user_banned,
           %{
             channel: state.name,
             operator: actor_nick,
             target: target_nick,
             reason: reason
           }}
        )

        new_state =
          eject_ban_matches(new_state, actor_nick, target_nick, dgettext("channels", "Banned"))

        reply(:ok, new_state)

      {:error, _} = err ->
        reply(err, state)
    end
  end

  def handle_call({:rename_user, old_nick, new_nick}, _from, state) do
    new_membership = Membership.rename(state.membership, old_nick, new_nick)
    reply(:ok, %{state | membership: new_membership})
  end

  def handle_call({:pin_message, nickname, message_id}, _from, state) do
    with :ok <- Policy.can_pin?(state.membership, nickname),
         {:ok, _pin} <- Pins.pin(state.name, message_id, nickname) do
      announce_pins(state.name)
      reply(:ok, state)
    else
      {:error, _reason} = error -> reply(error, state)
    end
  end

  def handle_call({:schedule_event, nickname, attrs}, _from, state) do
    with :ok <- Policy.can_schedule_event?(state.membership, nickname),
         {:ok, event} <- ScheduledEvents.create(state.name, nickname, attrs) do
      event = announce_event(state, nickname, event)
      card = ScheduledEvents.card(event)

      broadcast(state.name, {:event_scheduled, card})
      reply({:ok, card}, state)
    else
      {:error, reason} -> reply({:error, reason}, state)
    end
  end

  def handle_call({:cancel_event, nickname, event_id}, _from, state) do
    with :ok <- may_cancel_event?(state, nickname, event_id),
         {:ok, event} <- ScheduledEvents.cancel(event_id, cancel_actor(event_id, nickname)) do
      card = ScheduledEvents.card(event)

      broadcast(state.name, {:event_cancelled, card})
      reply({:ok, card}, state)
    else
      {:error, reason} -> reply({:error, reason}, state)
    end
  end

  def handle_call({:unpin_message, nickname, message_id}, _from, state) do
    case Policy.can_pin?(state.membership, nickname) do
      :ok ->
        Pins.unpin(state.name, message_id)
        announce_pins(state.name)
        reply(:ok, state)

      {:error, _reason} = error ->
        reply(error, state)
    end
  end

  def handle_call({:set_topic, nickname, topic}, _from, state) do
    case Policy.can_change_topic?(state.modes, state.membership, nickname) do
      :ok ->
        now = DateTime.utc_now()

        new_state = %{
          state
          | topic: topic,
            topic_set_by: nickname,
            topic_set_at: now
        }

        maybe_persist_channel_settings(new_state)

        Events.emit_topic_changed(state.name, topic, nickname)

        broadcast(
          state.name,
          {:topic_changed,
           %{
             channel: state.name,
             nickname: nickname,
             topic: topic,
             set_at: now
           }}
        )

        reply(:ok, new_state)

      {:error, _} = err ->
        reply(err, state)
    end
  end

  def handle_call({:add_ban_exception, operator_nick, target_nick}, _from, state),
    do: change_exception(state, :ban_exception, :add, operator_nick, target_nick)

  def handle_call({:remove_ban_exception, operator_nick, target_nick}, _from, state),
    do: change_exception(state, :ban_exception, :remove, operator_nick, target_nick)

  def handle_call({:add_invite_exception, operator_nick, target_nick}, _from, state),
    do: change_exception(state, :invite_exception, :add, operator_nick, target_nick)

  def handle_call({:remove_invite_exception, operator_nick, target_nick}, _from, state),
    do: change_exception(state, :invite_exception, :remove, operator_nick, target_nick)

  def handle_call({:unban, operator_nick, target_nick}, _from, state) do
    if Policy.operator?(state.membership, operator_nick) do
      new_bans = Nickname.delete(state.bans, target_nick)
      new_state = %{state | bans: new_bans}

      maybe_persist_ban(:remove, state.name, target_nick, operator_nick, nil, state)

      broadcast(
        state.name,
        {:user_unbanned, %{channel: state.name, operator: operator_nick, target: target_nick}}
      )

      reply(:ok, new_state)
    else
      reply(
        {:error, dgettext("channels", "You must be a channel operator to unban users")},
        state
      )
    end
  end

  def handle_call({:set_welcome, message, set_by}, _from, state) do
    welcome = %{message: message, set_by: set_by}
    new_state = %{state | welcome_message: welcome}

    try do
      ServiceQueries.upsert_welcome_message(state.name, message, set_by)
    rescue
      e -> Logger.warning("Failed to persist welcome for #{state.name}: #{inspect(e)}")
    end

    broadcast(
      state.name,
      {:welcome_changed, %{channel: state.name, message: message, set_by: set_by}}
    )

    reply(:ok, new_state)
  end

  def handle_call({:clear_welcome, _cleared_by}, _from, state) do
    new_state = %{state | welcome_message: nil}

    try do
      ServiceQueries.delete_welcome_message(state.name)
    rescue
      e -> Logger.warning("Failed to clear welcome for #{state.name}: #{inspect(e)}")
    end

    broadcast(
      state.name,
      {:welcome_changed, %{channel: state.name, message: nil, set_by: nil}}
    )

    reply(:ok, new_state)
  end

  # The row may already say what language the room speaks and what it is
  # about — a Retro Games channel is written with both — so the badges come
  # from it.
  def handle_call(:mark_registered, _from, state) do
    new_state = %{state | registered: true}
    maybe_persist_channel_settings(new_state)
    row = ServiceQueries.find_registered_channel(state.name)

    new_state =
      Enum.reduce(@badges, new_state, &put_badge(&2, &1, row && Map.get(row, &1), nil))

    reply(:ok, new_state)
  end

  def handle_call(:mark_unregistered, _from, state) do
    new_state = Enum.reduce(@badges, %{state | registered: false}, &put_badge(&2, &1, nil, nil))
    reply(:ok, new_state)
  end

  def handle_call({:set_badge, key, nickname, value}, _from, state) when key in @badges do
    with :ok <- identified?(nickname, key),
         :ok <- founder?(state.name, nickname, key) do
      ServiceQueries.update_registered_channel_settings(state.name, [{key, value}])
      reply(:ok, put_badge(state, key, value, nickname))
    else
      {:error, reason} -> reply({:error, reason}, state)
    end
  end

  def handle_call({:knock, nickname, message}, _from, state) do
    cond do
      not Modes.invite_only?(state.modes) ->
        reply({:error, dgettext("channels", "Channel is not invite-only")}, state)

      Modes.no_knock?(state.modes) ->
        reply({:error, dgettext("channels", "Knocking is disabled for this channel")}, state)

      Masks.matches_any?(state.bans, nickname) and
          not Masks.matches_any?(state.ban_exceptions, nickname) ->
        reply({:error, dgettext("channels", "You are banned from that channel")}, state)

      Membership.member?(state.membership, nickname) ->
        reply({:error, dgettext("channels", "You are already in that channel")}, state)

      true ->
        broadcast(
          state.name,
          {:knock, %{nickname: nickname, channel: state.name, message: message}}
        )

        reply(:ok, state)
    end
  end

  def handle_call({:channel_mute, operator_nick, target_nick, duration}, _from, state) do
    with {:ok, op_role} <- Membership.role(state.membership, operator_nick),
         true <- Membership.rank(op_role) >= Membership.rank(:half_operator),
         {:ok, _} <- Membership.role(state.membership, target_nick),
         true <-
           Membership.rank(op_role) >
             Membership.rank(elem(Membership.role(state.membership, target_nick), 1)),
         {:ok, mute} <- Mutes.mute(state.name, operator_nick, target_nick, duration) do
      new_mutes = Nickname.put(state.channel_mutes, mute.target_nickname)
      new_state = %{state | channel_mutes: new_mutes}

      broadcast(
        state.name,
        {:user_channel_muted, %{target: mute.target_nickname, channel: state.name}}
      )

      reply(:ok, new_state)
    else
      {:error, :not_member} ->
        reply({:error, dgettext("channels", "User is not in channel")}, state)

      false ->
        reply({:error, dgettext("channels", "Insufficient privileges")}, state)

      {:error, reason} ->
        Logger.warning("Failed to persist channel mute for #{state.name}: #{inspect(reason)}")
        reply({:error, dgettext("channels", "Could not persist channel mute")}, state)
    end
  end

  def handle_call({:channel_unmute, operator_nick, target_nick}, _from, state) do
    with {:ok, op_role} <- Membership.role(state.membership, operator_nick),
         true <- Membership.rank(op_role) >= Membership.rank(:half_operator),
         {:ok, _summary} <- Mutes.revoke_active(state.name, target_nick, operator_nick) do
      new_mutes = Nickname.delete(state.channel_mutes, target_nick)
      new_state = %{state | channel_mutes: new_mutes}

      broadcast(state.name, {:user_channel_unmuted, %{target: target_nick, channel: state.name}})
      reply(:ok, new_state)
    else
      {:error, :not_member} ->
        reply({:error, dgettext("channels", "Insufficient privileges")}, state)

      false ->
        reply({:error, dgettext("channels", "Insufficient privileges")}, state)

      {:error, reason} ->
        Logger.warning("Failed to persist channel unmute for #{state.name}: #{inspect(reason)}")
        reply({:error, dgettext("channels", "Could not persist channel unmute")}, state)
    end
  end

  def handle_call({:transfer_ownership, current_owner, new_owner}, _from, state) do
    with {:ok, :owner} <- Membership.role(state.membership, current_owner),
         {:ok, _} <- Membership.role(state.membership, new_owner) do
      new_membership =
        state.membership
        |> Membership.set_role(current_owner, :operator)
        |> Membership.set_role(new_owner, :owner)

      new_state = %{state | membership: new_membership}

      broadcast(
        state.name,
        {:mode_changed,
         %{
           nickname: current_owner,
           mode_string: "+q",
           modes: Modes.to_string(state.modes),
           params: [new_owner],
           channel: state.name
         }}
      )

      broadcast(
        state.name,
        {:mode_changed,
         %{
           nickname: current_owner,
           mode_string: "-q",
           modes: Modes.to_string(state.modes),
           params: [current_owner],
           channel: state.name
         }}
      )

      broadcast(
        state.name,
        {:mode_changed,
         %{
           nickname: current_owner,
           mode_string: "+o",
           modes: Modes.to_string(state.modes),
           params: [current_owner],
           channel: state.name
         }}
      )

      reply(:ok, new_state)
    else
      {:ok, _role} ->
        reply(
          {:error, dgettext("channels", "Only the channel owner can transfer ownership")},
          state
        )

      {:error, :not_member} ->
        reply({:error, dgettext("channels", "User is not in channel")}, state)
    end
  end

  def handle_call({:channel_mute_expired, _mute_id, target_nick}, _from, state) do
    if Nickname.member?(state.channel_mutes, target_nick) do
      new_state = %{state | channel_mutes: Nickname.delete(state.channel_mutes, target_nick)}
      broadcast(state.name, {:user_channel_unmuted, %{target: target_nick, channel: state.name}})
      reply(:ok, new_state)
    else
      reply(:ok, state)
    end
  end

  # ──────────────────────────────────────────────────────────────
  # Private Helpers
  # ──────────────────────────────────────────────────────────────

  # `/op alice` aimed at AlIcE: every parameter of a mode made only of user
  # flags is a member, and is announced as they spell it. Any other mode keeps
  # its parameters untouched — a key or a limit is not a nickname.
  defp show_user_mode_targets(state, mode_string, params) do
    if Regex.match?(~r/^[+-][qohv]+$/, mode_string),
      do: Enum.map(params, &as_shown(state, &1)),
      else: params
  end

  # The spelling a member chose, for a nickname typed in any case; a nickname
  # nobody here has is shown as it was typed.
  defp as_shown(state, nickname) do
    case Membership.display(state.membership, nickname) do
      {:ok, shown} -> shown
      {:error, :not_member} -> nickname
    end
  end

  defp do_handle_send_message(nickname, content, type, opts, state) do
    requested_format = SendOptions.content_format(opts)
    attachment_ids = SendOptions.attachment_ids(opts)

    with :ok <- Content.validate_message(content, requested_format, attachment_ids),
         :ok <- Policy.can_speak?(state.modes, state.membership, nickname),
         :ok <- check_channel_mute(state, nickname),
         {:ok, msg, id, timestamp} <-
           persist_and_get_id(
             state.name,
             nickname,
             content,
             requested_format,
             type,
             opts,
             state
           ) do
      {final_content, content_format} =
        apply_content_mode_policy(content, requested_format, state)

      Observability.set_current_span_attributes(%{
        "chat.message.id" => id,
        "chat.message.persisted" => not is_nil(msg)
      })

      payload = %{
        id: id,
        channel: state.name,
        author: nickname,
        content: final_content,
        content_format: persisted_content_format(msg, content_format),
        type: type,
        timestamp: timestamp,
        reply_to_id: msg && msg.reply_to_id,
        reply_to_author: msg && msg.reply_to_author,
        reply_to_preview: msg && msg.reply_to_preview,
        attachments: Attachments.payloads(msg)
      }

      # Whatever has to be true about this message before the room hears about
      # it happens here. A card that hangs off a line cannot be attached after
      # the broadcast: every reader decorates the line as it arrives, and the
      # one who decorates it a millisecond too early gets no card and is never
      # told again.
      SendOptions.before_broadcast(opts, id)

      broadcast(state.name, %{event: "new_message", payload: MessageFacts.put(payload, opts)})
      Notifications.notify_channel_message(payload)

      reply({:ok, id}, maybe_touch_activity(state))
    else
      {:error, _} = err ->
        reply(err, state)
    end
  end

  @impl true
  def handle_info({:DOWN, _ref, :process, pid, _reason}, state) do
    new_state = drop_watcher(state, pid)

    if abandoned?(new_state),
      do: {:stop, :normal, new_state},
      else: {:noreply, refresh_directory(new_state)}
  end

  defp extract_ban_operations(mode_string, params) do
    case String.split(mode_string, "", trim: true) do
      [sign | flags] when sign in ["+", "-"] ->
        action = if sign == "+", do: :ban, else: :unban

        {ban_ops, remaining_flags, remaining_params} =
          collect_ban_flags(action, flags, params)

        clean_mode_string =
          case remaining_flags do
            [] -> sign
            _ -> sign <> Enum.join(remaining_flags)
          end

        {ban_ops, clean_mode_string, remaining_params}

      _ ->
        {[], mode_string, params}
    end
  end

  defp collect_ban_flags(action, flags, params) do
    {ops, kept_flags, kept_params, _remaining_params} =
      Enum.reduce(flags, {[], [], [], params}, fn
        "b", {ops, kept, kp, [nick | rest]} ->
          {[{action, nick} | ops], kept, kp, rest}

        "b", {ops, kept, kp, []} ->
          {ops, kept, kp, []}

        flag, {ops, kept, kp, [param | rest]} when flag in ~w(o v q h k l j) ->
          {ops, kept ++ [flag], kp ++ [param], rest}

        flag, {ops, kept, kp, []} when flag in ~w(o v q h k l j) ->
          {ops, kept ++ [flag], kp, []}

        flag, {ops, kept, kp, rest} ->
          {ops, kept ++ [flag], kp, rest}
      end)

    {Enum.reverse(ops), kept_flags, kept_params}
  end

  defp apply_ban_operations([], _nickname, state), do: {:ok, state}

  defp apply_ban_operations(ban_ops, nickname, state) do
    Enum.reduce_while(ban_ops, {:ok, state}, fn
      {:ban, target}, {:ok, st} ->
        case do_mode_ban(st, nickname, target) do
          {:ok, new_st} -> {:cont, {:ok, new_st}}
          {:error, _} = err -> {:halt, err}
        end

      {:unban, target}, {:ok, st} ->
        case do_mode_unban(st, nickname, target) do
          {:ok, new_st} -> {:cont, {:ok, new_st}}
          {:error, _} = err -> {:halt, err}
        end
    end)
  end

  defp do_mode_ban(state, nickname, target) do
    with :ok <- Policy.can_ban?(state.membership, nickname, target) do
      new_state = %{state | bans: Nickname.put(state.bans, target)}
      maybe_persist_ban(:add, state.name, target, nickname, nil, state)

      broadcast(
        state.name,
        {:user_banned, %{channel: state.name, operator: nickname, target: target, reason: nil}}
      )

      {:ok, eject_ban_matches(new_state, nickname, target, dgettext("channels", "Banned"))}
    end
  end

  defp do_mode_unban(state, nickname, target) do
    if Policy.operator?(state.membership, nickname) do
      new_state = %{state | bans: Nickname.delete(state.bans, target)}
      maybe_persist_ban(:remove, state.name, target, nickname, nil, state)

      broadcast(
        state.name,
        {:user_unbanned, %{channel: state.name, operator: nickname, target: target}}
      )

      {:ok, new_state}
    else
      {:error, dgettext("channels", "You must be a channel operator to unban users")}
    end
  end

  defp eject_ban_matches(state, operator, mask, reason) do
    state.membership
    |> Membership.to_list()
    |> Enum.map(fn {nick, _role} -> nick end)
    |> Enum.filter(&Masks.matches?(mask, &1))
    |> Enum.reject(&Nickname.equal?(&1, operator))
    |> Enum.filter(&(Policy.can_ban?(state.membership, operator, &1) == :ok))
    |> Enum.reduce(state, fn target, acc ->
      broadcast(
        acc.name,
        {:user_kicked, %{channel: acc.name, operator: operator, target: target, reason: reason}}
      )

      membership_lost(acc.name, target, "channel_ban")

      %{acc | membership: Membership.remove(acc.membership, target)}
    end)
  end

  # A channel's call stands on membership of the channel. When that goes — a
  # part, a kick, a ban — the screen holding the seat is told on the call
  # topic, which is the one it listens to and the one that carries nothing
  # else. It is said here, by the process that owns the membership, so that it
  # is said whether or not a chat window is open to relay it.
  defp membership_lost(channel_name, nickname, reason) do
    Phoenix.PubSub.broadcast(
      @pubsub,
      Topics.channel_calls(channel_name),
      {:channel_membership_lost, %{channel: channel_name, nickname: nickname, reason: reason}}
    )
  end

  defp check_mode_permissions(membership, nickname, mode_string, params) do
    flags = extract_mode_flags(mode_string, params)

    Enum.reduce_while(flags, :ok, fn flag, _acc ->
      case Policy.can_set_mode?(membership, nickname, flag) do
        :ok -> {:cont, :ok}
        {:error, _} = err -> {:halt, err}
      end
    end)
  end

  defp extract_mode_flags(mode_string, params) do
    case String.split(mode_string, "", trim: true) do
      ["+" | flags] -> extract_flags_with_params(flags, params)
      ["-" | flags] -> extract_flags_with_params(flags, params)
      _ -> []
    end
  end

  defp extract_flags_with_params(flags, _params) do
    # Return all flag characters for permission checking
    flags
  end

  # Every change is checked against the membership as it was before the
  # command: "+o-o Alice Alice" cannot launder a rank through itself.
  defp apply_user_modes(membership, actor, mode_string, params) do
    mode_string
    |> extract_user_modes(params)
    |> Enum.reduce_while({:ok, membership}, fn {target, role}, {:ok, mem} ->
      case Policy.can_change_role?(membership, actor, target, role) do
        :ok -> {:cont, {:ok, Membership.set_role(mem, target, role)}}
        {:error, _} = error -> {:halt, error}
      end
    end)
  end

  defp extract_user_modes(mode_string, params) do
    case String.split(mode_string, "", trim: true) do
      ["+" | flags] -> collect_user_flags(:add, flags, params)
      ["-" | flags] -> collect_user_flags(:remove, flags, params)
      _ -> []
    end
  end

  defp collect_user_flags(action, flags, params) do
    {changes, _rest} =
      Enum.reduce(flags, {[], params}, fn flag, {acc, remaining} ->
        process_user_flag(action, flag, acc, remaining)
      end)

    Enum.reverse(changes)
  end

  defp process_user_flag(:add, "q", acc, [nick | rest]), do: {[{nick, :owner} | acc], rest}
  defp process_user_flag(:remove, "q", acc, [nick | rest]), do: {[{nick, :regular} | acc], rest}
  defp process_user_flag(:add, "o", acc, [nick | rest]), do: {[{nick, :operator} | acc], rest}
  defp process_user_flag(:remove, "o", acc, [nick | rest]), do: {[{nick, :regular} | acc], rest}

  defp process_user_flag(:add, "h", acc, [nick | rest]),
    do: {[{nick, :half_operator} | acc], rest}

  defp process_user_flag(:remove, "h", acc, [nick | rest]),
    do: {[{nick, :regular} | acc], rest}

  defp process_user_flag(:add, "v", acc, [nick | rest]), do: {[{nick, :voiced} | acc], rest}
  defp process_user_flag(:remove, "v", acc, [nick | rest]), do: {[{nick, :regular} | acc], rest}
  defp process_user_flag(:add, "k", acc, [_ | rest]), do: {acc, rest}
  defp process_user_flag(:add, "l", acc, [_ | rest]), do: {acc, rest}
  defp process_user_flag(:add, "j", acc, [_ | rest]), do: {acc, rest}

  defp process_user_flag(_, flag, acc, []) when flag in ~w(o v k l q h j), do: {acc, []}
  defp process_user_flag(_, _, acc, remaining), do: {acc, remaining}

  # The speaking rule's +m clause, worded for a reaction.
  defp voiced_if_moderated(state, nickname) do
    case Policy.can_speak?(state.modes, state.membership, nickname) do
      :ok ->
        :ok

      {:error, _speaking_reason} ->
        {:error, dgettext("channels", "Channel is moderated (+m). You need voice (+v) to react.")}
    end
  end

  defp seated(state, nickname) do
    if Membership.member?(state.membership, nickname),
      do: :ok,
      else: {:error, dgettext("channels", "You are not in this channel")}
  end

  defp check_channel_mute(state, nickname) do
    if Nickname.member?(state.channel_mutes, nickname) do
      {:error, dgettext("channels", "You are muted in this channel")}
    else
      :ok
    end
  end

  # ── Directory snapshot ────────────────────────────────────────
  #
  # Every callback returns through these, so the directory snapshot cannot go
  # stale by someone forgetting to refresh it after a mutation. Refreshing is
  # cheap — a member count and three mode flags — and it buys `/list` a single
  # ETS read instead of one synchronous call per channel.

  defp reply(value, state), do: {:reply, value, refresh_directory(state)}

  # The state a caller gets back is the snapshot just published, not a second
  # copy built for it.
  defp reply_with_state(state) do
    state = refresh_directory(state)
    {:reply, {:ok, published(state)}, state}
  end

  defp reply_published(state) do
    state = refresh_directory(state)
    {:reply, published(state), state}
  end

  defp published(state) do
    {:ok, snapshot} = Snapshots.get(state.name)
    snapshot
  end

  @impl true
  def terminate(_reason, state) do
    Snapshots.delete(state.name)
    Memberships.forget(state.name)
    flush_broadcasts()
    :ok
  end

  defp refresh_directory(state) do
    state = publish_snapshot(state)

    Directory.publish(state.name, %{
      name: state.name,
      topic: state.topic,
      locale: state.locale,
      category: state.category,
      # Bots count: a channel a feed keeps publishing in is a live one.
      member_count: Membership.count(state.membership),
      watcher_count: watcher_count(state),
      secret?: Modes.secret?(state.modes),
      private?: Modes.private?(state.modes),
      invite_only?: Modes.invite_only?(state.modes),
      modes: Modes.to_string(state.modes)
    })

    flush_broadcasts()
    state
  end

  # The snapshot is rebuilt only when something a reader sees changed. The key
  # holds the very terms it was built from, and an unchanged field is the same
  # term, so the comparison costs nothing for a line said in the room.
  defp publish_snapshot(state) do
    key =
      {state.topic, state.topic_set_by, state.topic_set_at, state.locale, state.category,
       state.welcome_message, state.membership, state.guests, state.modes, state.bans,
       state.channel_mutes, state.ban_exceptions, state.invite_exceptions}

    if key == state.published do
      state
    else
      Snapshots.put(state.name, state_to_map(state))
      index_membership(state.published, state)
      %{state | published: key}
    end
  end

  # The reverse index of who is where (`Memberships`), moved by the difference
  # whenever the membership itself changed.
  defp index_membership(published, state) do
    before = if published, do: elem(published, 6), else: Membership.new()

    if before != state.membership,
      do: Memberships.change(state.name, member_keys(before), member_keys(state.membership))
  end

  defp member_keys(membership),
    do:
      membership |> Membership.to_list() |> MapSet.new(fn {nick, _role} -> Nickname.key(nick) end)

  defp via(channel_name), do: Registry.via_tuple(channel_name)

  # ── Watchers ──────────────────────────────────────────────────

  # Nobody left to keep a room nobody registered: no member in it, and no
  # visitor watching it.
  defp abandoned?(state) do
    not state.registered and Membership.count(state.membership) == 0 and
      map_size(state.watchers) == 0
  end

  defp drop_watcher(state, pid) do
    case Map.pop(state.watchers, pid) do
      {nil, _watchers} ->
        state

      {{ref, guest_name}, watchers} ->
        Process.demonitor(ref, [:flush])
        new_state = %{state | watchers: watchers, guests: drop_guest(state.guests, guest_name)}
        maybe_broadcast_departure(state, new_state, guest_name)
        new_state
    end
  end

  # A mode that hides or locks the room ends every visitor's watch at once:
  # they were reading it as strangers, and strangers may no longer.
  defp close_watch_unless_watchable(state) do
    if map_size(state.watchers) > 0 and not Modes.watchable?(state.modes) do
      Enum.each(state.watchers, fn {_pid, {ref, _name}} -> Process.demonitor(ref, [:flush]) end)
      broadcast(state.name, {:watch_closed, %{channel: state.name}})
      Enum.each(guest_names(state), &broadcast_departure(state.name, &1))
      %{state | watchers: %{}, guests: %{}}
    else
      state
    end
  end

  # The room hears about one visitor at a time, as it hears about members
  # (`:user_joined`/`:user_left`): each screen adds or drops that one row. The
  # whole list goes out only in `state_to_map/1`, to the one who asked: sent
  # to everybody with every arrival, a burst of N visitors would redraw N² rows
  # on the screens of the room's own readers.
  #
  # A visitor arrives with their first tab; another tab of a guest already
  # here is the same person, and only the last tab closing is a departure. The
  # room's bots greet arrivals — a watcher never joins, so this is the only way
  # they learn a visitor is reading.
  defp maybe_broadcast_arrival(old_state, new_state, guest_name) do
    if map_size(new_state.guests) > map_size(old_state.guests),
      do:
        broadcast(
          new_state.name,
          {:visitor_arrived, %{channel: new_state.name, nickname: guest_name}}
        )
  end

  defp maybe_broadcast_departure(old_state, new_state, guest_name) do
    if map_size(new_state.guests) < map_size(old_state.guests),
      do: broadcast_departure(new_state.name, guest_name)
  end

  defp broadcast_departure(channel_name, guest_name),
    do: broadcast(channel_name, {:visitor_left, %{channel: channel_name, nickname: guest_name}})

  defp add_guest(guests, guest_name) do
    Map.update(guests, Nickname.key(guest_name), {guest_name, 1}, fn {name, tabs} ->
      {name, tabs + 1}
    end)
  end

  defp drop_guest(guests, guest_name) do
    key = Nickname.key(guest_name)

    case guests do
      %{^key => {_name, 1}} -> Map.delete(guests, key)
      %{^key => {name, tabs}} -> Map.put(guests, key, {name, tabs - 1})
      _absent -> guests
    end
  end

  # One visitor reading in several tabs is listed once and counted once.
  defp guest_names(state) do
    state.guests
    |> Enum.map(fn {_key, {guest_name, _tabs}} -> guest_name end)
    |> Enum.sort_by(&String.downcase/1)
  end

  defp watcher_count(state), do: map_size(state.guests)

  # What a callback tells the room is said after it publishes the state it
  # left (`publish_snapshot/1`), so a reader acting on the news reads the state
  # that made it. The callback's broadcasts keep their order and all go out
  # before its reply.
  defp broadcast(channel_name, message) do
    Process.put(:pending_broadcasts, [
      {channel_name, message} | Process.get(:pending_broadcasts, [])
    ])

    :ok
  end

  defp flush_broadcasts do
    pending = Process.get(:pending_broadcasts, [])
    Process.put(:pending_broadcasts, [])
    pending |> Enum.reverse() |> Enum.each(fn {name, message} -> deliver(name, message) end)
  end

  defp deliver(channel_name, message) do
    {event, metadata} = broadcast_observability(channel_name, message)

    Observability.span(event, metadata, fn ->
      case Phoenix.PubSub.broadcast(@pubsub, Topics.channel(channel_name), message) do
        :ok ->
          :ok

        {:error, reason} ->
          Logger.warning("PubSub broadcast to channel:#{channel_name} failed: #{inspect(reason)}")
          {:error, reason}
      end
    end)
  end

  defp message_metadata(type, content, opts, extra) do
    Map.merge(
      %{
        conversation_type: "channel",
        message_type: Observability.message_type(type),
        message_size_bytes: byte_size(content),
        content_format: SendOptions.content_format(opts),
        has_reply: Keyword.has_key?(opts, :reply_to_id)
      },
      extra
    )
  end

  defp broadcast_observability(
         channel_name,
         %{event: "new_message", payload: %{id: id, type: type}} = message
       ) do
    {[:retro_hex_chat, :chat, :message, :broadcast],
     %{
       "chat.channel" => channel_name,
       "chat.message.id" => id,
       conversation_type: "channel",
       message_type: Observability.message_type(type),
       event: Map.get(message, :event, "new_message")
     }}
  end

  defp broadcast_observability(channel_name, message) do
    {[:retro_hex_chat, :channels, :broadcast],
     %{
       "chat.channel" => channel_name,
       event: channel_event_name(message)
     }}
  end

  defp channel_event_name(%{event: event}) when is_binary(event), do: event
  defp channel_event_name({event, _payload}) when is_atom(event), do: Atom.to_string(event)

  defp normalize_send_type(type) when type in [nil, :""], do: :message

  defp normalize_send_type(type) when is_binary(type) do
    if String.trim(type) == "", do: :message, else: type
  end

  defp normalize_send_type(type), do: type

  defp state_to_map(state) do
    %{
      name: state.name,
      topic: state.topic,
      topic_set_by: state.topic_set_by,
      topic_set_at: state.topic_set_at,
      locale: state.locale,
      category: state.category,
      welcome_message: state.welcome_message,
      members: Membership.to_list(state.membership),
      member_count: Membership.count(state.membership),
      watcher_count: watcher_count(state),
      guests: guest_names(state),
      owners: Membership.owners(state.membership),
      operators: Membership.operators(state.membership),
      half_operators: Membership.half_operators(state.membership),
      modes: Modes.to_string(state.modes),
      modes_detail: %{
        moderated: Modes.moderated?(state.modes),
        invite_only: Modes.invite_only?(state.modes),
        topic_lock: Modes.topic_locked?(state.modes),
        key: state.modes.key,
        limit: state.modes.limit,
        no_external: Modes.no_external?(state.modes),
        secret: Modes.secret?(state.modes),
        private: Modes.private?(state.modes),
        strip_colors: Modes.strip_colors?(state.modes),
        registered_only: Modes.registered_only?(state.modes),
        no_knock: Modes.no_knock?(state.modes),
        join_throttle: state.modes.join_throttle
      },
      bans: MapSet.to_list(state.bans),
      channel_mutes: MapSet.to_list(state.channel_mutes),
      ban_exceptions: MapSet.to_list(state.ban_exceptions),
      invite_exceptions: MapSet.to_list(state.invite_exceptions),
      created_at: state.created_at
    }
  end

  defp check_not_banned(state, nickname) do
    banned = Masks.matches_any?(state.bans, nickname)
    excepted = Masks.matches_any?(state.ban_exceptions, nickname)

    if banned and not excepted do
      {:error, "You are banned from #{state.name}"}
    else
      :ok
    end
  end

  defp check_not_member(state, nickname) do
    if Membership.member?(state.membership, nickname) do
      {:error, dgettext("channels", "Already in channel")}
    else
      :ok
    end
  end

  # Everyone who joins counts against +j, operators included: someone joining
  # is not a member yet, so there is no role to exempt. Bots skip the call.
  defp check_join_throttle(state) do
    if Modes.has_join_throttle?(state.modes), do: enforce_throttle(state), else: :ok
  end

  defp enforce_throttle(state) do
    {count, seconds} = state.modes.join_throttle
    cutoff = DateTime.add(DateTime.utc_now(), -seconds, :second)

    recent =
      Enum.count(state.join_timestamps, fn ts ->
        DateTime.compare(ts, cutoff) != :lt
      end)

    if recent >= count,
      do:
        {:error, dgettext("channels", "Channel join throttle active, please try again shortly")},
      else: :ok
  end

  defp persist_and_get_id(
         channel_name,
         nickname,
         content,
         content_format,
         type,
         opts,
         state
       ) do
    reply_to_id = Keyword.get(opts, :reply_to_id)
    attachment_ids = SendOptions.attachment_ids(opts)

    {final_content, persisted_content_format} =
      apply_content_mode_policy(content, content_format, state)

    base_attrs = %{
      channel_name: channel_name,
      author_nickname: nickname,
      content: final_content,
      content_format: persisted_content_format,
      type: to_string(type),
      origin: SendOptions.origin(opts),
      allow_blank_content: attachment_ids != []
    }

    persist_message_transaction(base_attrs, reply_to_id, nickname, attachment_ids)
    |> case do
      {:ok, {message, id, timestamp}} ->
        {:ok, message, id, timestamp}

      {:error, :attachment_not_found} ->
        {:error, dgettext("chat", "Attachment could not be attached to the message")}

      {:error, changeset} ->
        Logger.warning("Failed to persist message in #{channel_name}: #{inspect(changeset)}")
        {:ok, nil, "msg-#{System.unique_integer([:positive])}", DateTime.utc_now()}
    end
  rescue
    e ->
      Logger.warning("Failed to persist message in #{channel_name}: #{inspect(e)}")
      {:ok, nil, "msg-#{System.unique_integer([:positive])}", DateTime.utc_now()}
  end

  defp persist_message_transaction(base_attrs, reply_to_id, nickname, attachment_ids) do
    Repo.transaction(fn ->
      base_attrs
      |> insert_persisted_message(reply_to_id)
      |> attach_persisted_attachments(nickname, attachment_ids)
    end)
  end

  defp insert_persisted_message(base_attrs, nil), do: Chat.Queries.insert_message(base_attrs)

  # A quote whose original is gone is dropped and the message still sent, which
  # is the opposite of what `Chat.Service` does with the same answer.
  defp insert_persisted_message(base_attrs, reply_to_id) do
    case Chat.Replies.attrs(:message, reply_to_id) do
      {:ok, reply_attrs} -> Chat.Queries.insert_reply_message(Map.merge(base_attrs, reply_attrs))
      :not_found -> Chat.Queries.insert_message(base_attrs)
    end
  end

  defp attach_persisted_attachments({:ok, message}, nickname, attachment_ids) do
    case Chat.Queries.attach(message, attachment_ids, nickname) do
      {:ok, attachments} ->
        message = %{message | attachments: attachments}
        {message, message.id, message.inserted_at}

      {:error, reason} ->
        Repo.rollback(reason)
    end
  end

  defp attach_persisted_attachments({:error, reason}, _nickname, _attachment_ids) do
    Repo.rollback(reason)
  end

  defp apply_content_mode_policy(content, content_format, state) do
    if Modes.strip_colors?(state.modes) do
      {Content.strip_formatting(content, content_format), "plain"}
    else
      {content, content_format}
    end
  end

  defp persisted_content_format(%{content_format: content_format}, _fallback)
       when is_binary(content_format),
       do: content_format

  defp persisted_content_format(_message, fallback), do: fallback

  # Where each kind of exception is kept, and what the room is told when one
  # is added or removed.
  @exception_lists %{ban_exception: :ban_exceptions, invite_exception: :invite_exceptions}
  @exception_events %{
    {:ban_exception, :add} => {:ban_exception_added, :added_by},
    {:ban_exception, :remove} => {:ban_exception_removed, :removed_by},
    {:invite_exception, :add} => {:invite_exception_added, :added_by},
    {:invite_exception, :remove} => {:invite_exception_removed, :removed_by}
  }

  # An operator adds a nickname to, or removes it from, the ban or invite
  # exceptions: kept, persisted when the channel is registered, and announced.
  defp change_exception(state, kind, action, operator_nick, target_nick) do
    if Policy.operator?(state.membership, operator_nick) do
      field = Map.fetch!(@exception_lists, kind)
      change = if action == :add, do: &Nickname.put/2, else: &Nickname.delete/2
      new_state = Map.put(state, field, change.(Map.fetch!(state, field), target_nick))

      maybe_persist_exception(kind, action, state.name, target_nick, operator_nick, state)

      {event, by} = Map.fetch!(@exception_events, {kind, action})

      broadcast(
        state.name,
        {event, %{:channel => state.name, :nickname => target_nick, by => operator_nick}}
      )

      reply(:ok, new_state)
    else
      reply({:error, dgettext("channels", "You must be a channel operator")}, state)
    end
  end

  defp maybe_persist_exception(type, action, channel_name, nickname, added_by, state) do
    if state.registered do
      case {type, action} do
        {:ban_exception, :add} ->
          ServiceQueries.add_ban_exception(channel_name, nickname, added_by)

        {:ban_exception, :remove} ->
          ServiceQueries.remove_ban_exception(channel_name, nickname)

        {:invite_exception, :add} ->
          ServiceQueries.add_invite_exception(channel_name, nickname, added_by)

        {:invite_exception, :remove} ->
          ServiceQueries.remove_invite_exception(channel_name, nickname)
      end
    end
  rescue
    e ->
      Logger.warning("Failed to persist #{type} #{action} for #{channel_name}: #{inspect(e)}")
  end

  defp maybe_persist_ban(action, channel_name, nickname, actor, reason, state) do
    if state.registered do
      case action do
        :add -> ServiceQueries.add_ban(channel_name, nickname, actor, reason)
        :remove -> ServiceQueries.remove_ban(channel_name, nickname)
      end
    end
  rescue
    e ->
      Logger.warning("Failed to persist ban #{action} for #{channel_name}: #{inspect(e)}")
  end

  # The columns `load_persisted_state/1` reads back. `Modes.to_string/1` names
  # `k`, `l` and `j` without their values, and reapplying it supplies no
  # params — so the flags survive and the three parameterised modes come back
  # from the columns of their own beside it.
  # The count rather than the list: every screen showing a channel displays how
  # many lines it keeps, and only the window that is open needs the lines
  # themselves — which it asks for when it opens.
  # The founder and nobody else. An operator can moderate the room; deciding
  # that what is said in it becomes public is a different kind of decision, and
  # it belongs to whoever answers for the channel.
  # The room hears about it as an ordinary line from whoever scheduled it, and
  # the event points back at that line so the card can be drawn under it. A line
  # that could not be written is not worth failing the event over: the calendar
  # entry is the record, the announcement is the courtesy.
  defp announce_event(state, nickname, event) do
    content =
      dgettext("channels", "%{nickname} scheduled: %{title}",
        nickname: nickname,
        title: event.title
      )

    # The line is attached to the event before the room hears it, so a second
    # reader decorating the arrival already finds the card. Re-read afterwards
    # rather than smuggle the updated struct back out of the callback: one query
    # against a row that was just written, and no machinery.
    opts = [
      before_broadcast: fn message_id ->
        ScheduledEvents.attach_announcement(event, message_id)
      end
    ]

    case do_handle_send_message(nickname, content, :system, opts, state) do
      {:reply, {:ok, id}, _state} when is_integer(id) ->
        ScheduledEvents.get(event.id) || event

      _other ->
        event
    end
  end

  # Either the operator who runs the room or the person who put it there. The
  # domain enforces the second; this is the first.
  defp may_cancel_event?(state, nickname, event_id) do
    case ScheduledEvents.get(event_id) do
      nil ->
        {:error, dgettext("channels", "That event could not be found.")}

      %{channel_name: channel} when channel != state.name ->
        {:error, dgettext("channels", "That event belongs to another channel.")}

      %{created_by: ^nickname} ->
        :ok

      _other ->
        Policy.can_schedule_event?(state.membership, nickname)
    end
  end

  # `ScheduledEvents.cancel/2` only lets the creator through, and an operator
  # calling off somebody else's event has already been allowed by the channel —
  # so the domain is told the creator's name, and the channel keeps the rule
  # about who may ask.
  defp cancel_actor(event_id, nickname) do
    case ScheduledEvents.get(event_id) do
      %{created_by: created_by} -> created_by
      nil -> nickname
    end
  end

  # Founder status is read by nickname, and a registered nickname can be held
  # for a minute before NickServ enforces it. Publishing a room to search
  # engines is not something to allow in that minute.
  defp identified?(nickname, setting) do
    if ServicesPolicy.identified?(nickname) do
      :ok
    else
      {:error, unidentified_message(setting)}
    end
  end

  defp founder?(channel_name, nickname, setting) do
    if ChanServ.viewer_role(channel_name, nickname) == "founder" do
      :ok
    else
      {:error, not_founder_message(setting)}
    end
  end

  defp unidentified_message(:locale),
    do: dgettext("channels", "Identify with NickServ before changing the channel's language")

  defp unidentified_message(:category),
    do: dgettext("channels", "Identify with NickServ before changing the channel's category")

  defp not_founder_message(:locale),
    do: dgettext("channels", "Only the founder of a registered channel can set its language")

  defp not_founder_message(:category),
    do: dgettext("channels", "Only the founder of a registered channel can set its category")

  # Every screen that draws the channel's name draws its badges — the flag of
  # its language and the plaque of its category: the room is told, and the
  # directory the channel list reads is rewritten. Saying nothing when nothing
  # changed keeps a dropped channel that never had one quiet.
  defp put_badge(state, key, value, nickname) do
    if Map.fetch!(state, key) == value do
      state
    else
      new_state = refresh_directory(Map.put(state, key, value))
      broadcast(state.name, badge_changed(key, state.name, nickname, value))
      new_state
    end
  end

  defp badge_changed(:locale, channel, nickname, locale),
    do: {:channel_locale_changed, %{channel: channel, nickname: nickname, locale: locale}}

  defp badge_changed(:category, channel, nickname, category),
    do: {:channel_category_changed, %{channel: channel, nickname: nickname, category: category}}

  defp announce_pins(channel_name) do
    broadcast(
      channel_name,
      {:pinned_changed, %{channel: channel_name, count: Pins.count(channel_name)}}
    )
  end

  defp maybe_persist_channel_settings(state) do
    if state.registered do
      ServiceQueries.update_registered_channel_settings(state.name,
        topic: state.topic,
        modes: Modes.to_string(state.modes),
        mode_key: state.modes.key,
        mode_limit: state.modes.limit,
        mode_join_throttle: join_throttle_string(state.modes.join_throttle)
      )
    end
  rescue
    e ->
      Logger.warning("Failed to persist settings for #{state.name}: #{inspect(e)}")
  end

  defp join_throttle_string(nil), do: nil
  defp join_throttle_string({count, seconds}), do: "#{count}:#{seconds}"

  defp load_persisted_state(state) do
    case Queries.load_persisted_state(state.name) do
      nil ->
        state

      persisted ->
        modes = apply_persisted_modes(state.modes, persisted)
        bans = persisted.bans |> MapSet.new()
        ban_exceptions = Map.get(persisted, :ban_exceptions, []) |> MapSet.new()
        invite_exceptions = Map.get(persisted, :invite_exceptions, []) |> MapSet.new()

        %{
          state
          | topic: persisted.topic,
            locale: persisted.locale,
            category: persisted.category,
            modes: modes,
            bans: bans,
            ban_exceptions: ban_exceptions,
            invite_exceptions: invite_exceptions,
            registered: true
        }
    end
  rescue
    e ->
      Logger.warning("Failed to load persisted state for #{state.name}: #{inspect(e)}")
      state
  catch
    kind, reason ->
      Logger.warning(
        "Failed to load persisted state for #{state.name}: #{kind} #{inspect(reason)}"
      )

      state
  end

  defp load_channel_mutes(state) do
    %{state | channel_mutes: Mutes.active_nicknames(state.name) |> MapSet.new()}
  rescue
    e ->
      Logger.warning("Failed to load channel mutes for #{state.name}: #{inspect(e)}")
      state
  end

  defp apply_persisted_modes(modes, persisted) do
    modes
    |> Modes.apply_string(persisted.modes)
    |> maybe_set_key(persisted.mode_key)
    |> maybe_set_limit(persisted.mode_limit)
    |> maybe_set_join_throttle(Map.get(persisted, :mode_join_throttle))
  end

  defp maybe_set_key(modes, nil), do: modes
  defp maybe_set_key(modes, key), do: %{modes | key: key}

  defp maybe_set_limit(modes, nil), do: modes
  defp maybe_set_limit(modes, limit), do: %{modes | limit: limit}

  defp maybe_set_join_throttle(modes, nil), do: modes
  defp maybe_set_join_throttle(modes, ""), do: modes

  defp maybe_set_join_throttle(modes, throttle_str) when is_binary(throttle_str) do
    case String.split(throttle_str, ":") do
      [count_str, seconds_str] ->
        with {count, ""} <- Integer.parse(count_str),
             {seconds, ""} <- Integer.parse(seconds_str),
             true <- count > 0 and seconds > 0 do
          %{modes | join_throttle: {count, seconds}}
        else
          _ -> modes
        end

      _ ->
        modes
    end
  end

  defp load_welcome_message(state) do
    case ServiceQueries.get_welcome_message(state.name) do
      nil ->
        state

      welcome ->
        %{state | welcome_message: %{message: welcome.message, set_by: welcome.set_by}}
    end
  rescue
    e ->
      Logger.warning("Failed to load welcome message for #{state.name}: #{inspect(e)}")
      state
  end

  @activity_touch_interval_seconds 300

  defp maybe_touch_activity(%{registered: false} = state), do: state

  defp maybe_touch_activity(state) do
    now = DateTime.utc_now()

    should_touch =
      is_nil(state.last_activity_touched_at) or
        DateTime.diff(now, state.last_activity_touched_at, :second) >=
          @activity_touch_interval_seconds

    if should_touch do
      ServiceQueries.touch_channel_activity(state.name)
      %{state | last_activity_touched_at: now}
    else
      state
    end
  rescue
    e ->
      Logger.warning("Failed to touch activity for #{state.name}: #{inspect(e)}")
      state
  end

  # A registered channel's access list names nicknames, and a nickname is only the person
  # it names once they have proved it: without identification the list grants nothing.
  defp determine_join_role(state, nickname, identified) do
    cond do
      Membership.count(state.membership) == 0 and not state.registered ->
        :owner

      state.registered and identified ->
        access_level_to_role(state.name, nickname)

      state.registered ->
        :regular

      true ->
        :regular
    end
  end

  defp access_level_to_role(channel_name, nickname) do
    case ChanServ.check_access(channel_name, nickname) do
      {:ok, level} when level in ["founder", "sop"] -> :owner
      {:ok, "aop"} -> :operator
      {:ok, "vop"} -> :voiced
      _ -> :regular
    end
  rescue
    e ->
      Logger.warning(
        "Failed to check access level for #{nickname} in #{channel_name}: #{inspect(e)}"
      )

      :regular
  end
end
