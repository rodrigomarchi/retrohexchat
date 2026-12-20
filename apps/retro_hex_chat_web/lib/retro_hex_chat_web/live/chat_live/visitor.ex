defmodule RetroHexChatWeb.ChatLive.Visitor do
  @moduledoc """
  The chat as somebody without an account sees it.

  The desktop opened with no nickname in the session is not sent away: it
  renders the same screen, on `#lobby` or the channel its address names, with the conversation arriving live. A visitor
  can open the public channels and read them, move between them and scroll
  their history — and nothing else. Every action, from sending a line to
  right-clicking a nick, opens the sign-in window instead, and signing in there
  lands them back on the channel they were reading.

  A visitor is a watcher, never a member (`Channels.Server.watch/3`). They get
  a guest name (`Guest` and digits, reserved so no account can take one) that
  belongs to the browser, not the tab — every tab of one browser shares it, and
  no two browsers hold the same one (`Accounts.GuestNames`) — and are listed
  under it in a section of the user list of their own,
  counted beside the channel — but they do not join it, hold no role, announce
  nothing and leave nothing behind when the tab closes. Which
  channels they may open is the channel's own answer — the server refuses a
  room a stranger may not see.

  The gate is a `:handle_event` hook attached before every other one, so it
  sees each event the browser sends before the chat's own handlers do. Three
  outcomes:

    * reading the conversation — scrolling, moving between rooms, the sidebar,
      the user list, search — goes through untouched;
    * opening or closing a room is answered here, by watching instead of
      joining;
    * what the browser reports on its own (permissions, tips, viewport) is
      dropped without a word, and anything the reader did deliberately opens
      the sign-in window.

  The visitor sees the same screen a member does; only what it does differs.
  A live component with events of its own is out of the hook's reach, so the
  composer is drawn but `inert`, under a pane that opens the sign-in window;
  the always-mounted tools in `hidden_windows/0` are left out; and the gate
  mounts no managed window but the sign-in one.
  """

  use Gettext, backend: RetroHexChatWeb.Gettext

  import Phoenix.Component, only: [assign: 2]
  import Phoenix.LiveView, only: [attach_hook: 4, push_patch: 2]

  alias RetroHexChat.Accounts.GuestNames
  alias RetroHexChat.Accounts.Session
  alias RetroHexChat.Channels.Name
  alias RetroHexChat.Channels.Server
  alias RetroHexChat.Chat.KeyBindings
  alias RetroHexChat.Topics
  alias RetroHexChatWeb.Analytics
  alias RetroHexChatWeb.App.Paths
  alias RetroHexChatWeb.App.ReturnTo
  alias RetroHexChatWeb.ChatLive.ChannelListEvents
  alias RetroHexChatWeb.ChatLive.ConversationsReadModel
  alias RetroHexChatWeb.ChatLive.Helpers.Channel, as: ChannelHelpers
  alias RetroHexChatWeb.ChatLive.Helpers.Conversation
  alias RetroHexChatWeb.ChatLive.Helpers.Messages
  alias RetroHexChatWeb.PerLocale
  alias RetroHexChatWeb.PublicPages
  alias RetroHexChatWeb.Site.Address

  # What the sign-in window says the visitor tried to use. `:feature` is the
  # catch-all for an action with no better name.
  @features %{
    "chat" => :chat,
    "games" => :games,
    "calls" => :calls,
    "space" => :space,
    "p2p" => :p2p,
    "links" => :links,
    "paint" => :paint,
    "ascii_art" => :ascii_art,
    "radio" => :radio,
    "dos" => :dos,
    "reactos" => :reactos,
    "kolibrios" => :kolibrios,
    "riscos" => :riscos,
    "atarist" => :atarist,
    "dsl" => :dsl,
    "pdp11" => :pdp11,
    "feature" => :feature
  }

  @type feature ::
          :chat
          | :games
          | :calls
          | :space
          | :p2p
          | :links
          | :paint
          | :ascii_art
          | :radio
          | :dos
          | :reactos
          | :kolibrios
          | :riscos
          | :atarist
          | :dsl
          | :pdp11
          | :feature

  # Reading the conversation. These reach the chat's own handlers unchanged.
  @reading_events ~w(
    load_more scroll_to_bottom jump_to_first_unread scroll_to_message_missing
    scroll_to_reply_parent
    window_closed close_all_context_menus close_dialog
    toggle_conversations toggle_nicklist conversations_toggle_section
    conversations_browse_all conversations_browse_category channel_list toggle_channel_list
    channel_list_filter
    channel_hover switch_to_status window_next window_prev window_select
    toggle_search close_search search_input search_next search_prev
    search_navigate search_toggle_filter search_highlight_count
    toggle_mute mute_state_sync tab_focused viewport_info desktop_notify_permission
    ping lag_update rum_session help_topics toggle_cheatsheet help_nav_tab help_search
  )

  # What the browser says on its own, not something the reader did. Nothing
  # to ask them about, and nothing a visitor has to keep.
  @background_events ~w(
    tips_seen tips_suppressed_changed restore_session recent_commands_loaded
    push_subscription_created push_subscription_removed push_subscription_state
    push_subscription_failed pm_typing pm_stop_typing channel_joined_flash
    nick_hover nick_hover_dismiss
  )

  # Keyboard actions that only move around what is already on screen.
  @reading_shortcuts ~w(
    window_next window_prev window_1 window_2 window_3 window_4 window_5
    window_6 window_7 window_8 window_9 toggle_search toggle_cheatsheet open_help
  )a

  @doc """
  The always-mounted windows a visitor does not get, button included. Each is a
  tool with events of its own, out of the gate's reach, and a layout saved on
  this browser by somebody signed in would otherwise reopen it.
  """
  @spec hidden_windows() :: [String.t()]
  def hidden_windows, do: ~w(channel-central url-catcher)

  @doc """
  The session a visitor's chat runs on: no nickname, nothing joined, nothing to
  persist. No domain call accepts an empty nickname, so nothing can be done in
  a visitor's name even by a path the gate failed to close.
  """
  @spec session() :: Session.t()
  def session, do: Session.new("")

  @doc "Whether the socket belongs to a visitor."
  @spec visitor?(Phoenix.LiveView.Socket.t() | map()) :: boolean()
  def visitor?(%{assigns: assigns}), do: Map.get(assigns, :visitor?, false) == true
  def visitor?(_socket), do: false

  @doc """
  Puts a connected visitor's chat on screen: the gate, the server-wide topics
  everybody hears, the default channel and the one a link asked for.

  Attach before the chat's own event hooks — the gate has to run first.
  """
  @spec attach_gate(Phoenix.LiveView.Socket.t()) :: Phoenix.LiveView.Socket.t()
  def attach_gate(socket) do
    attach_hook(socket, :visitor_gate, :handle_event, &gate/3)
  end

  @doc """
  Opens the default channel, then the one the address names (`/c/:channel`),
  when it may be watched.
  """
  @spec enter(Phoenix.LiveView.Socket.t(), map()) :: Phoenix.LiveView.Socket.t()
  def enter(socket, params) do
    Phoenix.PubSub.subscribe(RetroHexChat.PubSub, Topics.announcements())
    Phoenix.PubSub.subscribe(RetroHexChat.PubSub, Topics.server_settings())
    # Who is playing what is something to read, like the list it is drawn in.
    Phoenix.PubSub.subscribe(RetroHexChat.PubSub, Topics.games_board())
    send(self(), :refresh_games_playing)

    default_channel = Server.default_channel()
    guest = GuestNames.claim_reading(socket.assigns.browser_id, socket.assigns[:locale])

    # What a room's bots say to this visitor alone — a greeting on arrival —
    # is addressed to the guest name. Subscribed before watching, because
    # watching is what makes them speak.
    Phoenix.PubSub.subscribe(RetroHexChat.PubSub, Topics.inbox(guest))

    socket
    |> assign(visitor_nick: guest)
    |> watch_channel(default_channel)
    |> maybe_watch(params["channel"] && Name.ensure_prefix(params["channel"]), default_channel)
  end

  @doc """
  The paths a visitor's links may still follow: the addresses of the one
  desktop — the pages of the site, help, a channel, an
  invitation, the sign-in window — and the language switch, in the reader's
  language and without it. A path ending in `/` opens everything below it, any
  other only itself. Anything else asks them to sign in (`VisitorLinkGuardHook`).
  """
  @spec open_paths() :: [String.t()]
  def open_paths, do: PerLocale.fetch({__MODULE__, :open_paths}, &build_open_paths/0)

  defp build_open_paths do
    pages = ["/chat/help", "/c", "/connect", "/join", "/watch" | PublicPages.paths()]
    localized = Enum.uniq(pages ++ Enum.map(pages, &PublicPages.localized_path/1))

    Enum.uniq(["/chat", "/locale/" | Enum.flat_map(localized, &with_subpaths/1)])
  end

  defp with_subpaths("/"), do: ["/"]
  defp with_subpaths(path), do: [path, String.trim_trailing(path, "/") <> "/"]

  @doc "The feature a `signup` value names; anything unknown is the generic one."
  @spec feature_named(term()) :: feature()
  def feature_named(name), do: Map.get(@features, name, :feature)

  @doc "What the sign-in window says the visitor was trying to use."
  @spec feature_message(feature()) :: String.t()
  def feature_message(:chat), do: dgettext("chat", "Writing in the chat needs an account.")
  def feature_message(:games), do: dgettext("chat", "Games are for registered players.")
  def feature_message(:calls), do: dgettext("chat", "Calls are for registered members.")
  def feature_message(:space), do: dgettext("chat", "Spaces are for registered members.")

  def feature_message(:p2p),
    do: dgettext("chat", "Private sessions are for registered members.")

  def feature_message(:links), do: dgettext("chat", "You need an account to open links.")
  def feature_message(:paint), do: dgettext("chat", "Hex Paint is for registered members.")
  def feature_message(:ascii_art), do: dgettext("chat", "ASCII Art is for registered members.")
  def feature_message(:radio), do: dgettext("chat", "Hex Radio is for registered members.")
  def feature_message(:dos), do: dgettext("chat", "The DOS Prompt is for registered members.")
  def feature_message(:reactos), do: dgettext("chat", "The ReactOS PC is for registered members.")

  def feature_message(:kolibrios),
    do: dgettext("chat", "The KolibriOS PC is for registered members.")

  def feature_message(:riscos), do: dgettext("chat", "The RISC OS PC is for registered members.")
  def feature_message(:atarist), do: dgettext("chat", "The Atari ST is for registered members.")
  def feature_message(:dsl), do: dgettext("chat", "The DSL PC is for registered members.")
  def feature_message(:pdp11), do: dgettext("chat", "The PDP-11 is for registered members.")

  def feature_message(_feature), do: dgettext("chat", "This feature needs an account.")

  @doc "The icon the sign-in window draws beside `feature_message/1`."
  @spec feature_icon(feature()) :: atom()
  def feature_icon(:chat), do: :icon_chat
  def feature_icon(:games), do: :icon_joystick
  def feature_icon(:calls), do: :icon_toolbar_conference
  def feature_icon(:space), do: :icon_toolbar_community
  def feature_icon(:p2p), do: :icon_p2p
  def feature_icon(:links), do: :icon_link
  def feature_icon(:paint), do: :icon_paint
  def feature_icon(:ascii_art), do: :icon_ascii_art
  def feature_icon(:radio), do: :icon_radio
  def feature_icon(:dos), do: :icon_dos
  def feature_icon(:reactos), do: :icon_reactos
  def feature_icon(:kolibrios), do: :icon_kolibrios
  def feature_icon(:riscos), do: :icon_riscos
  def feature_icon(:atarist), do: :icon_atarist
  def feature_icon(:dsl), do: :icon_dsl
  def feature_icon(:pdp11), do: :icon_pdp11
  def feature_icon(_feature), do: :icon_lock

  defp maybe_watch(socket, channel, default) when is_binary(channel) and channel != default,
    do: watch_channel(socket, channel)

  defp maybe_watch(socket, _channel, _default), do: socket

  @doc """
  Brings a channel on screen without joining it. A channel already open is
  switched to; one the server refuses says so in the conversation.
  """
  @spec watch_channel(Phoenix.LiveView.Socket.t(), String.t()) :: Phoenix.LiveView.Socket.t()
  def watch_channel(socket, channel) do
    session = socket.assigns.session

    if channel in session.channels do
      socket
      |> assign(show_status_tab: false)
      |> Conversation.activate_channel(channel)
    else
      start_watching(socket, channel)
    end
  end

  # Subscribed before watching, so the state `watch/3` returns and the
  # arrivals and departures announced after it leave nobody out.
  defp start_watching(socket, channel) do
    Phoenix.PubSub.subscribe(RetroHexChat.PubSub, Topics.channel(channel))

    case Server.watch(channel, self(), socket.assigns.visitor_nick) do
      {:ok, state} ->
        session = Session.add_channel(socket.assigns.session, channel)

        socket
        |> assign(session: session, show_status_tab: false)
        |> Analytics.track("channel_watch", %{channel: channel})
        |> ConversationsReadModel.touch_channel_activity(channel)
        |> ChannelHelpers.put_channel_state(channel, state)
        |> Conversation.activate_channel(channel)
        |> then(&ChannelHelpers.maybe_show_welcome(&1, channel, &1.assigns.session))
        |> ConversationsReadModel.load_discovery()

      {:error, _reason} ->
        Phoenix.PubSub.unsubscribe(RetroHexChat.PubSub, Topics.channel(channel))

        Messages.error_event(
          socket,
          dgettext("chat", "%{channel} cannot be watched without an account.", channel: channel)
        )
    end
  end

  @doc "Closes a channel the visitor was watching and moves to the next one."
  @spec unwatch_channel(Phoenix.LiveView.Socket.t(), String.t()) :: Phoenix.LiveView.Socket.t()
  def unwatch_channel(socket, channel) do
    Server.unwatch(channel, self())
    leave(socket, channel)
  end

  @doc """
  The channel stopped being open to visitors — it went secret or locked, or
  its last member left a room nobody registered. Closes it with a line saying
  why.
  """
  @spec watch_closed(Phoenix.LiveView.Socket.t(), String.t()) :: Phoenix.LiveView.Socket.t()
  def watch_closed(socket, channel) do
    if channel in socket.assigns.session.channels do
      socket
      |> leave(channel)
      |> Messages.system_event(
        dgettext("chat", "%{channel} is no longer open to visitors.", channel: channel)
      )
    else
      socket
    end
  end

  defp leave(socket, channel) do
    Phoenix.PubSub.unsubscribe(RetroHexChat.PubSub, Topics.channel(channel))

    session = Session.remove_channel(socket.assigns.session, channel)

    socket =
      assign(socket,
        session: session,
        channel_user_counts: Map.delete(socket.assigns.channel_user_counts, channel),
        channel_guests: Map.delete(socket.assigns.channel_guests, channel)
      )
      |> ConversationsReadModel.drop_channel_activity(channel)
      |> ConversationsReadModel.load_discovery()

    case session.active_channel do
      nil -> assign(socket, show_status_tab: true)
      next -> Conversation.activate_channel(socket, next)
    end
  end

  @doc """
  Opens the sign-in window — `/connect` on the desktop — saying which
  `feature` needs an account. Whoever signs in there comes back to
  `return_to` when it is one of ours, and otherwise to the conversation they
  were reading.
  """
  @spec ask_to_sign_in(Phoenix.LiveView.Socket.t(), feature(), String.t() | nil) ::
          Phoenix.LiveView.Socket.t()
  def ask_to_sign_in(socket, feature, return_to \\ nil) do
    socket
    |> Analytics.track("signup_prompt", %{feature: feature})
    |> push_patch(to: Paths.visitor_sign_in_path(feature, way_back(socket, return_to)))
  end

  defp way_back(socket, return_to) do
    case ReturnTo.sanitize(return_to) do
      "/" -> Address.chat_address(socket.assigns)
      path -> path
    end
  end

  # ── The gate ──────────────────────────────────────────────────

  defp gate(event, _params, socket) when event in @reading_events, do: {:cont, socket}
  defp gate(event, _params, socket) when event in @background_events, do: {:halt, socket}

  # The window manager asks for a server-managed window it has to mount — on a
  # restored layout as much as on a click. Every one of them is a tool with
  # events of its own, out of this gate's reach, so a visitor mounts none but
  # the sign-in window. Not asked about: restoring a layout is not something
  # the reader did.
  defp gate("window_open", _params, socket), do: {:halt, socket}

  defp gate(event, %{"channel" => channel}, socket)
       when event in ~w(switch_channel channel_click conversations_join_popular) do
    {:halt, watch_channel(socket, channel)}
  end

  defp gate("channel_list_join", %{"channel" => channel}, socket) do
    {:halt, socket |> ChannelListEvents.close() |> watch_channel(channel)}
  end

  defp gate("switch_tab", %{"type" => "channel", "label" => channel}, socket),
    do: {:halt, watch_channel(socket, channel)}

  defp gate("switch_tab", %{"type" => "status"}, socket), do: {:cont, socket}

  defp gate("close_tab", %{"type" => "channel", "label" => channel}, socket),
    do: {:halt, unwatch_channel(socket, channel)}

  defp gate("close_channel_tab", %{"channel" => channel}, socket),
    do: {:halt, unwatch_channel(socket, channel)}

  defp gate("toolbar_action", %{"action" => action} = params, socket) do
    gate(action, Map.delete(params, "action"), socket)
  end

  defp gate("window_keydown", %{"key" => "Escape"}, socket), do: {:cont, socket}

  defp gate("window_keydown", params, socket),
    do: gate_shortcut(KeyBindings.find_action(KeyBindings.defaults(), params), socket)

  defp gate("shortcut_action", %{"action" => action}, socket) do
    gate_shortcut(
      Enum.find(@reading_shortcuts, &(Atom.to_string(&1) == action)) || :action,
      socket
    )
  end

  # A game of the arcade asks for an account and, once there is one, opens —
  # the game that was pressed, from a game's channel or a card about it. The
  # Arcade's folders are a catalogue anyone may browse, so opening the Arcade
  # without a game passes.
  defp gate("open_arcade", %{"game-id" => game_id}, socket) when is_binary(game_id),
    do: {:halt, ask_to_sign_in(socket, :games, Paths.chat_arcade_path(game_id))}

  defp gate("open_arcade", _params, socket), do: {:cont, socket}

  # A program asks for an account and, once there is one, opens.
  defp gate("open_paint", _params, socket),
    do: {:halt, ask_to_sign_in(socket, :paint, Paths.chat_window_path("paint"))}

  defp gate("open_ascii_art", _params, socket),
    do: {:halt, ask_to_sign_in(socket, :ascii_art, Paths.chat_window_path("ascii-art"))}

  defp gate("open_radio", _params, socket),
    do: {:halt, ask_to_sign_in(socket, :radio, Paths.chat_window_path("radio"))}

  defp gate("open_dos", _params, socket),
    do: {:halt, ask_to_sign_in(socket, :dos, Paths.chat_window_path("dos"))}

  defp gate("open_reactos", _params, socket),
    do: {:halt, ask_to_sign_in(socket, :reactos, Paths.chat_window_path("reactos"))}

  defp gate("open_kolibrios", _params, socket),
    do: {:halt, ask_to_sign_in(socket, :kolibrios, Paths.chat_window_path("kolibrios"))}

  defp gate("open_riscos", _params, socket),
    do: {:halt, ask_to_sign_in(socket, :riscos, Paths.chat_window_path("riscos"))}

  defp gate("open_atarist", _params, socket),
    do: {:halt, ask_to_sign_in(socket, :atarist, Paths.chat_window_path("atarist"))}

  defp gate("open_dsl", _params, socket),
    do: {:halt, ask_to_sign_in(socket, :dsl, Paths.chat_window_path("dsl"))}

  defp gate("open_pdp11", _params, socket),
    do: {:halt, ask_to_sign_in(socket, :pdp11, Paths.chat_window_path("pdp11"))}

  # A link of ours names where it led: signing in lands there.
  defp gate("visitor_link", %{"path" => path} = params, socket),
    do: {:halt, ask_to_sign_in(socket, feature_of("visitor_link", params), path)}

  defp gate(event, params, socket), do: {:halt, ask_to_sign_in(socket, feature_of(event, params))}

  # A key with no binding is typing, not an action — there is nothing to ask.
  defp gate_shortcut(nil, socket), do: {:halt, socket}
  defp gate_shortcut(action, socket) when action in @reading_shortcuts, do: {:cont, socket}
  defp gate_shortcut(_action, socket), do: {:halt, ask_to_sign_in(socket, :feature)}

  # Which feature an event belongs to, for the sentence the sign-in window
  # shows. Read from the event's name, the way the chat already groups them.
  defp feature_of("visitor_sign_in", _params), do: :chat
  defp feature_of("visitor_link", %{"feature" => feature}), do: feature_named(feature)
  defp feature_of(event, _params) when event in ~w(visitor_link confirm_open_tab), do: :links
  defp feature_of("arcade_" <> _rest, _params), do: :games
  defp feature_of("game_" <> _rest, _params), do: :games
  defp feature_of("p2p_" <> _rest, _params), do: :p2p
  defp feature_of("lobby_" <> _rest, _params), do: :p2p
  defp feature_of("group_call" <> _rest, _params), do: :calls
  defp feature_of("space_" <> _rest, _params), do: :space
  defp feature_of("paint_" <> _rest, _params), do: :paint
  defp feature_of("ascii_" <> _rest, _params), do: :ascii_art
  defp feature_of("radio_" <> _rest, _params), do: :radio
  defp feature_of("dos_" <> _rest, _params), do: :dos
  defp feature_of("reactos_" <> _rest, _params), do: :reactos
  defp feature_of("kolibrios_" <> _rest, _params), do: :kolibrios
  defp feature_of("riscos_" <> _rest, _params), do: :riscos
  defp feature_of("atarist_" <> _rest, _params), do: :atarist
  defp feature_of("dsl_" <> _rest, _params), do: :dsl
  defp feature_of("pdp11_" <> _rest, _params), do: :pdp11
  defp feature_of(_event, _params), do: :feature
end
