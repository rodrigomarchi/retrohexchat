defmodule RetroHexChatWeb.ChatLive.Helpers.Presence do
  @moduledoc """
  Safe wrappers around the Presence Tracker for tracking, untracking,
  and updating user status.

  A session is present in two places at once: on each channel it joined, and on
  the server-wide topic it is tracked on from mount to disconnect. Anything that
  describes the person rather than their membership — away, bio, last activity —
  belongs on both, because the questions asked of it are not all channel-shaped:
  a private conversation, a hover card or a `/whois` about someone you share no
  channel with has only the server-wide entry to read. Writing one and not the
  other left that entry frozen at its connect-time defaults.

  So the writes are published from here, per session, rather than looped over
  `session.channels` by each caller.
  """

  import Phoenix.Component, only: [assign: 2]

  require Logger

  alias RetroHexChat.Accounts.Session
  alias RetroHexChat.Nickname
  alias RetroHexChat.Presence.Activity
  alias RetroHexChat.Presence.Tracker
  alias RetroHexChat.Topics

  @spec safe_track_user(String.t(), String.t(), map()) :: :ok
  def safe_track_user(topic, nickname, extra_meta \\ %{}) do
    case Tracker.track_user(topic, nickname, extra_meta) do
      {:ok, _} ->
        :ok

      # This process already holds that presence, so nobody is missing from the
      # room — but it asked twice, and the second ask is work somewhere is doing
      # for nothing. Where it comes from is the whole question, and the message
      # alone never answered it: a sweep of the browser suite turned up ten of
      # these, always on the same channel, and none of them could be reproduced
      # from the spec that logged them. So it carries its caller now.
      {:error, {:already_tracked, _pid, _topic, _key}} ->
        {:current_stacktrace, trace} = Process.info(self(), :current_stacktrace)

        Logger.warning(
          "Tracker.track_user(#{topic}, #{nickname}): already tracked by this process\n" <>
            Exception.format_stacktrace(trace)
        )

      {:error, reason} ->
        Logger.warning("Tracker.track_user(#{topic}, #{nickname}): #{inspect(reason)}")
    end
  end

  @doc """
  What this session publishes about itself on every topic it is tracked on: the
  browser's own description (`client_info`) and the language the chat is shown
  in, which every other screen draws as a flag beside the nickname.
  """
  @spec session_meta(Phoenix.LiveView.Socket.t()) :: map()
  def session_meta(socket) do
    socket.assigns
    |> Map.get(:client_info, %{})
    |> Map.put(:locale, Map.get(socket.assigns, :locale))
  end

  @spec safe_untrack_user(String.t(), String.t()) :: :ok
  def safe_untrack_user(topic, nickname) do
    Tracker.untrack_user(topic, nickname)
  rescue
    e -> Logger.warning("Tracker.untrack_user(#{topic}, #{nickname}): #{inspect(e)}")
  end

  @spec safe_update_away(String.t(), String.t(), boolean(), String.t() | nil) :: :ok
  def safe_update_away(topic, nickname, away, message) do
    case Tracker.update_away(topic, nickname, away, message) do
      {:ok, _} ->
        :ok

      {:error, reason} ->
        Logger.warning("Tracker.update_away(#{topic}, #{nickname}): #{inspect(reason)}")
    end
  end

  @spec safe_update_bio(String.t(), String.t(), String.t() | nil) :: :ok
  def safe_update_bio(topic, nickname, bio) do
    case Tracker.update_bio(topic, nickname, bio) do
      {:ok, _} ->
        :ok

      {:error, reason} ->
        Logger.warning("Tracker.update_bio(#{topic}, #{nickname}): #{inspect(reason)}")
    end
  end

  @spec reset_activity(Phoenix.LiveView.Socket.t()) :: Phoenix.LiveView.Socket.t()
  def reset_activity(socket) do
    session = socket.assigns.session
    now = DateTime.utc_now()

    # Recorded where only `/whois` and the hover card read it; a presence meta
    # update would be broadcast to every reader of every channel this person
    # is in, for each line they say.
    Activity.touch(session.nickname)

    assign(socket, last_activity_at: now)
  end

  @doc """
  Records an away change everywhere this session is present, and tells both
  audiences about it.

  The channels hear a `:user_away_changed` naming the channel, which is what
  their rosters key on. The person's own topic (`Topics.person/1`) hears a
  `:user_presence_changed` under a name of its own: a channel-less `:user_away_changed` would satisfy the
  channel handler's "no channel means the active one" clause and make every
  session in the server rebuild a roster the change never touched.
  """
  @spec publish_away(Session.t(), boolean(), String.t() | nil) :: :ok
  def publish_away(%Session{} = session, away, message) do
    Enum.each(session_topics(session), &safe_update_away(&1, session.nickname, away, message))

    Enum.each(session.channels, fn channel ->
      broadcast(
        Topics.channel(channel),
        {:user_away_changed,
         %{
           channel: channel,
           nickname: session.nickname,
           away: away,
           away_message: message
         }}
      )
    end)

    broadcast(
      Topics.person(session.nickname),
      {:user_presence_changed, %{nickname: session.nickname, away: away, away_message: message}}
    )
  end

  @doc "Records a bio change everywhere this session is present."
  @spec publish_bio(Session.t(), String.t() | nil) :: :ok
  def publish_bio(%Session{} = session, bio) do
    Enum.each(session_topics(session), &safe_update_bio(&1, session.nickname, bio))
  end

  @doc """
  Subscribes this screen to the people it has a reason to follow, and to no
  one else: the private conversations in its list, the notify list and the
  nickname under an open hover card. Each person's comings and goings are told
  on their own topic (`Topics.person/1`), so a person connecting is heard by
  the few screens that care rather than by everybody connected.

  Run after every render; a set unchanged since the last one costs a compare.
  """
  @spec follow_people(Phoenix.LiveView.Socket.t()) :: Phoenix.LiveView.Socket.t()
  def follow_people(socket) do
    wanted = people_to_follow(socket.assigns)
    followed = Map.get(socket.assigns, :followed_people, MapSet.new())

    if wanted == followed do
      socket
    else
      wanted |> MapSet.difference(followed) |> Enum.each(&subscribe(Topics.person(&1)))
      followed |> MapSet.difference(wanted) |> Enum.each(&unsubscribe(Topics.person(&1)))
      assign(socket, followed_people: wanted)
    end
  end

  defp people_to_follow(%{session: %Session{} = session} = assigns) do
    notified = Enum.map(session.notify_list.entries, & &1.tracked_nickname)

    [Map.get(assigns, :hover_nick) | session.pm_conversations ++ notified]
    |> Enum.filter(&(is_binary(&1) and &1 != ""))
    |> Enum.reject(&Nickname.equal?(&1, session.nickname))
    |> MapSet.new(&Nickname.key/1)
  end

  defp people_to_follow(_assigns), do: MapSet.new()

  defp subscribe(topic), do: Phoenix.PubSub.subscribe(RetroHexChat.PubSub, topic)
  defp unsubscribe(topic), do: Phoenix.PubSub.unsubscribe(RetroHexChat.PubSub, topic)

  @doc "Every presence topic this session is tracked on."
  @spec session_topics(Session.t()) :: [String.t()]
  def session_topics(%Session{channels: channels}) do
    [Topics.presence() | Enum.map(channels || [], &Topics.channel/1)]
  end

  defp broadcast(topic, message) do
    Phoenix.PubSub.broadcast(RetroHexChat.PubSub, topic, message)
  end
end
