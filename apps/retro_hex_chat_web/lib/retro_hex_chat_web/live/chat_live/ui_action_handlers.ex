defmodule RetroHexChatWeb.ChatLive.UiActionHandlers do
  @moduledoc """
  Handle all ui_action dispatch results from command execution.

  Delegates to focused sub-modules under `UiActions.*`:
  - `Core` — query, focus a joined channel, channel list, clear, away, topic, whois, help, mode, kick, ban
  - `Notify` — notify list CRUD
  - `Ignore` — ignore list CRUD
  - `Perform` — perform list CRUD
  - `Aliases` — alias CRUD
  - `Scripting` — custom menus, autorespond, timers
  - `Autojoin` — auto-join list CRUD
  - `Invite` — send invite, toggle auto-join on invite
  - `Settings` — notice routing, bio, whowas
  - `Events` — the channel calendar: open, schedule, call off
  - `Games` — a seat at a game, offered to its channel

  NOT a hook module — public function called by CommandDispatch.
  """

  require Logger

  alias RetroHexChatWeb.ChatLive.UiActions

  @core_actions ~w(
    open_query focus_channel open_channel_list clear_chat set_away clear_away
    set_topic view_topic pin_message unpin_message
    show_whois_info show_help show_command_help
    set_mode kick_user ban_user unban_user
    channel_mute_user channel_unmute_user transfer_ownership
    knock_channel
  )a

  @notify_actions ~w(
    open_notify_list notify_add notify_remove notify_edit notify_list_display
  )a

  @ignore_actions ~w(ignore_list ignore_add ignore_remove)a

  @perform_actions ~w(
    open_perform_dialog perform_list_display perform_add perform_remove
    perform_move perform_clear
  )a

  @alias_actions ~w(
    open_alias_dialog alias_added alias_removed alias_list_display
  )a

  @scripting_actions ~w(
    open_custom_menus_dialog open_autorespond_dialog open_timers_dialog
    autorespond_added autorespond_removed autorespond_list_display
    timer_create timer_stop timer_list
  )a

  @autojoin_actions ~w(
    open_autojoin_dialog autojoin_list_display autojoin_add autojoin_remove autojoin_clear
  )a

  @invite_actions ~w(send_invite toggle_auto_join_on_invite)a

  @settings_actions ~w(
    notice_routing_show show_whowas_info
    set_bio view_bio clear_bio
  )a

  @bot_actions ~w(open_bot_dialog open_server_emoji_dialog)a

  @event_actions ~w(open_events_dialog create_event cancel_event)a

  @game_actions ~w(game_lfg)a

  @accessory_actions ~w(open_paint open_ascii_art open_radio open_dos open_reactos open_kolibrios open_riscos open_atarist open_dsl open_pdp11)a

  @server_message_actions ~w(show_motd set_welcome clear_welcome set_user_mode)a

  @spec handle_ui_action(Phoenix.LiveView.Socket.t(), atom(), map()) ::
          Phoenix.LiveView.Socket.t()

  def handle_ui_action(socket, action, payload) when action in @core_actions,
    do: UiActions.Core.handle_ui_action(socket, action, payload)

  def handle_ui_action(socket, action, payload) when action in @notify_actions,
    do: UiActions.Notify.handle_ui_action(socket, action, payload)

  def handle_ui_action(socket, action, payload) when action in @ignore_actions,
    do: UiActions.Ignore.handle_ui_action(socket, action, payload)

  def handle_ui_action(socket, action, payload) when action in @perform_actions,
    do: UiActions.Perform.handle_ui_action(socket, action, payload)

  def handle_ui_action(socket, action, payload) when action in @alias_actions,
    do: UiActions.Aliases.handle_ui_action(socket, action, payload)

  def handle_ui_action(socket, action, payload) when action in @scripting_actions,
    do: UiActions.Scripting.handle_ui_action(socket, action, payload)

  def handle_ui_action(socket, action, payload) when action in @autojoin_actions,
    do: UiActions.Autojoin.handle_ui_action(socket, action, payload)

  def handle_ui_action(socket, action, payload) when action in @invite_actions,
    do: UiActions.Invite.handle_ui_action(socket, action, payload)

  def handle_ui_action(socket, action, payload) when action in @settings_actions,
    do: UiActions.Settings.handle_ui_action(socket, action, payload)

  def handle_ui_action(socket, action, payload) when action in @server_message_actions,
    do: UiActions.ServerMessages.handle_ui_action(socket, action, payload)

  def handle_ui_action(socket, action, payload) when action in @bot_actions,
    do: UiActions.Bots.handle_ui_action(socket, action, payload)

  def handle_ui_action(socket, action, payload) when action in @event_actions,
    do: UiActions.Events.handle_ui_action(socket, action, payload)

  def handle_ui_action(socket, action, payload) when action in @accessory_actions,
    do: UiActions.Accessories.handle_ui_action(socket, action, payload)

  def handle_ui_action(socket, action, payload) when action in @game_actions,
    do: UiActions.Games.handle_ui_action(socket, action, payload)

  # Every action here is routed by an explicit list, so reaching this clause
  # means a handler exists and nothing sends work to it — a command that appears
  # to run and does nothing at all. It says so rather than swallowing it: that
  # silence cost an afternoon once, and would have cost the next one too.
  def handle_ui_action(socket, action, _payload) do
    Logger.warning("No UI action handler is registered for #{inspect(action)}")
    socket
  end
end
