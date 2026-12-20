defmodule RetroHexChatWeb.ChatLive.Components.MessageRow do
  @moduledoc """
  Pure function component for a single streamed chat message row.

  Renders the row wrapper (the stream `dom_id`, the status/highlight CSS classes,
  and the `data-*` attributes the message-interaction hooks read) plus the body for
  each message type: normal, action, system, service, error, notice, inline-help,
  visitor greeting, p2p-invite, deleted, edited, and failed-retry (with its reply block).

  Deterministic and side-effect free. It takes only the rendering context it needs
  (`nick_color_fn`, `timestamp_format`, `timezone`, `strip_formatting`,
  `edit_mode_message_id`) — never the full `Session` — so `MessageViewport` can
  render thousands of rows from its stream cheaply, without a LiveComponent per row.
  """
  use RetroHexChatWeb, :html

  import RetroHexChatWeb.Components.UI.DayBreak
  import RetroHexChatWeb.Components.UI.MessageRow
  import RetroHexChatWeb.Components.UI.UnreadDivider

  alias RetroHexChat.Chat.Content
  alias RetroHexChat.Nickname
  alias RetroHexChatWeb.App.ChatHelpers
  alias RetroHexChatWeb.RenderedContent

  attr :dom_id, :string, required: true
  attr :msg, :map, required: true
  attr :nick_color_fn, :any, required: true
  attr :timestamp_format, :atom, required: true
  attr :timezone, :string, required: true
  attr :strip_formatting, :boolean, required: true
  attr :edit_mode_message_id, :any, required: true
  attr :viewer, :string, default: nil, doc: "Viewing user's nickname (legacy P2P rows)"
  attr :show_avatars, :boolean, default: true, doc: "Whether character portraits are drawn"

  attr :unread_boundary_id, :any,
    default: nil,
    doc: "The first message the reader had not seen; this row draws the rule above itself"

  @doc "Renders one chat message row (wrapper + type-specific body) for the viewport stream."
  @spec message_row(map()) :: Phoenix.LiveView.Rendered.t()
  def message_row(assigns) do
    ~H"""
    <%!-- An article, because the keyboard moves through the conversation one
          row at a time (lib/chat/message_keyboard.js) and a focused row has to
          say what it is. --%>
    <div
      id={@dom_id}
      role="article"
      class={message_classes(@msg, @edit_mode_message_id)}
      data-testid={if(Map.get(@msg, :highlighted), do: "highlighted-message", else: nil)}
      data-author={Map.get(@msg, :author)}
      data-message-id={@dom_id}
      data-temp-id={if(Map.get(@msg, :status) in [:pending, :failed], do: @msg.id, else: nil)}
      data-msg-status={if(Map.get(@msg, :status), do: Atom.to_string(@msg.status), else: nil)}
      data-message-format={message_format(@msg)}
      data-message-text={message_text(@msg)}
      data-message-source-b64={message_source_b64(@msg)}
      data-system-message={
        if(
          Map.get(@msg, :type, :normal) in [:system, :service, :inline_help, :visitor_greeting],
          do: "true",
          else: nil
        )
      }
      data-real-id={Map.get(@msg, :id)}
      data-own={if(own?(@msg, @viewer), do: "true")}
    >
      <%!-- Inside the row rather than beside it. A stream container requires an
            id on every child, and a synthetic sibling would also reorder with
            its neighbours and be pruned by the negative `limit:` — which is
            what removes the rows a prepend has just added. --%>
      <.day_break :if={Map.get(@msg, :day_break)} date={@msg.day_break} />
      <.unread_divider :if={boundary?(@msg, @unread_boundary_id)} />
      <.message_row_body
        msg={@msg}
        nick_color_fn={@nick_color_fn}
        timestamp_format={@timestamp_format}
        timezone={@timezone}
        strip_formatting={@strip_formatting}
        viewer={@viewer}
        show_avatars={@show_avatars}
      />
    </div>
    """
  end

  # The reader's own speech, so its run is printed on a band of its own colour.
  @spec own?(map(), String.t() | nil) :: boolean()
  defp own?(_msg, nil), do: false

  defp own?(msg, viewer) do
    Map.get(msg, :type, :normal) in [:normal, :message, :arcade_link] and
      is_nil(Map.get(msg, :deleted_at)) and Nickname.equal?(Map.get(msg, :author), viewer)
  end

  @spec boundary?(map(), term()) :: boolean()
  defp boundary?(_msg, nil), do: false
  defp boundary?(msg, boundary_id), do: Map.get(msg, :id) == boundary_id

  @spec message_classes(map(), term()) :: String.t()
  defp message_classes(msg, edit_mode_message_id) do
    base = "chat-message chat-message--#{Map.get(msg, :type, :normal)}"

    highlighted = if Map.get(msg, :highlighted), do: " chat-message--highlighted", else: ""
    highlight_bg = ChatHelpers.highlight_bg_class(msg)
    pending = if Map.get(msg, :status) == :pending, do: " chat-message--pending", else: ""
    failed = if Map.get(msg, :status) == :failed, do: " chat-message--failed", else: ""
    deleted = if Map.get(msg, :deleted_at), do: " chat-message--deleted", else: ""

    editing =
      if Map.get(msg, :id) == edit_mode_message_id, do: " chat-message--editing", else: ""

    base <> highlighted <> highlight_bg <> pending <> failed <> deleted <> editing
  end

  defp message_format(msg), do: Map.get(msg, :content_format) || "irc"

  defp message_text(msg) do
    if copy_metadata_enabled?(msg) do
      message_copy_text(msg)
    end
  end

  defp message_source_b64(msg) do
    if copy_metadata_enabled?(msg) do
      msg
      |> message_source()
      |> encode_source()
    end
  end

  defp copy_metadata_enabled?(%{deleted_at: deleted_at}) when not is_nil(deleted_at), do: false

  defp copy_metadata_enabled?(%{type: type})
       when type in [:inline_help, :p2p_invite, :visitor_greeting],
       do: false

  defp copy_metadata_enabled?(_msg), do: true

  defp message_copy_text(msg) do
    case Map.get(msg, :plain_content) do
      text when is_binary(text) ->
        text

      _ ->
        msg
        |> message_source()
        |> source_to_text(message_format(msg))
    end
  end

  defp message_source(%{deleted_at: deleted_at}) when not is_nil(deleted_at), do: nil

  defp message_source(msg) do
    case Map.get(msg, :content) do
      content when is_binary(content) -> content
      _ -> nil
    end
  end

  defp encode_source(nil), do: nil
  defp encode_source(content), do: Base.encode64(content)

  defp source_to_text(nil, _content_format), do: nil

  # The same for every screen the line reaches, so read once for the node.
  defp source_to_text(content, content_format) do
    format =
      case Content.normalize_format(content_format) do
        {:ok, normalized_format} -> normalized_format
        :error -> :irc
      end

    RenderedContent.fetch({:plain, content, format}, fn -> Content.plain_text(content, format) end)
  end
end
