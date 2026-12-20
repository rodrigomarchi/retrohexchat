defmodule RetroHexChatWeb.ChatLive.Components.Composer do
  @moduledoc """
  Stateful island for the chat composer — the bottom input region plus its
  autocomplete dropdown, syntax tooltip and reply bar.

  Owns the full composition state lifted out of the parent `assign_defaults`:
  the input text and modes (`input`, `input_error`, `notice_target`), command
  history (`command_history`, `history_index`, `recent_commands`), reply state
  (`reply_to`), the edit-input mirror
  (`edit_original_input`), and the transient autocomplete/syntax state
  (`autocomplete_*`, `syntax_tooltip`, `command_help_level`). Keystrokes
  (`input_changed`) now re-render only this component instead of the whole
  ChatLive parent — the dominant change-tracking win on the hottest path.

  The form's own DOM events (`input_changed`/`send_input`/`cancel_notice_mode`)
  target this component via `phx-target={@myself}`. The
  `AutocompleteHook` keeps pushing its keyboard-driven events to the parent,
  which forwards them here via `send_update` (the adapter pattern) — so no JS
  changes and every event-name contract is preserved. On send, the component
  resets itself and bubbles a semantic command to the parent
  (`{:composer_dispatch, text, reply_to}` / `{:composer_submit_edit, content}` /
  `:composer_empty_edit`); the parent runs `Parser.parse` + `CommandDispatch`
  and the edit Service calls (privileged work stays on the LiveView).

  `edit_mode_message_id` stays parent-owned (the MessageViewport reads it for the
  `--editing` row class) and arrives here as passthrough context. The composer
  renders from a context-agnostic read-model: `nickname`, `conversation_members`,
  `channels`, `strip_formatting`, `placeholder`, `show_emoji_picker`,
  `pm_typing_from`, and a `capabilities` map (`nick_autocomplete`,
  `channel_autocomplete`, `command_autocomplete`, `formatting_toolbar`, `emoji`,
  `typing_indicator`, `paste`, `voice`) that toggles which features light up. The main chat
  passes a stable `%Session{}` + `show_status_tab` and the composer derives the
  read-model in `update/2` (keeping change tracking keyed on the session struct);
  a host may pass the `capabilities`/`nickname`/… fields directly. Same
  component, two hosts, no fork.
  """
  use RetroHexChatWeb, :live_component

  import RetroHexChatWeb.Components.UI.ChatMessage
  import RetroHexChatWeb.Components.UI.ChatInput
  import RetroHexChatWeb.Components.UI.FormattingToolbar
  import RetroHexChatWeb.Components.UI.Autocomplete
  import RetroHexChatWeb.Components.UI.ReplyBar
  import RetroHexChatWeb.Components.UI.SyntaxTooltip
  import RetroHexChatWeb.Components.UI.HistorySearch
  import RetroHexChatWeb.Components.UI.TypingIndicator
  import RetroHexChatWeb.Components.UI.VisitorSignUpButton
  import RetroHexChatWeb.Components.UI.VoiceRecorder
  import Phoenix.HTML, only: [raw: 1]

  alias RetroHexChat.Chat.Attachments
  alias RetroHexChat.Chat.InputHistory
  alias RetroHexChat.Chat.VoiceMessages
  alias RetroHexChat.Commands.{Autocomplete, CommandSyntax, Registry}
  alias RetroHexChatWeb.Analytics
  alias RetroHexChatWeb.App.ChatHelpers
  alias RetroHexChatWeb.ChatLive.Components.EmojiPickerDialog
  alias RetroHexChatWeb.ChatLive.DirectUpload
  alias RetroHexChatWeb.Components.UI.Format
  alias RetroHexChatWeb.Components.UI.FormattingToolbar
  import RetroHexChatWeb.Components.UI.ToolButton

  alias RetroHexChatWeb.Icons

  use RetroHexChatWeb.ChatLive.Components.DialogIsland, id: "composer"

  # Recordings that may be uploading at once; an announcement past this many is
  # refused, so the announcements a client can make are bounded too.
  @voice_in_flight 3

  # The only names a recording made here can carry (see `voice_recorder.js`).
  @voice_filename ~r/\Avoice-\d{8}-\d{6}\.(weba|ogg|m4a|mp3|wav)\z/

  @default_capabilities %{
    nick_autocomplete: false,
    channel_autocomplete: true,
    command_autocomplete: true,
    formatting_toolbar: true,
    emoji: true,
    typing_indicator: false,
    paste: true,
    voice: false
  }

  @doc """
  Derives the composer capability map from a chat `%Session{}` and the
  status-tab flag, preserving the exact gating the composer used to read inline.
  """
  @spec capabilities_from_session(struct(), boolean()) :: map()
  def capabilities_from_session(session, show_status_tab) do
    %{
      nick_autocomplete: not is_nil(session.active_channel) and not show_status_tab,
      channel_autocomplete: true,
      command_autocomplete: true,
      formatting_toolbar: not show_status_tab,
      emoji: true,
      typing_indicator: not is_nil(session.active_pm),
      paste: true,
      voice: not show_status_tab
    }
  end

  @owned_defaults %{
    input: "",
    input_error: nil,
    notice_target: nil,
    command_history: [],
    history_index: -1,
    recent_commands: [],
    reply_to: nil,
    edit_original_input: nil,
    edit_original_content_format: nil,
    content_format: "irc",
    composer_view: :write,
    autocomplete_visible: false,
    autocomplete_mode: nil,
    autocomplete_command: nil,
    autocomplete_results: [],
    autocomplete_selected: 0,
    syntax_tooltip: nil,
    command_help_level: :beginner,
    voice_recordings: %{}
  }

  @spec mount(Phoenix.LiveView.Socket.t()) :: {:ok, Phoenix.LiveView.Socket.t()}
  def mount(socket) do
    {:ok,
     socket
     |> assign(:id, @id)
     |> assign(@owned_defaults)
     |> allow_upload(:attachments,
       accept: :any,
       auto_upload: true,
       external: &presign_attachment_upload/2,
       max_entries: 5,
       max_file_size: Attachments.max_size_bytes()
     )
     |> allow_upload(:voice,
       accept: :any,
       auto_upload: true,
       external: &presign_voice_upload/2,
       progress: &handle_voice_progress/3,
       max_entries: @voice_in_flight,
       max_file_size: Attachments.max_size_bytes()
     )
     |> assign(
       nickname: "",
       conversation_members: [],
       channels: [],
       strip_formatting: false,
       placeholder: "",
       capabilities: @default_capabilities,
       session: nil,
       show_status_tab: false,
       show_emoji_picker: false,
       pm_typing_from: nil,
       pm_typing_locale: nil,
       own_locale: nil,
       edit_mode_message_id: nil,
       timestamp_format: :hh_mm,
       timezone: "Etc/UTC",
       locked: false
     )}
  end

  # ── Adapter directives (driven by parent `send_update`) ──────────

  @spec update(map(), Phoenix.LiveView.Socket.t()) :: {:ok, Phoenix.LiveView.Socket.t()}
  # The conversation's members come with the requests that read them — a
  # name to complete — rather than as a standing assign: the roster changes
  # with every arrival and leaving, and the composer draws none of it.
  def update(%{autocomplete_query: params} = assigns, socket),
    do: {:ok, socket |> put_members(assigns) |> compute_autocomplete(params)}

  def update(%{autocomplete_navigate: direction}, socket),
    do: {:ok, navigate_autocomplete(socket, direction)}

  def update(%{autocomplete_select_current: true}, socket),
    do: {:ok, select_current_autocomplete(socket)}

  def update(%{autocomplete_select: params}, socket),
    do: {:ok, select_autocomplete(socket, params)}

  def update(%{autocomplete_close: true}, socket),
    do: {:ok, close_autocomplete(socket)}

  def update(%{recent_commands_loaded: commands}, socket),
    do: {:ok, assign(socket, recent_commands: commands)}

  def update(%{history_navigate: direction}, socket),
    do: {:ok, navigate_history(socket, direction)}

  def update(%{syntax_query: %{command: command, args: args}}, socket),
    do: {:ok, query_syntax(socket, command, args)}

  def update(%{syntax_dismiss: true}, socket),
    do: {:ok, assign(socket, syntax_tooltip: nil)}

  def update(%{tab_complete: params} = assigns, socket),
    do: {:ok, socket |> put_members(assigns) |> tab_complete(params)}

  def update(%{set_reply_to: reply_to}, socket),
    do: {:ok, assign(socket, reply_to: reply_to)}

  def update(%{cancel_reply: true}, socket),
    do: {:ok, assign(socket, reply_to: nil)}

  def update(%{start_notice: nick}, socket) do
    {:ok,
     socket
     |> assign(notice_target: nick, input: "", input_error: nil)
     |> push_event("clear_input", %{})}
  end

  def update(%{reset_modes: true}, socket) do
    {:ok, assign(socket, notice_target: nil, input_error: nil)}
  end

  def update(%{cancel_notice: true}, socket) do
    {:ok,
     socket
     |> assign(notice_target: nil, input: "", input_error: nil)
     |> push_event("clear_input", %{})}
  end

  def update(%{reset_input: true}, socket) do
    {:ok,
     socket
     |> assign(input: "", input_error: nil, composer_view: :write)
     |> push_event("clear_input", %{})}
  end

  def update(%{enter_edit: %{content: content, content_format: content_format}}, socket) do
    original_input = socket.assigns.edit_original_input || socket.assigns.input
    original_format = socket.assigns.edit_original_content_format || socket.assigns.content_format

    {:ok,
     socket
     |> cancel_all_attachment_uploads()
     |> assign(
       edit_original_input: original_input,
       edit_original_content_format: original_format,
       input: content,
       content_format: FormattingToolbar.content_format(content_format),
       composer_view: :write
     )}
  end

  def update(%{enter_edit: content}, socket) do
    update(%{enter_edit: %{content: content, content_format: "irc"}}, socket)
  end

  def update(%{exit_edit: :restore}, socket) do
    original = socket.assigns.edit_original_input || ""
    original_format = socket.assigns.edit_original_content_format || socket.assigns.content_format

    {:ok,
     socket
     |> assign(
       edit_original_input: nil,
       edit_original_content_format: nil,
       input: original,
       content_format: original_format,
       composer_view: :write
     )
     |> push_event("set_input", %{value: original})}
  end

  def update(%{exit_edit: :clear}, socket) do
    original_format = socket.assigns.edit_original_content_format || socket.assigns.content_format

    {:ok,
     socket
     |> assign(
       edit_original_input: nil,
       edit_original_content_format: nil,
       input: "",
       content_format: original_format,
       composer_view: :write
     )
     |> push_event("set_input", %{value: ""})}
  end

  # Passthrough context. Two host shapes converge on the same `capabilities`
  # read-model: the main chat passes a stable `%Session{}` + `show_status_tab`
  # (a struct reference that only changes when the session does, keeping the
  # composer's change tracking tight on the hot path) and the composer derives
  # the flags here; the P2P lobby passes `capabilities`/`nickname`/… directly.
  def update(%{session: _} = assigns, socket) do
    {:ok, socket |> assign(assigns) |> derive_from_session()}
  end

  def update(assigns, socket), do: {:ok, assign(socket, assigns)}

  defp put_members(socket, %{conversation_members: members}),
    do: assign(socket, conversation_members: members)

  defp put_members(socket, _assigns), do: socket

  defp derive_from_session(socket) do
    session = socket.assigns.session
    show_status_tab = socket.assigns.show_status_tab

    placeholder =
      ChatHelpers.input_placeholder(%{session: session, show_status_tab: show_status_tab})

    socket
    |> push_placeholder_change(placeholder)
    |> maybe_seed_input_history(session.input_history)
    |> assign(
      nickname: session.nickname,
      channels: session.channels,
      strip_formatting: session.strip_formatting,
      capabilities: capabilities_from_session(session, show_status_tab),
      placeholder: placeholder
    )
  end

  # LiveView does not patch a focused field the way it patches the rest of the
  # page, so a placeholder that changes while somebody is typing (/join
  # switching the conversation) is pushed to the field's hook as well. The
  # rendered value stays the authority: the hook reads it back from the
  # composer's wrapper on every patch.
  defp push_placeholder_change(socket, placeholder) do
    if Map.get(socket.assigns, :placeholder) == placeholder do
      socket
    else
      push_event(socket, "composer_placeholder", %{placeholder: placeholder})
    end
  end

  # ── Form events (phx-target={@myself}) ───────────────────────────

  @spec handle_event(String.t(), map(), Phoenix.LiveView.Socket.t()) ::
          {:noreply, Phoenix.LiveView.Socket.t()}
  def handle_event("input_changed", %{"input" => input}, socket) do
    {:noreply, assign(socket, input: input, input_error: nil)}
  end

  def handle_event("input_changed", _params, socket) do
    {:noreply, assign(socket, input_error: nil)}
  end

  def handle_event("set_content_format", %{"format" => format}, socket) do
    {:noreply,
     assign(socket,
       content_format: FormattingToolbar.content_format(format),
       composer_view: :write
     )}
  end

  def handle_event("set_composer_view", %{"view" => view}, socket) do
    {:noreply, assign(socket, composer_view: normalize_composer_view(view))}
  end

  def handle_event("cancel_notice_mode", _params, socket) do
    send(self(), {:composer_notice_active, false})

    {:noreply,
     socket
     |> assign(notice_target: nil, input: "", input_error: nil)
     |> push_event("clear_input", %{})}
  end

  def handle_event("cancel_attachment_upload", %{"ref" => ref}, socket) do
    {:noreply, cancel_upload(socket, :attachments, ref)}
  end

  def handle_event("cancel_voice_upload", %{"ref" => ref}, socket) do
    recordings =
      case Enum.find(socket.assigns.uploads.voice.entries, &(&1.ref == ref)) do
        nil -> socket.assigns.voice_recordings
        entry -> Map.delete(socket.assigns.voice_recordings, entry.client_name)
      end

    {:noreply,
     socket
     |> cancel_upload(:voice, ref)
     |> assign(voice_recordings: recordings)}
  end

  # The browser is where a take fails, but every word the composer says is
  # written here, so the recorder only names what went wrong.
  def handle_event("voice_error", params, socket) do
    {:noreply, assign(socket, input_error: voice_error_message(params["reason"]))}
  end

  # A recording announces itself just before its upload starts, because the
  # reservation is the only moment the length can be written beside the file.
  # It is also the moment Send was pressed, so the conversation on screen then
  # is the one the recording goes to, wherever the reader is when it lands.
  def handle_event("voice_recorded", params, socket) do
    {:noreply, announce_recording(socket, params)}
  end

  def handle_event("send_input", %{"input" => ""} = params, socket) do
    content_format = submitted_content_format(socket, params)

    if attachment_selected?(socket) and is_nil(socket.assigns.edit_mode_message_id) do
      {:noreply, dispatch_and_reset(socket, "", content_format)}
    else
      {:noreply, handle_empty_submit(socket)}
    end
  end

  def handle_event("send_input", %{"input" => input} = params, socket) do
    content_format = submitted_content_format(socket, params)

    if socket.assigns.edit_mode_message_id do
      send(self(), {:composer_submit_edit, input, content_format})
      {:noreply, socket}
    else
      {:noreply, socket |> track_input(input) |> dispatch_and_reset(input, content_format)}
    end
  end

  # A command is named without its arguments: `/ns identify` carries a password.
  defp track_input(socket, "/" <> command) do
    Analytics.track(socket, "command_use", %{command: command |> String.split() |> List.first()})
  end

  defp track_input(socket, _input) do
    %{active_channel: channel, active_pm: peer} = socket.assigns.session

    Analytics.track(socket, "message_send", %{channel: channel, private: is_binary(peer)})
  end

  @spec render(map()) :: Phoenix.LiveView.Rendered.t()
  def render(assigns) do
    ~H"""
    <div id={"#{@id}-region"} class="contents">
      <.autocomplete
        visible={@autocomplete_visible}
        items={@autocomplete_results}
        selected_index={@autocomplete_selected}
        mode={@autocomplete_mode || :command}
        command={@autocomplete_command}
        on_select="autocomplete_select"
      />
      <.syntax_tooltip tooltip={@syntax_tooltip} detail_level={@command_help_level} />

      <%!-- `locked` is a visitor's composer: drawn exactly as everybody's, but
            `inert` — no focus, no typing, none of its own events — under a bar
            that says why and offers the way in, asking the parent to open the
            sign-in window. The bar covers the composer, so the chat keeps its
            height and nothing moves. --%>
      <div class={["chat-composer shrink-0", @locked && "relative"]}>
        <div inert={@locked} class="contents">
          <.live_component
            :if={@capabilities.emoji}
            module={EmojiPickerDialog}
            id={EmojiPickerDialog.id()}
            visible={@show_emoji_picker}
          />

          <.reply_bar
            :if={@reply_to}
            author={@reply_to.author}
            locale={Map.get(@reply_to, :locale)}
            message={@reply_to.preview}
            on_dismiss="cancel_reply"
          />

          <.typing_indicator
            :if={@capabilities.typing_indicator}
            nick={@pm_typing_from}
            locale={@pm_typing_locale}
          />

          <div class="relative">
            <div
              :if={show_markdown_preview?(@content_format, @composer_view, @input)}
              class="composer-markdown-preview"
              data-testid="composer-markdown-preview"
            >
              <.chat_message
                timestamp={preview_timestamp(@timestamp_format, @timezone)}
                meta_title={preview_datetime(@timezone)}
                nick={preview_nick(@nickname)}
                locale={@own_locale}
                nick_color="text-text"
                class="composer-markdown-preview__message"
              >
                {raw(markdown_preview_html(@input, @strip_formatting))}
              </.chat_message>
            </div>

            <.chat_input
              id="chat-input-area"
              input_id="chat-input"
              value={@input}
              name="input"
              content_format={@content_format}
              placeholder={@placeholder}
              notice_target={@notice_target}
              input_error={@input_error}
              on_submit="send_input"
              on_change="input_changed"
              on_notice_cancel="cancel_notice_mode"
              target={@myself}
              hook="AutocompleteHook"
              wrapper_hook="CharCounterHook"
              input_history={@command_history}
              recent_commands={@recent_commands}
              can_send_empty={attachment_selected?(@uploads.attachments)}
              autofocus
            >
              <:toolbar_buttons :if={is_nil(@edit_mode_message_id)}>
                <label
                  for={@uploads.attachments.ref}
                  class={tool_button_class(variant: "flat", size: "sm")}
                  title={dgettext("chat", "Attach file")}
                  aria-label={dgettext("chat", "Attach file")}
                  data-testid="chat-attachment-button"
                >
                  <Icons.icon_choose_file class="w-4 h-4" />
                </label>
                <.live_file_input upload={@uploads.attachments} class="sr-only" />
              </:toolbar_buttons>
              <:toolbar_buttons :if={@capabilities.formatting_toolbar}>
                <.formatting_toolbar
                  content_format={@content_format}
                  composer_view={@composer_view}
                  strip_active={@strip_formatting}
                  show_emoji={@capabilities.emoji}
                  on_format="toggle_strip_formatting"
                  on_content_format="set_content_format"
                  on_composer_view="set_composer_view"
                  on_toggle_emoji="toggle_emoji_picker"
                  target={@myself}
                />
              </:toolbar_buttons>
              <%!-- The upload's input outlives the microphone: a recording still
                  uploading when the Status tab opens has to report its progress
                  through an input that is still there. --%>
              <:toolbar_buttons>
                <.voice_recorder :if={@capabilities.voice} target={@myself} />
                <.live_file_input upload={@uploads.voice} class="sr-only" />
              </:toolbar_buttons>
            </.chat_input>

            <div
              :if={@uploads.voice.entries != [] or upload_errors(@uploads.voice) != []}
              class="border-x border-b border-border bg-surface px-1 py-1 text-xs"
              data-testid="chat-voice-pending"
            >
              <div
                :for={entry <- @uploads.voice.entries}
                class="flex min-h-7 items-center gap-1"
                data-testid="chat-voice-entry"
              >
                <Icons.icon_microphone class="h-4 w-4 shrink-0" />
                <span class="min-w-0 flex-1 truncate">
                  {dgettext("chat", "Voice message")}
                </span>
                <span class="w-10 shrink-0 text-right text-muted-foreground">
                  {entry.progress}%
                </span>
                <.tool_button
                  label={dgettext("chat", "Cancel")}
                  size="sm"
                  tone="danger-on-hover"
                  phx-click="cancel_voice_upload"
                  phx-value-ref={entry.ref}
                  phx-target={@myself}
                >
                  <Icons.icon_close class="h-4 w-4" />
                </.tool_button>
              </div>
              <p
                :for={err <- upload_errors(@uploads.voice)}
                class="px-1 text-destructive"
                data-testid="chat-voice-error"
              >
                {upload_error_to_string(err)}
              </p>
              <p
                :for={entry <- @uploads.voice.entries}
                :if={upload_errors(@uploads.voice, entry) != []}
                class="px-1 text-destructive"
                data-testid="chat-voice-error"
              >
                {@uploads.voice
                |> upload_errors(entry)
                |> Enum.map_join(", ", &upload_error_to_string/1)}
              </p>
            </div>

            <div
              :if={attachment_selected?(@uploads.attachments)}
              class="border-x border-b border-border bg-surface px-1 py-1 text-xs"
              data-testid="chat-attachment-pending"
            >
              <div
                :for={entry <- @uploads.attachments.entries}
                class="flex min-h-7 items-center gap-1"
                data-testid="chat-attachment-entry"
              >
                <Icons.icon_file_send class="h-4 w-4 shrink-0" />
                <span class="min-w-0 flex-1 truncate font-mono" title={entry.client_name}>
                  {entry.client_name}
                </span>
                <span class="shrink-0 text-muted-foreground">
                  {Format.bytes(entry.client_size)}
                </span>
                <span class="w-10 shrink-0 text-right text-muted-foreground">
                  {entry.progress}%
                </span>
                <.tool_button
                  label={dgettext("chat", "Remove attachment")}
                  size="sm"
                  tone="danger-on-hover"
                  phx-click="cancel_attachment_upload"
                  phx-value-ref={entry.ref}
                  phx-target={@myself}
                >
                  <Icons.icon_close class="h-4 w-4" />
                </.tool_button>
              </div>
              <p
                :for={err <- upload_errors(@uploads.attachments)}
                class="px-1 text-destructive"
                data-testid="chat-attachment-error"
              >
                {upload_error_to_string(err)}
              </p>
              <p
                :for={entry <- @uploads.attachments.entries}
                :if={upload_errors(@uploads.attachments, entry) != []}
                class="px-1 text-destructive"
                data-testid="chat-attachment-entry-error"
              >
                {entry.client_name}: {entry
                |> then(&upload_errors(@uploads.attachments, &1))
                |> Enum.map_join(", ", &upload_error_to_string/1)}
              </p>
            </div>
          </div>
          <%!-- Composer-owned hook: intercepts multi-line paste on #chat-input and
              pushes `paste_lines` to the root LiveView (handled by core_events,
              which forwards to the PasteConfirmDialog island). --%>
          <div :if={@capabilities.paste} id="paste-hook" phx-hook="PasteHook" class="u-hidden"></div>
          <.history_search visible={true} class="u-hidden" />
        </div>
        <div :if={@locked} class="visitor-composer" data-testid="visitor-composer-bar">
          <span class="visitor-composer__text">
            {dgettext("chat", "You are watching as a visitor.")}
          </span>
          <.visitor_sign_up_button class="shrink-0" data-testid="visitor-composer" />
        </div>
      </div>
    </div>
    """
  end

  # ── Send / submit ────────────────────────────────────────────────

  defp dispatch_and_reset(socket, input, content_format) do
    submitted = input_for_mode(socket, input)
    reply_to = socket.assigns.reply_to

    with {:ok, attachment_ids} <- consume_attachment_ids(socket) do
      current_history =
        InputHistory.from_lists(socket.assigns.command_history, socket.assigns.recent_commands)

      input_history = InputHistory.record_submission(current_history, submitted)
      history = InputHistory.entries(input_history)
      recent_commands = InputHistory.recent_commands(input_history)

      if socket.assigns.notice_target, do: send(self(), {:composer_notice_active, false})

      if input_history != current_history,
        do: send(self(), {:composer_input_history, input_history})

      send(self(), {:composer_dispatch, submitted, reply_to, content_format, attachment_ids})

      socket
      |> assign(
        input: "",
        notice_target: nil,
        input_error: nil,
        reply_to: nil,
        command_history: history,
        recent_commands: recent_commands,
        history_index: -1,
        autocomplete_visible: false,
        autocomplete_results: [],
        autocomplete_selected: 0,
        syntax_tooltip: nil,
        composer_view: :write
      )
      |> push_event("clear_input", %{})
    else
      {:error, reason} -> assign(socket, input_error: reason)
    end
  end

  defp consume_attachment_ids(socket) do
    attachment_ids =
      consume_uploaded_entries(socket, :attachments, fn meta, _entry ->
        {:ok, Map.get(meta, :file_id)}
      end)

    case Attachments.confirm_uploaded_files(attachment_ids, socket.assigns.nickname) do
      {:ok, _uploaded_files} -> {:ok, attachment_ids}
      {:error, _reason} -> {:error, dgettext("chat", "Attachment upload could not be confirmed")}
    end
  end

  defp maybe_seed_input_history(socket, input_history) do
    if socket.assigns.command_history == [] and socket.assigns.recent_commands == [] do
      assign(socket,
        command_history: InputHistory.entries(input_history),
        recent_commands: InputHistory.recent_commands(input_history)
      )
    else
      socket
    end
  end

  defp handle_empty_submit(socket) do
    cond do
      socket.assigns.edit_mode_message_id ->
        send(self(), :composer_empty_edit)
        socket

      notice_mode?(socket) ->
        assign(socket, input_error: dgettext("chat", "Notice message cannot be empty"))

      true ->
        socket
    end
  end

  defp cancel_all_attachment_uploads(socket) do
    Enum.reduce(socket.assigns.uploads.attachments.entries, socket, fn entry, acc ->
      cancel_upload(acc, :attachments, entry.ref)
    end)
  end

  defp attachment_selected?(socket) when is_map(socket) and is_map_key(socket, :assigns) do
    attachment_selected?(socket.assigns.uploads.attachments)
  end

  defp attachment_selected?(upload) do
    upload.entries != []
  end

  defp upload_directory_path(socket) do
    owner = socket.assigns.nickname

    case socket.assigns.session do
      %{active_channel: channel} when is_binary(channel) and channel != "" ->
        Attachments.directory_path_for(:channel, channel, owner)

      %{active_pm: peer} when is_binary(peer) and peer != "" ->
        Attachments.directory_path_for(:private, peer, owner)

      _ ->
        Attachments.directory_path_for(:uploads, "composer", owner)
    end
  end

  defp upload_error_to_string(:too_large) do
    dgettext("chat", "Attachment exceeds the %{mb} MB limit",
      mb: Integer.to_string(div(Attachments.max_size_bytes(), 1_024 * 1_024))
    )
  end

  defp upload_error_to_string(:too_many_files), do: dgettext("chat", "Too many attachments")
  defp upload_error_to_string(:not_accepted), do: dgettext("chat", "Attachment type not accepted")
  defp upload_error_to_string(_error), do: dgettext("chat", "Attachment upload failed")

  defp presign_attachment_upload(entry, socket) do
    prepare_direct_upload(entry, socket, %{})
  end

  # A recording is announced before its upload starts, so anything arriving on
  # this upload without that announcement was not recorded here. A file that
  # arrives as something other than audio is refused by `Attachments`, which
  # will not store voice metadata beside it.
  defp presign_voice_upload(entry, socket) do
    case Map.fetch(socket.assigns.voice_recordings, entry.client_name) do
      {:ok, %{metadata: metadata}} -> prepare_direct_upload(entry, socket, metadata)
      :error -> {:error, %{reason: dgettext("chat", "Attachment upload failed")}, socket}
    end
  end

  defp prepare_direct_upload(entry, socket, preview_metadata) do
    DirectUpload.presign(
      entry,
      socket,
      socket.assigns.nickname,
      upload_directory_path(socket),
      preview_metadata
    )
  end

  # A recording is a message of its own: the moment its upload lands it is sent,
  # alone, whatever is typed in the input, and whatever files wait beside it —
  # to the conversation it was recorded in.
  defp handle_voice_progress(:voice, %{done?: false}, socket), do: {:noreply, socket}

  defp handle_voice_progress(:voice, entry, socket) do
    {recording, recordings} = Map.pop(socket.assigns.voice_recordings, entry.client_name)

    file_id =
      consume_uploaded_entry(socket, entry, fn meta -> {:ok, Map.get(meta, :file_id)} end)

    socket = assign(socket, voice_recordings: recordings)

    case Attachments.confirm_uploaded_files([file_id], socket.assigns.nickname) do
      {:ok, _uploaded_files} ->
        send_recording(recording, file_id)
        {:noreply, socket}

      {:error, _reason} ->
        {:noreply,
         assign(socket, input_error: dgettext("chat", "Attachment upload could not be confirmed"))}
    end
  end

  defp send_recording(%{target: target}, file_id) when not is_nil(target),
    do: send(self(), {:composer_voice, target, file_id})

  defp send_recording(_recording, file_id),
    do: send(self(), {:composer_dispatch, "", nil, "irc", [file_id]})

  defp announce_recording(socket, params) do
    target = voice_target(socket.assigns.session)

    case put_voice_recording(socket.assigns.voice_recordings, params, target) do
      {:ok, recordings} -> assign(socket, voice_recordings: recordings, input_error: nil)
      {:error, message} -> assign(socket, input_error: message)
    end
  end

  @doc """
  Adds the recording a `voice_recorded` event announces to `recordings`, keyed
  by its file name and bound for `target`, or says in the composer's words why
  it is refused: a name the recorder here never produces, more recordings than
  may upload at once, or a format this chat cannot send. A length past the
  ceiling is cut down to it.
  """
  @spec put_voice_recording(map(), map(), {:pm | :channel, String.t()} | nil) ::
          {:ok, map()} | {:error, String.t()}
  def put_voice_recording(
        recordings,
        %{"filename" => filename, "content_type" => content_type} = params,
        target
      )
      when is_binary(filename) do
    cond do
      not Regex.match?(@voice_filename, filename) ->
        {:error, dgettext("chat", "Attachment upload failed")}

      map_size(recordings) >= @voice_in_flight ->
        {:error, dgettext("chat", "Too many attachments")}

      true ->
        put_recording(recordings, filename, content_type, params["duration_ms"], target)
    end
  end

  def put_voice_recording(_recordings, _params, _target),
    do: {:error, dgettext("chat", "Attachment upload failed")}

  defp put_recording(recordings, filename, content_type, duration_ms, target) do
    case VoiceMessages.metadata(content_type, duration_ms) do
      {:ok, metadata} ->
        {:ok, Map.put(recordings, filename, %{metadata: metadata, target: target})}

      {:error, :unsupported_content_type} ->
        {:error, dgettext("chat", "This browser recorded in a format this chat cannot send")}
    end
  end

  # The same precedence the send path reads: a private conversation in focus
  # wins over the channel behind it.
  defp voice_target(%{active_pm: peer}) when is_binary(peer) and peer != "", do: {:pm, peer}

  defp voice_target(%{active_channel: channel}) when is_binary(channel) and channel != "",
    do: {:channel, channel}

  defp voice_target(_session), do: nil

  @doc """
  The composer's words for a recording the browser could not make, by the
  reason the recorder names.
  """
  @spec voice_error_message(term()) :: String.t()
  def voice_error_message("denied"),
    do: dgettext("chat", "This browser did not give access to the microphone.")

  def voice_error_message("unavailable"),
    do: dgettext("chat", "No microphone is available.")

  def voice_error_message(_reason),
    do: dgettext("chat", "This browser cannot record. Attach an audio file instead.")

  defp input_for_mode(socket, input) do
    if notice_mode?(socket), do: "/notice #{socket.assigns.notice_target} #{input}", else: input
  end

  defp notice_mode?(socket) do
    is_binary(socket.assigns.notice_target) and socket.assigns.notice_target != ""
  end

  defp submitted_content_format(socket, params) do
    params
    |> Map.get("content_format", socket.assigns.content_format)
    |> FormattingToolbar.content_format()
  end

  defp normalize_composer_view("preview"), do: :preview
  defp normalize_composer_view(_view), do: :write

  defp markdown_preview_html(input, strip_formatting) when is_binary(input) do
    ChatHelpers.format_content(input, "markdown", strip_formatting)
  end

  defp markdown_preview_html(_input, _strip_formatting), do: ""

  defp show_markdown_preview?("markdown", :preview, input) when is_binary(input),
    do: String.trim(input) != ""

  defp show_markdown_preview?(_format, _view, _input), do: false

  defp preview_timestamp(format, timezone) do
    ChatHelpers.format_time(DateTime.utc_now(), format, timezone)
  end

  defp preview_datetime(timezone) do
    ChatHelpers.format_datetime(DateTime.utc_now(), timezone)
  end

  defp preview_nick(nick) when is_binary(nick) and nick != "", do: nick
  defp preview_nick(_nick), do: dgettext("chat", "You")

  # ── Autocomplete ─────────────────────────────────────────────────

  defp compute_autocomplete(socket, %{"type" => "command", "partial" => partial}) do
    if socket.assigns.capabilities.command_autocomplete do
      results = Autocomplete.search_commands(partial, socket.assigns.recent_commands)
      open_autocomplete(socket, :command, results)
    else
      socket
    end
  end

  defp compute_autocomplete(socket, %{"type" => "nick", "partial" => partial}) do
    if socket.assigns.capabilities.nick_autocomplete do
      results =
        Autocomplete.search_nicks(
          partial,
          socket.assigns.conversation_members,
          socket.assigns.nickname
        )

      open_autocomplete(socket, :nick, results)
    else
      socket
    end
  end

  defp compute_autocomplete(socket, %{"type" => "channel", "partial" => partial}) do
    if socket.assigns.capabilities.channel_autocomplete do
      results = Autocomplete.search_channels(partial, socket.assigns.channels)
      open_autocomplete(socket, :channel, results)
    else
      socket
    end
  end

  defp compute_autocomplete(socket, %{
         "type" => "arg_nick",
         "partial" => partial,
         "command" => command
       }) do
    case Autocomplete.argument_context(command) do
      {:nick, scope} when scope in [:current_channel, :all_channels] ->
        results =
          Autocomplete.search_nicks(
            partial,
            socket.assigns.conversation_members,
            socket.assigns.nickname
          )

        open_autocomplete(socket, :nick, results)

      _ ->
        socket
    end
  end

  defp compute_autocomplete(socket, %{"type" => "arg_channel", "partial" => partial}) do
    if socket.assigns.capabilities.channel_autocomplete do
      results = Autocomplete.search_channels(partial, socket.assigns.channels)
      open_autocomplete(socket, :channel, results)
    else
      socket
    end
  end

  defp compute_autocomplete(socket, %{
         "type" => "arg_subcommand",
         "partial" => partial,
         "command" => command
       }) do
    results = Autocomplete.search_subcommands(command, partial)

    socket
    |> assign(autocomplete_command: command)
    |> open_autocomplete(:subcommand, results)
  end

  defp compute_autocomplete(socket, _params), do: socket

  defp open_autocomplete(socket, mode, results) do
    assign(socket,
      autocomplete_visible: true,
      autocomplete_mode: mode,
      autocomplete_results: results,
      autocomplete_selected: 0
    )
  end

  defp close_autocomplete(socket) do
    socket
    |> assign(
      autocomplete_visible: false,
      autocomplete_mode: nil,
      autocomplete_command: nil,
      autocomplete_results: [],
      autocomplete_selected: 0
    )
  end

  defp navigate_autocomplete(socket, direction) do
    results = socket.assigns.autocomplete_results
    selectable_count = Enum.count(results, &(not is_binary(&1)))
    current = socket.assigns.autocomplete_selected

    new_selected =
      case direction do
        "up" -> rem(current - 1 + selectable_count, max(selectable_count, 1))
        "down" -> rem(current + 1, max(selectable_count, 1))
        _ -> current
      end

    assign(socket, autocomplete_selected: new_selected)
  end

  defp select_current_autocomplete(socket) do
    results = socket.assigns.autocomplete_results
    selected = socket.assigns.autocomplete_selected
    mode = socket.assigns.autocomplete_mode
    selectable = Enum.reject(results, &is_binary/1)

    case Enum.at(selectable, selected) do
      nil ->
        socket

      item ->
        {type, value} = select_item_params(mode, item)
        params = %{"type" => type, "value" => value}

        params =
          if mode == :subcommand,
            do: Map.put(params, "command", socket.assigns.autocomplete_command),
            else: params

        select_autocomplete(socket, params)
    end
  end

  defp select_autocomplete(socket, %{"type" => "command", "value" => command}) do
    set_input_from_select(socket, "/#{command} ")
  end

  defp select_autocomplete(socket, %{"type" => "nick", "value" => nickname}) do
    socket
    |> assign(
      autocomplete_visible: false,
      autocomplete_mode: nil,
      autocomplete_results: [],
      autocomplete_selected: 0
    )
    |> push_event("set_input", %{value: "@#{nickname} "})
  end

  defp select_autocomplete(socket, %{"type" => "channel", "value" => channel_name}) do
    socket
    |> assign(
      autocomplete_visible: false,
      autocomplete_mode: nil,
      autocomplete_results: [],
      autocomplete_selected: 0
    )
    |> push_event("set_input", %{value: channel_name <> " "})
  end

  defp select_autocomplete(socket, %{
         "type" => "subcommand",
         "value" => subcommand,
         "command" => command
       }) do
    value = "/#{command} #{subcommand} "

    socket
    |> assign(autocomplete_command: nil, input: value)
    |> set_input_from_select(value)
  end

  defp select_autocomplete(socket, _params), do: socket

  defp set_input_from_select(socket, value) do
    socket
    |> assign(
      input: value,
      autocomplete_visible: false,
      autocomplete_mode: nil,
      autocomplete_results: [],
      autocomplete_selected: 0
    )
    |> push_event("set_input", %{value: value})
  end

  defp select_item_params(:command, %{name: name}), do: {"command", name}
  defp select_item_params(:nick, %{nickname: nick}), do: {"nick", nick}
  defp select_item_params(:channel, %{name: name}), do: {"channel", name}
  defp select_item_params(:subcommand, %{name: name}), do: {"subcommand", name}
  defp select_item_params(_mode, %{name: name}), do: {"command", name}

  # ── History ──────────────────────────────────────────────────────

  defp navigate_history(socket, direction) do
    history = socket.assigns.command_history
    index = socket.assigns.history_index

    case direction do
      "up" ->
        new_index = min(index + 1, length(history) - 1)

        if new_index >= 0 and new_index < length(history) do
          assign(socket, input: Enum.at(history, new_index), history_index: new_index)
        else
          socket
        end

      "down" ->
        new_index = max(index - 1, -1)

        if new_index >= 0 do
          assign(socket, input: Enum.at(history, new_index), history_index: new_index)
        else
          assign(socket, input: "", history_index: -1)
        end

      _ ->
        socket
    end
  end

  # ── Syntax tooltip ───────────────────────────────────────────────

  defp query_syntax(socket, command, args) do
    case Registry.get_syntax(command) do
      nil ->
        assign(socket, syntax_tooltip: nil)

      %CommandSyntax{} = syntax ->
        current_index = CommandSyntax.compute_current_param_index(syntax.parameters, args)
        payload = CommandSyntax.to_client_payload(syntax)

        tooltip_data =
          Map.merge(payload, %{
            current_param_index: current_index,
            context_message: build_context_message(syntax, args, current_index)
          })

        assign(socket, syntax_tooltip: tooltip_data)
    end
  end

  defp build_context_message(%CommandSyntax{} = syntax, args, current_index) do
    trimmed = String.trim(args)

    cond do
      trimmed == "" or current_index == nil ->
        nil

      syntax.sub_options not in [nil, []] ->
        build_sub_option_context(syntax.sub_options, trimmed)

      true ->
        case Enum.at(syntax.parameters, current_index) do
          nil -> nil
          param -> dgettext("chat", "Next: %{parameter}", parameter: param.name)
        end
    end
  end

  defp build_sub_option_context(sub_options, trimmed) do
    first_arg = trimmed |> String.split(~r/\s+/) |> hd()

    case Enum.find(sub_options, &String.starts_with?(first_arg, &1.flag)) do
      nil ->
        nil

      opt ->
        dgettext("chat", "You are setting: %{flag} (%{label})", flag: opt.flag, label: opt.label)
    end
  end

  # ── Tab complete ─────────────────────────────────────────────────

  defp tab_complete(socket, params) do
    partial = params["partial"]
    is_start = Map.get(params, "is_start", true)
    users = socket.assigns.conversation_members
    own_nick = socket.assigns.nickname

    case Autocomplete.tab_complete_matches(partial, users, own_nick) do
      [] -> socket
      matches -> push_event(socket, "tab_matches", %{matches: matches, is_start: is_start})
    end
  end
end
