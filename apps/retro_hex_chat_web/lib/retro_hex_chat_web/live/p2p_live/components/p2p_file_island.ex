defmodule RetroHexChatWeb.P2PLive.Components.P2PFileIsland do
  @moduledoc """
  File-transfer island — owner of `file_transfer`/`file_transfer_ready` and the
  body of the P2P console's Files section.

  The island is always mounted so its `FileTransferHook` (and the `filetransfer`
  data channel) stays alive for the whole connection — changing console sections
  only hides it, it never tears down an in-flight transfer. There is no PubSub
  here: transfer control rides the data channel. The hook pushes its `ft_*`
  events to the root LiveView, which forwards them verbatim via
  `send_update(__MODULE__, action: {:ft_event, name, params})`; the island owns
  the resulting state and pushes the hook's control events (`ft_config`,
  `ft_accept`/`ft_reject`, `ft_cancel`, `ft_retry`) back out (C3).

  A file's name and size never reach the server: they travel between the two
  browsers on the data channel, and the browser writes them into the card's
  slots (`data-ft-file-name`, `data-ft-file-size`, which the server leaves
  empty and LiveView never patches). The island knows only that a transfer is
  on stage (`active`), who sends it, and how far it has come — and drops a name
  a client sends it anyway.

  It mirrors a summary (status, sender, percent, speed) to the host on
  every change so the taskbar badge and the Stats connection strip can
  read it without owning the transfer (C2), and bubbles the completion notice to
  the host (`{:p2p_feature_notice, :file, text}`) for its chat sink (C1).
  Incoming offers ask the host to select the Files section of the single P2P
  console.
  """
  use RetroHexChatWeb, :live_component

  alias RetroHexChatWeb.ChatLive.Components.DialogIsland

  import RetroHexChatWeb.Components.UI.Lobby.FilePanel

  require Logger

  use RetroHexChatWeb.ChatLive.Components.DialogIsland, id: "lobby-file"

  @default_blocked_extensions ~w(.exe .bat .cmd .com .msi .scr .pif .vbs .vbe .js .jse .wsf .wsh .ps1 .reg)

  @impl true
  @spec mount(Phoenix.LiveView.Socket.t()) :: {:ok, Phoenix.LiveView.Socket.t()}
  def mount(socket) do
    {:ok,
     assign(socket,
       id: @id,
       file_transfer: nil,
       file_transfer_ready: false,
       connected: false,
       nickname: nil,
       peer_nick: nil,
       peer_locale: nil,
       token: nil,
       max_file_size_mb: max_file_size_mb(),
       blocked_file_extensions: blocked_file_extensions()
     )}
  end

  @impl true
  @spec update(map(), Phoenix.LiveView.Socket.t()) :: {:ok, Phoenix.LiveView.Socket.t()}
  def update(%{action: {:ft_event, name, params}} = assigns, socket) do
    {:ok, socket |> assign_context(assigns) |> handle_ft(name, params)}
  end

  def update(assigns, socket), do: {:ok, assign_context(socket, assigns)}

  @impl true
  @spec render(map()) :: Phoenix.LiveView.Rendered.t()
  def render(assigns) do
    ~H"""
    <div id={@id} class="h-full">
      <.file_panel
        connected={@connected}
        file_transfer={@file_transfer}
        nickname={@nickname}
        peer_nick={@peer_nick}
        peer_locale={@peer_locale}
        max_file_size_mb={@max_file_size_mb}
        blocked_file_extensions={@blocked_file_extensions}
      />
    </div>
    """
  end

  @spec assign_context(Phoenix.LiveView.Socket.t(), map()) :: Phoenix.LiveView.Socket.t()
  # Only what the parent sent changes; the rest keeps its value from mount.
  defp assign_context(socket, assigns) do
    DialogIsland.take(socket, assigns, [:connected, :nickname, :peer_nick, :peer_locale, :token])
  end

  @spec handle_ft(Phoenix.LiveView.Socket.t(), String.t(), map()) ::
          Phoenix.LiveView.Socket.t()
  defp handle_ft(socket, "file_transfer_ready", _params) do
    socket
    |> assign(file_transfer_ready: true)
    |> ensure_file_transfer()
    |> maybe_push_ft_config()
    |> summarize()
  end

  # A file that waited in the queue is now on offer: the line saying it waits
  # is no longer true, so it goes.
  defp handle_ft(socket, "ft_offer_sent", _params) do
    send(self(), {:p2p_clear_notice, queued_notice()})

    socket
    |> assign(file_transfer: ft_meta("offering", socket.assigns.nickname))
    |> summarize()
  end

  defp handle_ft(socket, "ft_offer_received", _params) do
    send(self(), {:p2p_console_section, "files"})

    socket
    |> assign(file_transfer: ft_meta("offer_received", socket.assigns.peer_nick))
    |> summarize()
  end

  defp handle_ft(socket, "ft_respond", %{"accepted" => "true"}) do
    push_event(socket, "ft_accept", %{})
  end

  defp handle_ft(socket, "ft_respond", _params) do
    push_event(socket, "ft_reject", %{})
  end

  defp handle_ft(socket, "ft_accepted", _params) do
    socket
    |> merge_ft(%{status: "transferring", percent: 0})
    |> summarize()
  end

  defp handle_ft(socket, "ft_progress", params) do
    socket
    |> merge_ft(%{
      status: "transferring",
      percent: params["percent"],
      speed: params["speed"],
      eta: params["eta"]
    })
    |> summarize()
  end

  # A finished transfer returns to "ready" — the lobby connection stays alive.
  defp handle_ft(socket, "ft_completed", _params) do
    Logger.debug("Lobby file completed")

    # Single-writer rule: only the RECEIVING side persists the shared notice
    # (both hooks fire ft_completed; without a writer the line would land in
    # the PM twice).
    receiver? = (socket.assigns.file_transfer || %{})[:sender_nick] != socket.assigns.nickname

    send(
      self(),
      {:p2p_feature_notice, :file, dgettext("lobby", "File transfer completed."),
       scope: :shared, writer: receiver?}
    )

    socket
    |> assign(file_transfer: %{status: "ready"})
    |> maybe_push_ft_config()
    |> summarize()
  end

  defp handle_ft(socket, "ft_failed", params) do
    socket
    |> merge_ft(%{status: "failed", reason: params["reason"]})
    |> summarize()
  end

  defp handle_ft(socket, "ft_cancelled", _params) do
    socket
    |> assign(file_transfer: %{status: "ready"})
    |> maybe_push_ft_config()
    |> summarize()
  end

  defp handle_ft(socket, "ft_reset", _params) do
    socket
    |> assign(file_transfer: %{status: "ready"})
    |> maybe_push_ft_config()
    |> summarize()
  end

  defp handle_ft(socket, "ft_validation_error", params) do
    socket
    |> assign(file_transfer: %{status: "validation_error", validation_error: params["error"]})
    |> summarize()
  end

  defp handle_ft(socket, "ft_accept_offer", _params) do
    push_event(socket, "ft_accept", %{})
  end

  defp handle_ft(socket, "ft_cancel", _params) do
    push_event(socket, "ft_cancel", %{nickname: socket.assigns.nickname})
  end

  defp handle_ft(socket, "ft_retry", _params) do
    push_event(socket, "ft_retry", %{})
  end

  # A second file picked mid-transfer waits its turn in the browser's queue.
  # Nothing about the transfer on screen changes, so without a line of its own
  # the pick reads as a click that did nothing.
  defp handle_ft(socket, "ft_queued", _params) do
    send(self(), {:p2p_feature_notice, :file, queued_notice(), scope: :local})

    socket
  end

  defp handle_ft(socket, "ft_paused", _params) do
    socket |> merge_ft(%{status: "paused"}) |> summarize()
  end

  defp handle_ft(socket, "ft_resumed", _params) do
    socket |> merge_ft(%{status: "transferring"}) |> summarize()
  end

  defp handle_ft(socket, _name, _params), do: socket

  @spec queued_notice() :: String.t()
  defp queued_notice do
    dgettext("lobby", "A file is queued for after the current transfer.")
  end

  @spec ensure_file_transfer(Phoenix.LiveView.Socket.t()) :: Phoenix.LiveView.Socket.t()
  defp ensure_file_transfer(%{assigns: %{file_transfer: nil}} = socket) do
    assign(socket, file_transfer: %{status: "ready"})
  end

  defp ensure_file_transfer(socket), do: socket

  @spec merge_ft(Phoenix.LiveView.Socket.t(), map()) :: Phoenix.LiveView.Socket.t()
  defp merge_ft(socket, patch) do
    assign(socket, file_transfer: Map.merge(socket.assigns.file_transfer || %{}, patch))
  end

  @spec maybe_push_ft_config(Phoenix.LiveView.Socket.t()) :: Phoenix.LiveView.Socket.t()
  defp maybe_push_ft_config(%{assigns: %{file_transfer_ready: true}} = socket) do
    push_event(socket, "ft_config", %{
      max_size_mb: socket.assigns.max_file_size_mb,
      blocked_extensions: socket.assigns.blocked_file_extensions
    })
  end

  defp maybe_push_ft_config(socket), do: socket

  # A transfer on stage: its status and sender, and nothing about the file.
  @spec ft_meta(String.t(), String.t()) :: map()
  defp ft_meta(status, sender_nick) do
    %{status: status, active: true, sender_nick: sender_nick}
  end

  # The host owns the cross-cutting read-model (taskbar badge + Statistics strip);
  # mirror just the fields those readers need.
  @spec summarize(Phoenix.LiveView.Socket.t()) :: Phoenix.LiveView.Socket.t()
  defp summarize(socket) do
    summary =
      case socket.assigns.file_transfer do
        nil -> nil
        ft -> Map.take(ft, [:status, :sender_nick, :percent, :speed, :active])
      end

    send(self(), {:feature_summary, :file, summary})
    socket
  end

  @spec max_file_size_mb() :: integer()
  defp max_file_size_mb do
    Application.get_env(:retro_hex_chat, :file_transfer_max_size_mb, 500)
  end

  @spec blocked_file_extensions() :: [String.t()]
  defp blocked_file_extensions do
    Application.get_env(
      :retro_hex_chat,
      :file_transfer_blocked_extensions,
      @default_blocked_extensions
    )
  end
end
