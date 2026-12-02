defmodule RetroHexChatWeb.ChatLive.PubsubHandlers.Membership do
  @moduledoc """
  PubSub handlers for membership changes: user joined/left, nick changes,
  force disconnect/rename, and NickServ identification.
  """

  import Phoenix.Component, only: [assign: 2]
  import Phoenix.LiveView, only: [push_event: 3, send_update: 2]

  use Gettext, backend: RetroHexChatWeb.Gettext

  use Phoenix.VerifiedRoutes,
    endpoint: RetroHexChatWeb.Endpoint,
    router: RetroHexChatWeb.Router,
    statics: RetroHexChatWeb.static_paths()

  import RetroHexChatWeb.ChatLive.Helpers,
    only: [
      system_event: 2,
      push_status_message: 3,
      play_event_sound: 3,
      maybe_fire_autorespond: 5,
      maybe_persist_notify_list: 2,
      rebuild_nick_color_fn: 2,
      clear_reconnect_state: 1,
      load_persisted_data: 1,
      mark_identified: 1
    ]

  alias RetroHexChat.Accounts.Session
  alias RetroHexChat.Channels.Server
  alias RetroHexChat.Chat.{IgnoreList, Roster, SoundSettings}
  alias RetroHexChat.Nickname
  alias RetroHexChat.Presence.{NotifyList, Tracker}
  alias RetroHexChat.Services.NickServ
  alias RetroHexChat.Topics
  alias RetroHexChatWeb.App.Paths
  alias RetroHexChatWeb.ChatLive.CommandDispatch
  alias RetroHexChatWeb.ChatLive.Components.{ChannelCentralDialog, HoverCard, Nicklist}
  alias RetroHexChatWeb.ChatLive.Helpers.Channel, as: ChannelHelpers
  alias RetroHexChatWeb.ChatLive.Helpers.Conversation
  alias RetroHexChatWeb.ChatLive.Visitor

  # ── User joined/left/nick_changed ─────────────────────────

  def handle_info({:user_joined, %{nickname: nick} = payload}, socket) do
    msg = dgettext("chat", "%{nickname} has joined the channel", nickname: nick)
    role = Map.get(payload, :role, :regular)
    channel = Map.get(payload, :channel)
    user = Roster.channel_member(nick, role)

    socket =
      socket
      |> increment_channel_user_count(channel)
      |> maybe_refresh_cc(channel)

    if active_channel?(socket, channel) do
      users = upsert_channel_user(socket.assigns.conversation_members, user)

      {:halt,
       socket
       |> assign(conversation_members: users)
       |> Nicklist.upsert(user)
       |> play_event_sound(:join, socket.assigns.session)
       |> system_event(msg)
       |> maybe_fire_autorespond(
         :on_join,
         channel,
         nick,
         &CommandDispatch.dispatch_command/4
       )}
    else
      {:halt, socket}
    end
  end

  def handle_info({:user_left, %{nickname: nick, reason: reason} = payload}, socket) do
    msg =
      if reason do
        dgettext("chat", "%{nickname} has left (%{reason})", nickname: nick, reason: reason)
      else
        dgettext("chat", "%{nickname} has left", nickname: nick)
      end

    channel = Map.get(payload, :channel)

    socket =
      socket
      |> decrement_channel_user_count(channel)
      |> maybe_refresh_cc(channel)

    if active_channel?(socket, channel) do
      users =
        Enum.reject(socket.assigns.conversation_members, &Nickname.equal?(&1.nickname, nick))

      socket =
        socket
        |> assign(conversation_members: users)
        |> Nicklist.remove(nick)
        |> play_event_sound(:part, socket.assigns.session)
        |> system_event(msg)

      socket =
        if reason == "Changing nickname" do
          socket
        else
          maybe_fire_autorespond(
            socket,
            :on_part,
            channel,
            nick,
            &CommandDispatch.dispatch_command/4
          )
        end

      {:halt, socket}
    else
      {:halt, socket}
    end
  end

  def handle_info({:nick_changed, %{old_nick: old_nick, new_nick: new_nick} = payload}, socket) do
    channel = Map.get(payload, :channel, socket.assigns.session.active_channel)

    msg =
      dgettext("chat", "%{old_nick} is now known as %{new_nick}",
        old_nick: old_nick,
        new_nick: new_nick
      )

    socket =
      if NotifyList.tracking?(socket.assigns.session.notify_list, old_nick) do
        session = socket.assigns.session
        updated_list = NotifyList.update_nickname(session.notify_list, old_nick, new_nick)
        new_session = Session.set_notify_list(session, updated_list)

        socket
        |> assign(session: new_session)
        |> maybe_persist_notify_list(new_session)
        |> push_status_message(
          dgettext("chat", "* Your notify list buddy %{old_nick} is now known as %{new_nick}",
            old_nick: old_nick,
            new_nick: new_nick
          ),
          :notify_rename
        )
      else
        socket
      end

    socket =
      if IgnoreList.get_entry(socket.assigns.session.ignore_list, old_nick) do
        session = socket.assigns.session
        updated_list = IgnoreList.update_nickname(session.ignore_list, old_nick, new_nick)
        new_session = Session.set_ignore_list(session, updated_list)
        assign(socket, session: new_session)
      else
        socket
      end

    socket =
      socket
      |> rename_pm_state(old_nick, new_nick)
      |> maybe_reload_private_roster(new_nick)

    # Dismiss nick hover card if it's showing the old nick (T023). The component
    # owns the card and clears + pushes `dismiss_hover_card` itself when its nick matches.
    send_update(HoverCard, id: HoverCard.id(), action: {:dismiss_if_nick, old_nick})

    if active_channel?(socket, channel) do
      users =
        Enum.map(socket.assigns.conversation_members, fn user ->
          rename_channel_user(user, old_nick, new_nick)
        end)

      {:halt,
       socket
       |> assign(conversation_members: users)
       |> Nicklist.reset(users)
       |> system_event(msg)
       |> maybe_fire_autorespond(
         :on_nick_change,
         channel,
         new_nick,
         &CommandDispatch.dispatch_command/4
       )}
    else
      {:halt, socket}
    end
  end

  def handle_info(
        {:user_away_changed, %{nickname: nick, away: away, away_message: message} = payload},
        socket
      ) do
    channel = Map.get(payload, :channel)

    if active_channel?(socket, channel) do
      users =
        Enum.map(socket.assigns.conversation_members, fn user ->
          update_channel_user_away(user, nick, away, message)
        end)

      {:halt,
       socket
       |> assign(conversation_members: users)
       |> Nicklist.reset(users)
       |> maybe_update_hover_away(nick, away, message)}
    else
      {:halt, socket}
    end
  end

  # ── Force disconnect/rename ───────────────────────────────

  def handle_info({:force_disconnect, %{reason: reason} = payload}, socket) do
    unless socket.assigns[:skip_channel_cleanup] || Map.get(payload, :skip_channel_cleanup, false) do
      cleanup_channels(socket.assigns.session, reason)
    end

    maybe_ack_force_disconnect(payload)

    {:halt,
     socket
     |> assign(skip_channel_cleanup: true)
     |> assign(skip_whowas_record: Map.get(payload, :skip_whowas, false))
     |> maybe_clear_reconnect_state(payload)
     |> push_event("intentional_disconnect", %{})
     |> push_event("clear_client_state", %{})
     |> Phoenix.LiveView.redirect(to: Paths.session_clear_path(socket, reason))}
  end

  def handle_info({:force_rename, %{reason: reason}}, socket) do
    old_nickname = socket.assigns.session.nickname
    guest_nick = "Guest_#{:rand.uniform(99999)}"

    session =
      socket.assigns.session
      |> Session.update_nickname(guest_nick)
      |> Session.set_identified(false)

    Phoenix.PubSub.unsubscribe(RetroHexChat.PubSub, Topics.inbox(old_nickname))
    Phoenix.PubSub.subscribe(RetroHexChat.PubSub, Topics.inbox(guest_nick))

    msg =
      dgettext("chat", "[NickServ] %{reason}. You are now %{nickname}",
        reason: reason,
        nickname: guest_nick
      )

    {:halt,
     socket
     |> assign(session: session)
     |> system_event(msg)}
  end

  # ── NickServ identified ───────────────────────────────────

  def handle_info({:nickserv_identified, %{nickname: nick}}, socket) do
    session = socket.assigns.session

    if nick == session.nickname do
      new_session =
        session
        |> mark_identified()
        |> load_persisted_data()

      {:halt,
       socket
       |> assign(session: new_session, muted: SoundSettings.muted?(new_session.sound_settings))
       |> rebuild_nick_color_fn(new_session)
       |> push_status_message(
         dgettext("chat", "You are now identified as %{nickname}", nickname: nick),
         :system
       )}
    else
      {:halt, socket}
    end
  end

  # ── NickServ dropped ──────────────────────────────────────

  # The registration this session was identified against is gone — dropped by
  # the person themselves, or by an administrator. Either way the flag has to
  # come down: everything it guards writes against a nickname the database no
  # longer has, and the nickname keeps whatever privileges being identified
  # granted it until something says otherwise.
  def handle_info({:nickserv_dropped, %{nickname: nick}}, socket) do
    session = socket.assigns.session

    if nick == session.nickname and session.identified do
      {:halt,
       socket
       |> assign(session: Session.set_identified(session, false))
       |> push_status_message(
         dgettext("chat", "Registration dropped — you are no longer identified as %{nickname}.",
           nickname: nick
         ),
         :system
       )}
    else
      {:halt, socket}
    end
  end

  # ── Visitors watching a channel ────────────────────────────

  def handle_info({:watchers_changed, %{channel: channel, guests: guests}}, socket) do
    {:halt,
     socket
     |> ChannelHelpers.put_channel_guests(channel, guests)
     |> maybe_refresh_cc(channel)}
  end

  # A visitor began reading the room. The channel says so for the room's bots,
  # which greet arrivals; this screen draws the visitor from the
  # `:watchers_changed` the channel sends alongside it, so there is nothing
  # left here to do.
  def handle_info({:visitor_arrived, _payload}, socket), do: {:halt, socket}

  # Only a visitor was watching; a member's view of the room is unchanged.
  def handle_info({:watch_closed, %{channel: channel}}, socket) do
    if Visitor.visitor?(socket),
      do: {:halt, Visitor.watch_closed(socket, channel)},
      else: {:halt, socket}
  end

  # ── Catch-all: pass unhandled to next hook ────────────────

  def handle_info(_, socket), do: {:cont, socket}

  # ── Private helpers ───────────────────────────────────────

  # Member-count change while Channel Central is open → drive the island's refresh.
  # The component self-guards on the open channel and no-ops otherwise.
  defp maybe_refresh_cc(socket, channel) do
    send_update(ChannelCentralDialog, id: ChannelCentralDialog.id(), refresh: channel)
    socket
  end

  defp increment_channel_user_count(socket, nil), do: socket

  defp increment_channel_user_count(socket, channel) do
    counts = socket.assigns.channel_user_counts
    current = Map.get(counts, channel, 0)
    assign(socket, channel_user_counts: Map.put(counts, channel, current + 1))
  end

  defp decrement_channel_user_count(socket, nil), do: socket

  defp decrement_channel_user_count(socket, channel) do
    counts = socket.assigns.channel_user_counts
    current = Map.get(counts, channel, 0)
    assign(socket, channel_user_counts: Map.put(counts, channel, max(current - 1, 0)))
  end

  defp active_channel?(_socket, nil), do: true

  defp active_channel?(socket, channel) do
    socket.assigns.session.active_channel == channel
  end

  defp upsert_channel_user(users, user) do
    users
    |> Enum.reject(&Nickname.equal?(&1.nickname, user.nickname))
    |> then(&[user | &1])
  end

  defp rename_channel_user(user, old_nick, new_nick) do
    if Nickname.equal?(user.nickname, old_nick), do: %{user | nickname: new_nick}, else: user
  end

  defp update_channel_user_away(user, nick, away, message) do
    if Nickname.equal?(user.nickname, nick) do
      Map.merge(user, %{away: away, away_message: message})
    else
      user
    end
  end

  defp rename_pm_state(socket, old_nick, new_nick) do
    session = socket.assigns.session
    open_pm_tabs = socket.assigns[:open_pm_tabs] || []
    old_pm_key = "pm:#{old_nick}"
    new_pm_key = "pm:#{new_nick}"

    socket
    |> assign(
      session: Session.rename_pm_conversation(session, old_nick, new_nick),
      open_pm_tabs: rename_list_value(open_pm_tabs, old_nick, new_nick),
      unread_counts: rename_count_key(socket.assigns.unread_counts, old_pm_key, new_pm_key),
      flash_channels: rename_set_key(socket.assigns.flash_channels, old_pm_key, new_pm_key),
      muted_channels: rename_set_key(socket.assigns.muted_channels, old_pm_key, new_pm_key),
      away_replied_to: rename_set_key(socket.assigns.away_replied_to, old_nick, new_nick),
      pm_typing_from: rename_optional_value(socket.assigns.pm_typing_from, old_nick, new_nick)
    )
  end

  defp rename_count_key(counts, old_key, new_key) do
    case Map.pop(counts, old_key) do
      {nil, updated_counts} ->
        updated_counts

      {count, updated_counts} ->
        Map.update(updated_counts, new_key, count, &(&1 + count))
    end
  end

  defp rename_list_value(values, old_value, new_value) do
    values
    |> Enum.map(fn
      ^old_value -> new_value
      value -> value
    end)
    |> Enum.uniq()
  end

  defp rename_set_key(set, old_key, new_key) do
    if MapSet.member?(set, old_key) do
      set
      |> MapSet.delete(old_key)
      |> MapSet.put(new_key)
    else
      set
    end
  end

  defp rename_optional_value(value, old_nick, new_nick) when value == old_nick, do: new_nick
  defp rename_optional_value(value, _old_nick, _new_nick), do: value

  # If the hover card is showing this nick, update its away state in place. The
  # component owns the card and applies the change only when its nick matches.
  defp maybe_update_hover_away(socket, nick, away, message) do
    send_update(HoverCard, id: HoverCard.id(), action: {:update_away, nick, away, message})
    socket
  end

  # Being signed out clears what this browser had on screen; being asked to make
  # room for another screen does not. The person is coming back to this browser,
  # and the snapshot is the reason coming back does not start from nothing.
  defp maybe_clear_reconnect_state(socket, %{keep_reconnect_state: true}), do: socket
  defp maybe_clear_reconnect_state(socket, _payload), do: clear_reconnect_state(socket)

  defp maybe_ack_force_disconnect(%{cleanup_ack: {pid, ref}}) when is_pid(pid) do
    send(pid, {:force_disconnect_ack, ref})
    :ok
  end

  defp maybe_ack_force_disconnect(_payload), do: :ok

  defp cleanup_channels(session, reason) do
    NickServ.cancel_identify_timer(session.nickname)
    reason = reason || dgettext("chat", "Connection lost")

    Enum.each(session.channels, fn channel ->
      try do
        Tracker.untrack_user(Topics.channel(channel), session.nickname)
        Server.part(channel, session.nickname, reason)
      rescue
        e ->
          require Logger
          Logger.warning("Failed to part #{channel} during cleanup: #{inspect(e)}")
          :ok
      end
    end)
  end

  # A rename reaches the private conversation's user list the same way it reaches
  # its tab: the peer is now addressed by another name, so the roster is asked
  # again rather than patched.
  @spec maybe_reload_private_roster(Phoenix.LiveView.Socket.t(), String.t()) ::
          Phoenix.LiveView.Socket.t()
  defp maybe_reload_private_roster(socket, nick) do
    if Conversation.active_private_participant?(socket.assigns.session, nick) do
      Conversation.load_roster(socket)
    else
      socket
    end
  end
end
