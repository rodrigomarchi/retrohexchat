defmodule RetroHexChatWeb.ChatLive.Helpers.Channel do
  @moduledoc """
  Channel management helpers: join, part, load users, load messages.
  """

  import Phoenix.Component, only: [assign: 2]
  import Phoenix.LiveView, only: [push_event: 3, send_update: 2]

  use Gettext, backend: RetroHexChatWeb.Gettext

  require Logger

  alias RetroHexChat.Accounts.Session
  alias RetroHexChat.Channels.Departure
  alias RetroHexChat.Channels.Server
  alias RetroHexChat.Channels.Supervisor, as: ChannelSupervisor
  alias RetroHexChat.Chat.{AutoJoinList, Queries, UnreadTracker}
  alias RetroHexChat.Page
  alias RetroHexChat.Topics
  alias RetroHexChatWeb.Analytics
  alias RetroHexChatWeb.ChatLive.Helpers.Messages
  alias RetroHexChatWeb.ChatLive.ReadMarkers
  alias RetroHexChatWeb.ChatLive.StreamItem

  alias RetroHexChatWeb.ChatLive.Components.Composer
  alias RetroHexChatWeb.ChatLive.Components.MessageViewport
  alias RetroHexChatWeb.ChatLive.ConversationsReadModel
  alias RetroHexChatWeb.ChatLive.GroupCallEvents
  alias RetroHexChatWeb.ChatLive.GroupCallReadModel
  alias RetroHexChatWeb.ChatLive.Helpers.Conversation
  alias RetroHexChatWeb.ChatLive.Helpers.Persistence
  alias RetroHexChatWeb.ChatLive.Helpers.Presence, as: PresenceHelpers
  alias RetroHexChatWeb.ChatLive.Helpers.Session, as: SessionHelpers
  alias RetroHexChatWeb.Site.Address

  @spec join_channel(Phoenix.LiveView.Socket.t(), String.t(), Session.t(), String.t() | nil) ::
          Phoenix.LiveView.Socket.t()
  def join_channel(socket, channel_name, session, password \\ nil) do
    do_join_channel(socket, channel_name, session, password, :activate)
  end

  @spec join_channel_in_background(
          Phoenix.LiveView.Socket.t(),
          String.t(),
          Session.t(),
          String.t() | nil
        ) ::
          Phoenix.LiveView.Socket.t()
  def join_channel_in_background(socket, channel_name, session, password \\ nil) do
    do_join_channel(socket, channel_name, session, password, :background)
  end

  # A room this session already holds is subscribed and tracked from this very
  # process. Joining it again would subscribe a second time — and every line
  # said there would then arrive twice, the join announcements drawn twice
  # among them — so it is only brought forward. The chat's own address does
  # this on every reload: `/c/lobby` names the default channel the mount has
  # just joined.
  defp do_join_channel(socket, channel_name, session, password, join_mode) do
    if channel_name in (session.channels || []),
      do: bring_forward(socket, channel_name, join_mode),
      else: do_join_new_channel(socket, channel_name, session, password, join_mode)
  end

  defp bring_forward(socket, channel_name, :activate),
    do: Conversation.activate_channel(socket, channel_name)

  defp bring_forward(socket, _channel_name, :background), do: socket

  defp do_join_new_channel(socket, channel_name, session, password, join_mode) do
    case ensure_channel_exists(channel_name) do
      :ok ->
        :ok

      {:error, reason} ->
        Logger.error("Failed to start channel #{channel_name}: #{inspect(reason)}")
    end

    case Server.join(channel_name, session.nickname, password, identified: session.identified) do
      {:ok, _state} ->
        socket
        |> Analytics.track("channel_join", %{channel: channel_name, mode: join_mode})
        |> setup_joined_channel(channel_name, session, join_mode)

      {:error, reason} when reason == "Already in channel" ->
        Logger.debug("Rejoining channel #{channel_name} (already a member in server)")
        setup_joined_channel(socket, channel_name, session, join_mode)

      {:error, reason} ->
        Messages.error_event(socket, reason)
    end
  end

  defp setup_joined_channel(socket, channel_name, session, :activate) do
    # The conversation on screen is about to be replaced, so it is finished
    # being read. Joining does not go through `enter_conversation`, which is
    # where every other switch settles this.
    socket = ReadMarkers.advance(socket)

    Phoenix.PubSub.subscribe(RetroHexChat.PubSub, Topics.channel(channel_name))
    Phoenix.PubSub.subscribe(RetroHexChat.PubSub, Topics.channel_calls(channel_name))
    client_meta = PresenceHelpers.session_meta(socket)
    PresenceHelpers.safe_track_user(Topics.channel(channel_name), session.nickname, client_meta)

    new_session =
      session
      |> Session.add_channel(channel_name)
      |> Session.set_active_channel(channel_name)

    socket
    |> assign(
      session: new_session,
      loading_channel: channel_name,
      show_status_tab: false
    )
    |> ConversationsReadModel.touch_channel_activity(channel_name)
    |> GroupCallReadModel.refresh(channel_name)
    |> GroupCallEvents.rehydrate()
    |> tap(fn _ -> send_update(Composer, id: Composer.id(), reset_input: true) end)
    |> Conversation.load_roster()
    |> load_channel_user_count(channel_name)
    |> load_channel_messages_with_pagination(channel_name)
    |> assign(loading_channel: nil)
    |> maybe_show_welcome(channel_name, new_session)
    |> push_event("tip_trigger", %{tip: "first_join"})
    |> push_event("channel_joined_flash", %{channel: channel_name})
    |> SessionHelpers.push_reconnect_state()
    |> ConversationsReadModel.load_discovery()
    |> Address.sync()
  end

  defp setup_joined_channel(socket, channel_name, session, :background) do
    Phoenix.PubSub.subscribe(RetroHexChat.PubSub, Topics.channel(channel_name))
    Phoenix.PubSub.subscribe(RetroHexChat.PubSub, Topics.channel_calls(channel_name))
    client_meta = PresenceHelpers.session_meta(socket)
    PresenceHelpers.safe_track_user(Topics.channel(channel_name), session.nickname, client_meta)

    new_session = Session.add_channel(session, channel_name)

    socket
    |> assign(session: new_session)
    |> ConversationsReadModel.touch_channel_activity(channel_name)
    |> GroupCallReadModel.refresh(channel_name)
    |> GroupCallEvents.rehydrate()
    |> load_channel_user_count(channel_name)
    |> push_event("channel_joined_flash", %{channel: channel_name})
    |> SessionHelpers.push_reconnect_state()
    |> ConversationsReadModel.load_discovery()
  end

  @spec part_channel(Phoenix.LiveView.Socket.t(), String.t(), String.t() | nil) ::
          Phoenix.LiveView.Socket.t()
  def part_channel(socket, channel_name, reason \\ nil) do
    session = socket.assigns.session

    try do
      Server.part(channel_name, session.nickname, reason)
    rescue
      e ->
        Logger.warning("Failed to part #{channel_name}: #{inspect(e)}")
        :ok
    end

    Phoenix.PubSub.unsubscribe(RetroHexChat.PubSub, Topics.channel(channel_name))
    Phoenix.PubSub.unsubscribe(RetroHexChat.PubSub, Topics.channel_calls(channel_name))
    PresenceHelpers.safe_untrack_user(Topics.channel(channel_name), session.nickname)

    # Leaving takes the room off the auto-join list, and it does so here rather
    # than at one caller, because there is more than one way to leave: the
    # command, the row's menu, the tab's close button. Wired at the command
    # only, the other two left a room you had walked out of still waiting to be
    # walked back into on the next connect.
    new_session =
      session
      |> Session.remove_channel(channel_name)
      |> drop_from_autojoin(channel_name)

    unread_counts = UnreadTracker.reset(socket.assigns.unread_counts, channel_name)
    highlight = MapSet.delete(socket.assigns.highlight_channels, channel_name)
    flash = MapSet.delete(socket.assigns.flash_channels, channel_name)

    socket =
      assign(socket,
        session: new_session,
        unread_counts: unread_counts,
        highlight_channels: highlight,
        flash_channels: flash
      )
      |> Persistence.maybe_persist_autojoin_list(new_session)
      |> ConversationsReadModel.drop_channel_activity(channel_name)
      |> GroupCallReadModel.mark_inactive(channel_name)

    socket =
      if new_session.active_channel do
        socket
        |> Conversation.load_roster()
        |> load_channel_messages_with_pagination(new_session.active_channel)
      else
        socket
        |> assign(oldest_message_id: nil, has_more: false)
        |> Conversation.load_roster()
        |> MessageViewport.reset([])
      end

    socket
    |> SessionHelpers.push_reconnect_state()
    |> ConversationsReadModel.load_discovery()
  end

  @spec part_channel_after_kick(Phoenix.LiveView.Socket.t(), String.t()) ::
          Phoenix.LiveView.Socket.t()
  # Being removed leaves the auto-join list the way leaving does. The list says
  # which rooms to walk into on connect, and a room that just put you out is not
  # one of them — left on it, a ban replays its refusal every single connect.
  # It costs nothing to be wrong about: rejoining puts the room back.
  defp drop_from_autojoin(session, channel_name) do
    if session.identified do
      case AutoJoinList.remove_entry(session.autojoin_list, channel_name) do
        {:ok, list} -> Session.set_autojoin_list(session, list)
        {:error, :not_found} -> session
      end
    else
      session
    end
  end

  def part_channel_after_kick(socket, channel_name) do
    Phoenix.PubSub.unsubscribe(RetroHexChat.PubSub, Topics.channel(channel_name))
    Phoenix.PubSub.unsubscribe(RetroHexChat.PubSub, Topics.channel_calls(channel_name))

    PresenceHelpers.safe_untrack_user(
      Topics.channel(channel_name),
      socket.assigns.session.nickname
    )

    new_session =
      socket.assigns.session
      |> Session.remove_channel(channel_name)
      |> drop_from_autojoin(channel_name)

    socket =
      socket
      |> assign(session: new_session)
      |> Persistence.maybe_persist_autojoin_list(new_session)
      |> ConversationsReadModel.drop_channel_activity(channel_name)
      |> GroupCallReadModel.mark_inactive(channel_name)

    if new_session.active_channel do
      socket
      |> Conversation.load_roster()
      |> load_channel_messages_with_pagination(new_session.active_channel)
      |> ConversationsReadModel.load_discovery()
    else
      socket
      |> assign(oldest_message_id: nil, has_more: false)
      |> Conversation.load_roster()
      |> MessageViewport.reset([])
      |> ConversationsReadModel.load_discovery()
    end
  end

  @spec load_channel_user_count(Phoenix.LiveView.Socket.t(), String.t()) ::
          Phoenix.LiveView.Socket.t()
  def load_channel_user_count(socket, channel_name) do
    {members, guests, state} =
      case Server.get_state(channel_name) do
        {:ok, state} -> {state.member_count, Map.get(state, :guests, []), state}
        {:error, _} -> {0, [], %{}}
      end

    # The count beside a channel is everybody in it — members and the visitors
    # watching without an account. The guests are kept by name as well: they
    # change on a broadcast of their own, and the user list names them apart.
    # The channel's language and category come from the same read; they
    # change on broadcasts of their own too.
    assign(socket,
      channel_user_counts:
        Map.put(socket.assigns.channel_user_counts, channel_name, members + length(guests)),
      channel_guests: Map.put(socket.assigns.channel_guests, channel_name, guests),
      channel_locales:
        Map.put(socket.assigns.channel_locales, channel_name, Map.get(state, :locale)),
      channel_categories:
        Map.put(socket.assigns.channel_categories, channel_name, Map.get(state, :category))
    )
  end

  @doc """
  The visitors watching a channel changed: move the count beside it by the
  difference and keep the new list of guest names.
  """
  @spec put_channel_guests(Phoenix.LiveView.Socket.t(), String.t(), [String.t()]) ::
          Phoenix.LiveView.Socket.t()
  def put_channel_guests(socket, channel_name, guests) do
    known = socket.assigns.channel_guests
    delta = length(guests) - length(Map.get(known, channel_name, []))

    assign(socket,
      channel_user_counts:
        Map.update(
          socket.assigns.channel_user_counts,
          channel_name,
          length(guests),
          &max(&1 + delta, 0)
        ),
      channel_guests: Map.put(known, channel_name, guests)
    )
  end

  @spec load_channel_messages_with_pagination(Phoenix.LiveView.Socket.t(), String.t()) ::
          Phoenix.LiveView.Socket.t()
  @spec load_channel_messages_with_pagination(
          Phoenix.LiveView.Socket.t(),
          String.t(),
          pos_integer()
        ) ::
          Phoenix.LiveView.Socket.t()
  def load_channel_messages_with_pagination(socket, channel_name, limit \\ 50) do
    # Both filters go through `Page.filter/2`, so neither can shorten the page
    # into claiming there is nothing older. `has_more` and the cursor come from
    # what the database returned, before anything was hidden.
    page =
      channel_name
      |> Queries.list_messages(limit: limit)
      |> Page.filter(&(not Messages.cleared_from_conversation?(socket, channel_name, &1)))
      |> Messages.visible_channel_page(socket.assigns.session.ignore_list)

    stream_items =
      page.items
      |> Enum.reverse()
      |> StreamItem.from_messages()

    socket
    |> assign(
      oldest_message_id: page.next_cursor,
      has_more: page.has_more,
      loaded_message_count: length(page.items)
    )
    |> ReadMarkers.put_boundary(stream_items)
    |> MessageViewport.reset(stream_items)
  end

  @doc """
  Shows the channel's welcome (`/setwelcome`) to whoever enters it — joining
  or watching — once a session, and never to the one who set it.
  """
  @spec maybe_show_welcome(Phoenix.LiveView.Socket.t(), String.t(), Session.t()) ::
          Phoenix.LiveView.Socket.t()
  def maybe_show_welcome(socket, channel_name, session) do
    case Server.get_welcome(channel_name) do
      {:ok, nil} ->
        socket

      {:ok, %{message: message, set_by: set_by}} ->
        if session.nickname != set_by and not Session.welcomed_channel?(session, channel_name) do
          new_session = Session.add_welcomed_channel(session, channel_name)

          socket
          |> assign(session: new_session)
          |> Messages.system_event(dgettext("chat", "[Welcome] %{message}", message: message))
        else
          socket
        end
    end
  end

  @spec ensure_channel_exists(String.t()) :: :ok | {:error, term()}
  def ensure_channel_exists(channel_name) do
    case ChannelSupervisor.ensure_started(channel_name) do
      {:ok, _pid} -> :ok
      {:error, reason} -> {:error, reason}
    end
  end

  @spec handle_set_topic(Phoenix.LiveView.Socket.t(), String.t(), String.t()) ::
          Phoenix.LiveView.Socket.t()
  def handle_set_topic(socket, channel, topic) do
    case Server.set_topic(channel, socket.assigns.session.nickname, topic) do
      :ok ->
        socket

      {:error, msg} ->
        Messages.error_event(socket, msg)
    end
  end

  @spec cleanup_channels(Session.t(), String.t() | nil) :: :ok
  def cleanup_channels(session, reason \\ nil) do
    alias RetroHexChat.Services.NickServ
    NickServ.cancel_identify_timer(session.nickname)

    reason = reason || dgettext("chat", "Connection lost")
    truncated = String.slice(reason, 0, 200)

    Departure.part_all(session.nickname, session.channels, truncated)
  end

  @spec validate_target_online(String.t()) :: :ok | {:error, String.t()}
  def validate_target_online(target) do
    case Server.get_state("#lobby") do
      {:ok, state} ->
        member_nicks = Enum.map(state.members, fn {nick, _role} -> nick end)

        if target in member_nicks do
          :ok
        else
          {:error, dgettext("chat", "* User '%{target}' not found", target: target)}
        end

      {:error, _} ->
        {:error, dgettext("chat", "* User '%{target}' not found", target: target)}
    end
  end
end
