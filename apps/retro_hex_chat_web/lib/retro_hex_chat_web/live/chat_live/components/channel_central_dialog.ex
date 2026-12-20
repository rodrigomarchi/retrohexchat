defmodule RetroHexChatWeb.ChatLive.Components.ChannelCentralDialog do
  @moduledoc """
  Stateful island for Channel Central — the per-channel admin mini-app
  (general/modes/access-lists/registration-access tabs + 2 sub-form modals).

  Owns the ENTIRE dialog: every `channel_central_*` and `show_cc_*` assign that
  used to live in the parent `assign_defaults`, plus all of the event handling
  and the privileged `Server`/`ChanServ` calls. Nothing about this dialog lives
  in `ChatLive` anymore — the parent only routes the open trigger here via
  `send_update` and forwards live channel updates from PubSub.

  Every UI event targets this component (`phx-target={@myself}` threaded through
  the design-system `channel_central_panel/1`), so the add/transfer sub-forms
  (`fixed inset-0` overlays) submit to the component that owns their DOM subtree —
  the component-id matches, so LiveView preserves the typed input across the
  background re-renders that channel PubSub triggers (the modal-in-modal
  anti-pattern, §0a-anti, fixed at the root instead of worked around).

  Effects that belong to the chat surface rather than the dialog (system error
  lines) bubble to the parent via `DialogIsland.bubble/3`; the
  parent runs `error_event`. Inline errors (ChanServ, transfer, welcome notice)
  stay in the dialog's own assigns.
  """
  use RetroHexChatWeb, :live_component

  import RetroHexChatWeb.Components.UI.ChannelCentralDialog

  alias Phoenix.LiveView.JS
  alias RetroHexChat.Channels.Server
  alias RetroHexChat.Services.ChanServ
  alias RetroHexChat.Text
  alias RetroHexChatWeb.App.ChatHelpers
  alias RetroHexChatWeb.ChatLive.Components.DialogIsland
  alias RetroHexChatWeb.ChatLive.Helpers.NickFlags

  use RetroHexChatWeb.ChatLive.Components.DialogIsland, id: "channel-central-dialog"

  # How many ban/exception rows the window will draw.
  #
  # These lists cannot be paginated by cursor: they are the channel process's own
  # `MapSet`s of masks, not database rows — bans are only persisted for
  # *registered* channels, so the database is a partial record and the process
  # state is the authority. A ceiling on the render is therefore the honest
  # answer, and it is disclosed rather than applied in silence.
  #
  # Set far above any real moderation list; it exists so a pathological channel
  # cannot draw tens of thousands of rows into the DOM.
  @max_listed_entries 200

  @closed %{
    show_channel_central: false,
    channel_central_tab: "general",
    channel_central_channel: nil,
    channel_central_state: nil,
    channel_central_operator: false,
    channel_central_owner: false,
    channel_central_list_type: "bans",
    channel_central_notice: nil,
    channel_central_transfer_error: nil,
    channel_central_registration: nil,
    channel_central_access_tab: "sop",
    channel_central_access_nick: "",
    channel_central_access_adding: false,
    channel_central_cs_error: nil,
    channel_central_cs_confirm_drop: false,
    show_cc_add_list_entry_dialog: false,
    show_cc_transfer_dialog: false,
    channel_central_locales: %{},
    channel_central_locales_cache: nil
  }

  @spec mount(Phoenix.LiveView.Socket.t()) :: {:ok, Phoenix.LiveView.Socket.t()}
  def mount(socket) do
    {:ok,
     socket
     |> assign(:id, @id)
     |> assign(@closed)
     |> assign(session: nil, timezone: "Etc/UTC")}
  end

  # ── Directives (driven by parent send_update) ────────────────────

  @doc """
  Tells Channel Central that `channel` changed. It draws the change only when
  it is open on that channel; `:members` says only who is in the room changed.
  Nothing is sent to a screen that does not carry the window — a visitor's.
  """
  @spec refresh(Phoenix.LiveView.Socket.t(), String.t(), :all | :members) ::
          Phoenix.LiveView.Socket.t()
  def refresh(socket, channel, scope \\ :all) do
    unless "channel-central" in Map.get(socket.assigns, :hidden_windows, []),
      do: Phoenix.LiveView.send_update(__MODULE__, id: id(), refresh: channel, scope: scope)

    socket
  end

  @spec update(map(), Phoenix.LiveView.Socket.t()) :: {:ok, Phoenix.LiveView.Socket.t()}
  def update(%{open: channel}, socket), do: {:ok, open_channel_central(socket, channel)}

  def update(%{refresh: channel} = directive, socket) do
    if socket.assigns.show_channel_central and socket.assigns.channel_central_channel == channel do
      case Map.get(directive, :scope, :all) do
        :members -> {:ok, refresh_members(socket)}
        :all -> {:ok, refresh_channel_central(socket)}
      end
    else
      {:ok, socket}
    end
  end

  def update(%{close: true}, socket), do: {:ok, close_channel_central(socket)}

  # passthrough context (session/timezone)
  def update(assigns, socket), do: {:ok, assign(socket, assigns)}

  # ── Open / Close / Tab ───────────────────────────────────────────

  @spec handle_event(String.t(), map(), Phoenix.LiveView.Socket.t()) ::
          {:noreply, Phoenix.LiveView.Socket.t()}
  def handle_event("channel_central_tab", %{"tab" => tab}, socket) do
    socket = assign(socket, channel_central_tab: tab)

    if tab == "registration" do
      {:noreply, refresh_channel_central_registration(socket)}
    else
      {:noreply, socket}
    end
  end

  # ── ChanServ Registration / Access ───────────────────────────────

  # The founder naming the language the channel is spoken in. The channel
  # checks again that it is the founder asking.
  def handle_event("cc_cs_language", params, socket) do
    channel = socket.assigns.channel_central_channel
    nickname = socket.assigns.session.nickname

    case Server.set_locale(channel, nickname, Text.blank_to_nil(params["locale"])) do
      :ok ->
        {:noreply,
         socket
         |> assign(
           channel_central_cs_error: nil,
           channel_central_registration: ChanServ.registration_snapshot(channel, nickname)
         )
         |> put_locales()}

      {:error, reason} ->
        {:noreply, chanserv_error(socket, reason)}
    end
  end

  # The founder naming what the channel is about, checked again by the
  # channel as the language is.
  def handle_event("cc_cs_category", params, socket) do
    channel = socket.assigns.channel_central_channel
    nickname = socket.assigns.session.nickname

    case Server.set_category(channel, nickname, Text.blank_to_nil(params["category"])) do
      :ok ->
        {:noreply,
         socket
         |> assign(
           channel_central_cs_error: nil,
           channel_central_registration: ChanServ.registration_snapshot(channel, nickname)
         )
         |> put_locales()}

      {:error, reason} ->
        {:noreply, chanserv_error(socket, reason)}
    end
  end

  def handle_event("cc_cs_register", _params, socket) do
    cond do
      !socket.assigns.session.identified ->
        {:noreply, chanserv_error(socket, identified_required_message())}

      !socket.assigns.channel_central_operator ->
        {:noreply, chanserv_error(socket, operator_required_register_message())}

      true ->
        channel = socket.assigns.channel_central_channel
        nickname = socket.assigns.session.nickname

        case ChanServ.register(channel, nickname) do
          {:ok, _message} ->
            {:noreply, registration_changed(socket)}

          {:error, message} ->
            {:noreply, chanserv_error(socket, message)}
        end
    end
  end

  def handle_event("cc_cs_drop_request", _params, socket) do
    {:noreply,
     assign(socket, channel_central_cs_confirm_drop: true, channel_central_cs_error: nil)}
  end

  def handle_event("cc_cs_drop_cancel", _params, socket) do
    {:noreply, assign(socket, channel_central_cs_confirm_drop: false)}
  end

  def handle_event("cc_cs_drop", _params, socket) do
    cond do
      !socket.assigns.session.identified ->
        {:noreply, chanserv_error(socket, identified_required_message())}

      viewer_role(socket) != "founder" ->
        {:noreply,
         chanserv_error(socket, dgettext("chat", "Only the founder can drop a channel."))}

      true ->
        channel = socket.assigns.channel_central_channel
        nickname = socket.assigns.session.nickname

        case ChanServ.drop(channel, nickname) do
          {:ok, _message} ->
            {:noreply, registration_changed(socket)}

          {:error, message} ->
            {:noreply, chanserv_error(socket, message)}
        end
    end
  end

  def handle_event("cc_cs_access_tab", %{"level" => level}, socket) do
    {:noreply,
     socket
     |> assign(
       channel_central_access_tab: normalize_access_level(level),
       channel_central_access_nick: "",
       channel_central_access_adding: false,
       channel_central_cs_error: nil
     )
     |> refresh_channel_central_registration()}
  end

  def handle_event("cc_cs_access_open", _params, socket) do
    {:noreply,
     assign(socket,
       channel_central_access_adding: true,
       channel_central_access_nick: "",
       channel_central_cs_error: nil
     )}
  end

  def handle_event("cc_cs_access_cancel", _params, socket) do
    {:noreply,
     assign(socket,
       channel_central_access_adding: false,
       channel_central_access_nick: "",
       channel_central_cs_error: nil
     )}
  end

  def handle_event("cc_cs_access_change", params, socket) do
    {:noreply,
     assign(socket,
       channel_central_access_tab:
         normalize_access_level(params["level"] || socket.assigns.channel_central_access_tab),
       channel_central_access_nick: String.trim(to_string(params["nickname"] || "")),
       channel_central_cs_error: nil
     )}
  end

  def handle_event("cc_cs_access_add", params, socket) do
    level = normalize_access_level(params["level"] || socket.assigns.channel_central_access_tab)
    nickname = String.trim(to_string(params["nickname"] || ""))

    cond do
      !socket.assigns.session.identified ->
        {:noreply, chanserv_error(socket, identified_required_message())}

      nickname == "" ->
        {:noreply, chanserv_error(socket, dgettext("chat", "Nickname is required."))}

      !can_manage_access?(socket, level) ->
        {:noreply, chanserv_error(socket, manage_access_denied_message())}

      true ->
        channel = socket.assigns.channel_central_channel
        requester = socket.assigns.session.nickname

        case ChanServ.manage_access(channel, :add, level, nickname, requester) do
          {:ok, _message} ->
            {:noreply,
             socket
             |> assign(
               channel_central_access_tab: level,
               channel_central_access_nick: "",
               channel_central_access_adding: false,
               channel_central_cs_error: nil
             )
             |> refresh_channel_central_registration()}

          {:error, message} ->
            {:noreply, chanserv_error(socket, message)}
        end
    end
  end

  def handle_event("cc_cs_access_remove", params, socket) do
    level = normalize_access_level(params["level"] || socket.assigns.channel_central_access_tab)

    target = String.trim(to_string(params["nickname"] || ""))

    case validate_access_remove(socket, level, target) do
      :ok -> {:noreply, remove_chanserv_access(socket, level, target)}
      {:error, message} -> {:noreply, chanserv_error(socket, message)}
    end
  end

  # ── Access lists (bans / ban exceptions / invite exceptions) ─────

  def handle_event("cc_list_type", %{"list" => list_type}, socket) do
    {:noreply, assign(socket, channel_central_list_type: normalize_list_type(list_type))}
  end

  def handle_event("cc_open_add_list_entry", _params, socket) do
    {:noreply, assign(socket, show_cc_add_list_entry_dialog: true)}
  end

  def handle_event("cc_close_add_list_entry", _params, socket) do
    {:noreply, assign(socket, show_cc_add_list_entry_dialog: false)}
  end

  # ── Topic & Modes ────────────────────────────────────────────────

  def handle_event("cc_set_topic", %{"topic" => topic}, socket) do
    channel = socket.assigns.channel_central_channel
    nickname = socket.assigns.session.nickname

    case Server.set_topic(channel, nickname, topic) do
      :ok ->
        {:noreply, refresh_channel_central(socket)}

      {:error, msg} ->
        {:noreply,
         DialogIsland.bubble_error(
           socket,
           dgettext("chat", "Topic error: %{message}", message: msg)
         )}
    end
  end

  def handle_event("cc_apply_modes", params, socket) do
    channel = socket.assigns.channel_central_channel
    nickname = socket.assigns.session.nickname
    current = socket.assigns.channel_central_state.modes_detail

    socket = apply_mode_changes(socket, channel, nickname, current, params)
    {:noreply, refresh_channel_central(socket)}
  end

  def handle_event("cc_save_welcome", %{"message" => message}, socket) do
    {:noreply, save_welcome(socket, String.trim(message))}
  end

  def handle_event("cc_clear_welcome", _params, socket) do
    if socket.assigns.channel_central_operator do
      {:noreply, clear_welcome(socket)}
    else
      {:noreply, assign(socket, channel_central_notice: operator_required_message())}
    end
  end

  def handle_event("cc_apply_throttle", %{"seconds" => seconds}, socket) do
    if socket.assigns.channel_central_operator do
      case parse_throttle_seconds(seconds) do
        {:ok, 0} ->
          {:noreply,
           apply_throttle(socket, "-j", [], dgettext("chat", "Join throttle disabled."))}

        {:ok, value} ->
          {:noreply,
           apply_throttle(
             socket,
             "+j",
             ["5:#{value}"],
             dgettext("chat", "Join throttle set to %{seconds} seconds.", seconds: value)
           )}

        {:error, message} ->
          {:noreply, assign(socket, channel_central_notice: message)}
      end
    else
      {:noreply, assign(socket, channel_central_notice: operator_required_message())}
    end
  end

  def handle_event("cc_open_transfer", _params, socket) do
    if socket.assigns.channel_central_owner do
      {:noreply,
       assign(socket, show_cc_transfer_dialog: true, channel_central_transfer_error: nil)}
    else
      {:noreply, socket}
    end
  end

  def handle_event("cc_close_transfer", _params, socket) do
    {:noreply,
     assign(socket, show_cc_transfer_dialog: false, channel_central_transfer_error: nil)}
  end

  def handle_event("cc_transfer_ownership", %{"nickname" => nickname}, socket) do
    nickname = String.trim(nickname)

    cond do
      !socket.assigns.channel_central_owner ->
        {:noreply, socket}

      nickname == "" ->
        {:noreply,
         assign(socket, channel_central_transfer_error: dgettext("chat", "Nickname is required."))}

      true ->
        channel = socket.assigns.channel_central_channel
        current_owner = socket.assigns.session.nickname

        case Server.transfer_ownership(channel, current_owner, nickname) do
          :ok ->
            {:noreply,
             socket
             |> assign(
               show_cc_transfer_dialog: false,
               channel_central_transfer_error: nil,
               channel_central_notice:
                 dgettext("chat", "Channel ownership transferred to %{target}.", target: nickname)
             )
             |> refresh_channel_central()}

          {:error, msg} ->
            {:noreply, assign(socket, channel_central_transfer_error: msg)}
        end
    end
  end

  def handle_event("cc_add_list_entry", %{"nickname" => mask} = params, socket) do
    list_type = normalize_list_type(params["list"] || socket.assigns.channel_central_list_type)
    channel = socket.assigns.channel_central_channel
    operator = socket.assigns.session.nickname

    case add_list_entry(list_type, channel, operator, mask) do
      :ok ->
        {:noreply,
         socket
         |> assign(show_cc_add_list_entry_dialog: false)
         |> refresh_channel_central()}

      {:error, msg} ->
        {:noreply, DialogIsland.bubble_error(socket, add_error_message(list_type, msg))}
    end
  end

  def handle_event("cc_remove_list_entry", params, socket) do
    list_type = normalize_list_type(socket.assigns.channel_central_list_type)
    mask = params["nickname"]

    if mask do
      channel = socket.assigns.channel_central_channel
      operator = socket.assigns.session.nickname

      case remove_list_entry(list_type, channel, operator, mask) do
        :ok ->
          {:noreply,
           socket
           |> refresh_channel_central()}

        {:error, msg} ->
          {:noreply, DialogIsland.bubble_error(socket, remove_error_message(list_type, msg))}
      end
    else
      {:noreply, socket}
    end
  end

  # ── Render ───────────────────────────────────────────────────────

  @spec render(map()) :: Phoenix.LiveView.Rendered.t()
  def render(assigns) do
    state = assigns.channel_central_state
    list = channel_central_list_entries(state, assigns.channel_central_list_type)

    assigns =
      assign(assigns,
        cc_list_total: list.total,
        cc_topic: channel_central_topic(state),
        cc_topic_set_by: channel_central_topic_set_by(state),
        cc_topic_set_at: channel_central_topic_set_at(state, assigns.timezone),
        cc_created_at: channel_central_created_at(state, assigns.timezone),
        cc_registered_since:
          channel_central_registered_since(
            assigns.channel_central_registration,
            assigns.timezone
          ),
        cc_member_count: channel_central_member_count(state),
        cc_channel_locale:
          channel_central_badge(assigns.channel_central_registration, state, :locale),
        cc_channel_category:
          channel_central_badge(assigns.channel_central_registration, state, :category),
        cc_welcome_message: channel_central_welcome_message(state),
        cc_throttle_seconds: channel_central_throttle_seconds(state),
        cc_modes: channel_central_modes(state),
        cc_list_entries: list.entries
      )

    ~H"""
    <div id={"#{@id}-mount"} class="contents">
      <.channel_central_panel
        id={@id}
        target={@myself}
        active_tab={@channel_central_tab}
        channel_name={@channel_central_channel}
        channel_locale={@cc_channel_locale}
        channel_category={@cc_channel_category}
        topic={@cc_topic}
        topic_set_by={@cc_topic_set_by}
        topic_set_at={@cc_topic_set_at}
        created_at={@cc_created_at}
        member_count={@cc_member_count}
        operator={@channel_central_operator}
        owner={@channel_central_owner}
        welcome_message={@cc_welcome_message}
        throttle_seconds={@cc_throttle_seconds}
        notice={@channel_central_notice}
        transfer_error={@channel_central_transfer_error}
        registration={@channel_central_registration}
        nick_locales={@channel_central_locales}
        registered_since={@cc_registered_since}
        access_tab={@channel_central_access_tab}
        access_nick={@channel_central_access_nick}
        cs_error={@channel_central_cs_error}
        cs_confirm_drop={@channel_central_cs_confirm_drop}
        identified={@session.identified}
        modes={@cc_modes}
        list_type={@channel_central_list_type}
        list_entries={@cc_list_entries}
        list_total={@cc_list_total}
        show_add_list_entry_dialog={@show_cc_add_list_entry_dialog}
        show_transfer_dialog={@show_cc_transfer_dialog}
        on_tab={JS.push("channel_central_tab", target: @myself)}
        on_topic_save="cc_set_topic"
        on_welcome_save="cc_save_welcome"
        on_welcome_clear="cc_clear_welcome"
        on_throttle_apply="cc_apply_throttle"
        on_transfer_open="cc_open_transfer"
        on_transfer_close="cc_close_transfer"
        on_transfer_submit="cc_transfer_ownership"
        on_mode_apply="cc_apply_modes"
        on_list_type="cc_list_type"
        on_list_add="cc_open_add_list_entry"
        on_list_remove="cc_remove_list_entry"
        on_cs_register="cc_cs_register"
        on_cs_language="cc_cs_language"
        on_cs_category="cc_cs_category"
        on_cs_drop_request="cc_cs_drop_request"
        on_cs_drop="cc_cs_drop"
        on_cs_drop_cancel="cc_cs_drop_cancel"
        on_cs_access_tab="cc_cs_access_tab"
        on_cs_access_change="cc_cs_access_change"
        on_cs_access_add="cc_cs_access_add"
        on_cs_access_open="cc_cs_access_open"
        on_cs_access_cancel="cc_cs_access_cancel"
        access_adding={@channel_central_access_adding}
        on_cs_access_remove="cc_cs_access_remove"
      />
    </div>
    """
  end

  # ── Open / Close / Refresh ───────────────────────────────────────

  defp open_channel_central(socket, channel) do
    nickname = socket.assigns.session.nickname

    case Server.get_state(channel) do
      {:ok, state} ->
        member_nicks = Enum.map(state.members, fn {nick, _role} -> nick end)

        if nickname in member_nicks do
          operator = nickname in state.operators or nickname in Map.get(state, :owners, [])
          owner = nickname in Map.get(state, :owners, [])

          send(self(), {:cc_window_channel, channel})

          socket
          |> assign(@closed)
          |> assign(
            show_channel_central: true,
            channel_central_channel: channel,
            channel_central_state: state,
            channel_central_operator: operator,
            channel_central_owner: owner,
            channel_central_registration: ChanServ.registration_snapshot(channel, nickname)
          )
          |> put_locales()
          |> push_event("window_command", %{action: "open", id: "channel-central"})
        else
          DialogIsland.bubble_error(
            socket,
            dgettext("chat", "You must be a member of %{channel} to open Channel Central",
              channel: channel
            )
          )
        end

      {:error, _} ->
        DialogIsland.bubble_error(
          socket,
          dgettext("chat", "Channel %{channel} not found", channel: channel)
        )
    end
  end

  defp close_channel_central(socket) do
    socket
    |> assign(@closed)
    |> push_event("window_command", %{action: "close", id: "channel-central"})
  end

  # Somebody came or went: who is in the room changed, and nothing of its
  # registration did.
  defp refresh_members(socket) do
    case Server.get_state(socket.assigns.channel_central_channel) do
      {:ok, state} ->
        nickname = socket.assigns.session.nickname

        socket
        |> assign(
          channel_central_state: state,
          channel_central_operator:
            nickname in state.operators or nickname in Map.get(state, :owners, []),
          channel_central_owner: nickname in Map.get(state, :owners, [])
        )
        |> put_locales()

      {:error, _} ->
        close_channel_central(socket)
    end
  end

  defp refresh_channel_central(socket) do
    channel = socket.assigns.channel_central_channel

    if channel do
      case Server.get_state(channel) do
        {:ok, state} ->
          nickname = socket.assigns.session.nickname
          operator = nickname in state.operators or nickname in Map.get(state, :owners, [])
          owner = nickname in Map.get(state, :owners, [])

          socket
          |> assign(
            channel_central_state: state,
            channel_central_operator: operator,
            channel_central_owner: owner,
            channel_central_registration: ChanServ.registration_snapshot(channel, nickname)
          )
          |> put_locales()

        {:error, _} ->
          close_channel_central(socket)
      end
    else
      socket
    end
  end

  defp refresh_channel_central_registration(socket) do
    channel = socket.assigns.channel_central_channel

    if channel do
      socket
      |> assign(
        channel_central_registration:
          ChanServ.registration_snapshot(channel, socket.assigns.session.nickname)
      )
      |> put_locales()
    else
      assign(socket, channel_central_registration: nil)
    end
  end

  # The flag beside every person the window names — who set the topic, the
  # founder, the access lists and who added each entry, who set each ban. Asked
  # for when the channel's state or registration is read, and again only when
  # that names somebody new.
  @spec put_locales(Phoenix.LiveView.Socket.t()) :: Phoenix.LiveView.Socket.t()
  defp put_locales(socket) do
    nicks =
      (state_nicks(socket.assigns.channel_central_state) ++
         registration_nicks(socket.assigns.channel_central_registration))
      |> Enum.filter(&is_binary/1)
      |> Enum.uniq()
      |> Enum.sort()

    NickFlags.assign_locales(
      socket,
      nicks,
      :channel_central_locales,
      :channel_central_locales_cache
    )
  end

  defp state_nicks(nil), do: []

  defp state_nicks(state) do
    setters =
      Enum.flat_map(~w(bans ban_exceptions invite_exceptions), fn list_type ->
        state
        |> channel_central_list_entries(list_type)
        |> Map.fetch!(:entries)
        |> Enum.map(& &1.set_by)
      end)

    [Map.get(state, :topic_set_by) | setters]
  end

  defp registration_nicks(nil), do: []

  defp registration_nicks(registration) do
    access =
      registration
      |> Map.get(:access, %{})
      |> Map.values()
      |> List.flatten()
      |> Enum.flat_map(&[Map.get(&1, :nickname), Map.get(&1, :added_by)])

    [Map.get(registration, :founder) | access]
  end

  # ── Access list helpers ──────────────────────────────────────────

  defp normalize_list_type(list_type)
       when list_type in ~w(bans ban_exceptions invite_exceptions),
       do: list_type

  defp normalize_list_type(_list_type), do: "bans"

  defp list_state_key("bans"), do: :bans
  defp list_state_key("ban_exceptions"), do: :ban_exceptions
  defp list_state_key("invite_exceptions"), do: :invite_exceptions
  defp list_state_key(_list_type), do: :bans

  defp add_list_entry("bans", channel, operator, mask),
    do: Server.ban(channel, operator, mask)

  defp add_list_entry("ban_exceptions", channel, operator, mask),
    do: Server.add_ban_exception(channel, operator, mask)

  defp add_list_entry("invite_exceptions", channel, operator, mask),
    do: Server.add_invite_exception(channel, operator, mask)

  defp remove_list_entry("bans", channel, operator, mask),
    do: Server.unban(channel, operator, mask)

  defp remove_list_entry("ban_exceptions", channel, operator, mask),
    do: Server.remove_ban_exception(channel, operator, mask)

  defp remove_list_entry("invite_exceptions", channel, operator, mask),
    do: Server.remove_invite_exception(channel, operator, mask)

  defp add_error_message("bans", msg),
    do: dgettext("chat", "Ban error: %{message}", message: msg)

  defp add_error_message("ban_exceptions", msg),
    do: dgettext("chat", "Ban exception error: %{message}", message: msg)

  defp add_error_message("invite_exceptions", msg),
    do: dgettext("chat", "Invite exception error: %{message}", message: msg)

  defp remove_error_message("bans", msg),
    do: dgettext("chat", "Unban error: %{message}", message: msg)

  defp remove_error_message("ban_exceptions", msg),
    do: dgettext("chat", "Ban exception error: %{message}", message: msg)

  defp remove_error_message("invite_exceptions", msg),
    do: dgettext("chat", "Invite exception error: %{message}", message: msg)

  # ── ChanServ helpers ─────────────────────────────────────────────

  defp normalize_access_level(level) when level in ~w(sop aop vop), do: level
  defp normalize_access_level(_level), do: "sop"

  defp viewer_role(socket) do
    case socket.assigns.channel_central_registration do
      nil -> nil
      registration -> Map.get(registration, :viewer_role)
    end
  end

  defp can_manage_access?(socket, level) do
    case {socket.assigns.session.identified, viewer_role(socket), level} do
      {true, "founder", _level} -> true
      {true, "sop", level} when level in ~w(aop vop) -> true
      {true, "aop", "vop"} -> true
      _ -> false
    end
  end

  defp access_entry_in_level?(socket, level, nickname) do
    case socket.assigns.channel_central_registration do
      nil ->
        false

      registration ->
        registration
        |> Map.get(:access, %{})
        |> Map.get(level, [])
        |> Enum.any?(&(&1.nickname == nickname))
    end
  end

  defp validate_access_remove(socket, level, target) do
    cond do
      !socket.assigns.session.identified ->
        {:error, identified_required_message()}

      target == "" ->
        {:error, dgettext("chat", "That row carries no nickname to remove.")}

      !can_manage_access?(socket, level) ->
        {:error, manage_access_denied_message()}

      !access_entry_in_level?(socket, level, target) ->
        {:error, dgettext("chat", "%{nickname} is not on this list.", nickname: target)}

      true ->
        :ok
    end
  end

  defp remove_chanserv_access(socket, level, target) do
    channel = socket.assigns.channel_central_channel
    requester = socket.assigns.session.nickname

    case ChanServ.manage_access(channel, :remove, level, target, requester) do
      {:ok, _message} ->
        socket
        |> assign(
          channel_central_access_tab: level,
          channel_central_access_nick: "",
          channel_central_access_adding: false,
          channel_central_cs_error: nil
        )
        |> refresh_channel_central_registration()

      {:error, message} ->
        chanserv_error(socket, message)
    end
  end

  defp chanserv_error(socket, message) do
    assign(socket, channel_central_cs_error: message, channel_central_cs_confirm_drop: false)
  end

  # Registered or dropped: the ChanServ tab starts over on the reloaded channel.
  defp registration_changed(socket) do
    socket
    |> assign(
      channel_central_cs_error: nil,
      channel_central_cs_confirm_drop: false,
      channel_central_access_tab: "sop",
      channel_central_access_nick: "",
      channel_central_access_adding: false
    )
    |> refresh_channel_central()
  end

  # ── Mode ops ─────────────────────────────────────────────────────

  defp apply_mode_changes(socket, channel, nickname, current, params) do
    current
    |> build_mode_ops(params)
    |> Enum.reduce(socket, fn {mode_str, mode_params}, acc ->
      case Server.set_mode(channel, nickname, mode_str, mode_params) do
        :ok ->
          acc

        {:error, msg} ->
          DialogIsland.bubble_error(acc, dgettext("chat", "Mode error: %{message}", message: msg))
      end
    end)
  end

  defp build_mode_ops(current, params) do
    []
    |> toggle_flag_op(current.moderated, params["moderated"] == "true", "m")
    |> toggle_flag_op(current.invite_only, params["invite_only"] == "true", "i")
    |> toggle_flag_op(current.topic_lock, params["topic_lock"] == "true", "t")
    |> build_key_op(current.key, params["has_key"] == "true", params["key_value"])
    |> build_limit_op(current.limit, params["has_limit"] == "true", params["limit_value"])
  end

  defp toggle_flag_op(ops, was_on, is_on, flag) do
    cond do
      !was_on and is_on -> [{"+#{flag}", []} | ops]
      was_on and !is_on -> [{"-#{flag}", []} | ops]
      true -> ops
    end
  end

  defp build_key_op(ops, nil, true, key_value) when is_binary(key_value) and key_value != "",
    do: [{"+k", [key_value]} | ops]

  defp build_key_op(ops, old_key, false, _) when old_key != nil,
    do: [{"-k", []} | ops]

  defp build_key_op(ops, old_key, true, key_value)
       when old_key != nil and is_binary(key_value) and key_value != "" and key_value != old_key,
       do: [{"-k", []}, {"+k", [key_value]} | ops]

  defp build_key_op(ops, _, _, _), do: ops

  defp build_limit_op(ops, nil, true, val) when is_binary(val) and val != "",
    do: [{"+l", [val]} | ops]

  defp build_limit_op(ops, old, false, _) when old != nil,
    do: [{"-l", []} | ops]

  defp build_limit_op(ops, old, true, val) when old != nil and is_binary(val) and val != "" do
    if val != to_string(old), do: [{"-l", []}, {"+l", [val]} | ops], else: ops
  end

  defp build_limit_op(ops, _, _, _), do: ops

  # ── Welcome / Throttle ───────────────────────────────────────────

  defp save_welcome(%{assigns: %{channel_central_operator: false}} = socket, _message) do
    assign(socket, channel_central_notice: operator_required_message())
  end

  defp save_welcome(socket, ""), do: clear_welcome(socket)

  defp save_welcome(socket, message) do
    channel = socket.assigns.channel_central_channel
    nickname = socket.assigns.session.nickname

    case Server.set_welcome(channel, message, nickname) do
      :ok ->
        socket
        |> assign(channel_central_notice: dgettext("chat", "Welcome message saved."))
        |> refresh_channel_central()

      {:error, msg} ->
        socket
        |> assign(
          channel_central_notice: dgettext("chat", "Welcome error: %{message}", message: msg)
        )
        |> DialogIsland.bubble_error(dgettext("chat", "Welcome error: %{message}", message: msg))
    end
  end

  defp clear_welcome(socket) do
    channel = socket.assigns.channel_central_channel
    nickname = socket.assigns.session.nickname

    case Server.clear_welcome(channel, nickname) do
      :ok ->
        socket
        |> assign(channel_central_notice: dgettext("chat", "Welcome message cleared."))
        |> refresh_channel_central()

      {:error, msg} ->
        socket
        |> assign(
          channel_central_notice: dgettext("chat", "Welcome error: %{message}", message: msg)
        )
        |> DialogIsland.bubble_error(dgettext("chat", "Welcome error: %{message}", message: msg))
    end
  end

  defp parse_throttle_seconds(seconds) do
    case Integer.parse(String.trim(to_string(seconds))) do
      {value, ""} when value >= 0 -> {:ok, value}
      _ -> {:error, dgettext("chat", "Join throttle must be a non-negative integer.")}
    end
  end

  defp apply_throttle(socket, mode_string, params, notice) do
    channel = socket.assigns.channel_central_channel
    nickname = socket.assigns.session.nickname

    case Server.set_mode(channel, nickname, mode_string, params) do
      :ok ->
        socket
        |> assign(channel_central_notice: notice)
        |> refresh_channel_central()

      {:error, msg} ->
        socket
        |> assign(
          channel_central_notice: dgettext("chat", "Throttle error: %{message}", message: msg)
        )
        |> DialogIsland.bubble_error(dgettext("chat", "Throttle error: %{message}", message: msg))
    end
  end

  # ── Derived render data (from channel_central_state) ─────────────

  @doc false
  @spec channel_central_list_entries(map() | nil, String.t()) :: %{
          entries: [map()],
          total: non_neg_integer()
        }
  def channel_central_list_entries(nil, _list_type), do: %{entries: [], total: 0}

  def channel_central_list_entries(state, list_type) do
    all = state |> Map.get(list_state_key(list_type), []) |> Enum.to_list()

    %{
      entries: all |> Enum.take(@max_listed_entries) |> Enum.map(&to_list_entry/1),
      total: length(all)
    }
  end

  defp channel_central_modes(nil), do: %{}
  defp channel_central_modes(state), do: Map.get(state, :modes_detail, %{})

  defp channel_central_welcome_message(nil), do: ""

  defp channel_central_welcome_message(state) do
    case Map.get(state, :welcome_message) do
      %{message: message} when is_binary(message) -> message
      _ -> ""
    end
  end

  defp channel_central_throttle_seconds(nil), do: 0

  defp channel_central_throttle_seconds(state) do
    case state |> Map.get(:modes_detail, %{}) |> Map.get(:join_throttle) do
      {_count, seconds} when is_integer(seconds) -> seconds
      _ -> 0
    end
  end

  defp to_list_entry(%{mask: _} = map), do: map
  defp to_list_entry(nick) when is_binary(nick), do: %{mask: nick, set_by: "—", set_at: "—"}

  defp channel_central_topic(nil), do: ""
  defp channel_central_topic(state), do: Map.get(state, :topic, "")

  defp channel_central_topic_set_by(nil), do: nil
  defp channel_central_topic_set_by(state), do: Map.get(state, :topic_set_by)

  defp channel_central_topic_set_at(nil, _tz), do: nil

  defp channel_central_topic_set_at(state, timezone) do
    case Map.get(state, :topic_set_at) do
      nil -> nil
      dt -> ChatHelpers.format_datetime(dt, timezone)
    end
  end

  defp channel_central_created_at(nil, _tz), do: nil

  defp channel_central_created_at(state, timezone) do
    case Map.get(state, :created_at) do
      nil -> nil
      dt -> ChatHelpers.format_datetime(dt, timezone)
    end
  end

  defp channel_central_registered_since(nil, _tz), do: nil

  defp channel_central_registered_since(registration, timezone) do
    ChatHelpers.format_datetime(Map.get(registration, :registered_at), timezone)
  end

  # The registration snapshot is read again whenever the founder changes a
  # badge here, so it is the fresher of the two; the channel's own state
  # answers when there is no snapshot yet.
  defp channel_central_badge(%{} = registration, _state, key), do: Map.get(registration, key)
  defp channel_central_badge(nil, %{} = state, key), do: Map.get(state, key)
  defp channel_central_badge(nil, nil, _key), do: nil

  defp channel_central_member_count(nil), do: 0
  defp channel_central_member_count(state), do: Map.get(state, :member_count, 0)

  # ── Messages ─────────────────────────────────────────────────────

  defp operator_required_message,
    do: dgettext("chat", "You must be a channel operator to change this setting.")

  defp operator_required_register_message,
    do: dgettext("chat", "Only channel operators can register this channel.")

  defp identified_required_message,
    do: dgettext("chat", "You must be identified with NickServ to use ChanServ.")

  defp manage_access_denied_message,
    do: dgettext("chat", "You do not have permission to manage this list.")
end
