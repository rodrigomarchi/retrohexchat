defmodule RetroHexChatWeb.P2PLive.Components.P2PFileIslandTest do
  use RetroHexChatWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  alias RetroHexChatWeb.Components.UI.FileTransfer
  alias RetroHexChatWeb.P2PLive.Components.P2PFileIsland

  @moduletag :unit

  defp ft(name, params \\ %{}), do: {:ft_event, name, params}

  test "prompts to connect before the lobby is connected" do
    html = render_component(P2PFileIsland, id: P2PFileIsland.id(), connected: false)

    refute html =~ ~s(data-testid="lobby-file-panel")
    assert html =~ "Connect to send a file"
  end

  test "mounts the transfer hook and offers a browse control once ready" do
    html =
      render_component(P2PFileIsland,
        id: P2PFileIsland.id(),
        connected: true,
        action: ft("file_transfer_ready")
      )

    assert html =~ ~s(data-testid="lobby-file-panel")
    # The hook element is present so the data channel stays live for the connection.
    assert html =~ ~s(phx-hook="FileTransferHook")
    assert html =~ ~s(id="lobby-file-transfer")
    assert html =~ ~s(data-testid="p2p-files-dropzone")
    assert html =~ "Browse files"
  end

  # A file's name and size travel only between the two browsers: the server
  # draws an empty slot the receiving browser fills, and never keeps or shows
  # a name, even one a client sends it.
  test "shows an incoming offer in a card whose name and size the browser fills" do
    html =
      render_component(P2PFileIsland,
        id: P2PFileIsland.id(),
        connected: true,
        peer_nick: "trinity",
        action: ft("ft_offer_received", %{"file_name" => "photo.png", "formatted_size" => "1 MB"})
      )

    refute html =~ "photo.png"
    refute html =~ "1 MB"
    assert html =~ ~s(data-ft-file-name)
    assert html =~ ~s(data-ft-file-size)
    assert html =~ ~s(phx-update="ignore")
    assert html =~ ~s(data-testid="p2p-files-transfer-stage")
    assert html =~ "Incoming file offer"
    assert html =~ "Accept"
  end

  test "keeps no file name in what it mirrors to the host" do
    render_component(P2PFileIsland,
      id: P2PFileIsland.id(),
      connected: true,
      nickname: "neo",
      action: ft("ft_offer_sent", %{"file_name" => "photo.png", "formatted_size" => "1 MB"})
    )

    assert_received {:feature_summary, :file, summary}
    refute inspect(summary) =~ "photo.png"
    assert summary.status == "offering"
  end

  test "says a transfer completed without naming the file" do
    render_component(P2PFileIsland,
      id: P2PFileIsland.id(),
      connected: true,
      nickname: "neo",
      action: ft("ft_completed", %{"file_name" => "photo.png"})
    )

    assert_received {:p2p_feature_notice, :file, text, _opts}
    refute text =~ "photo.png"
    assert text =~ "File transfer completed"
  end

  test "offers the sender, and only the sender, a way to try a failed transfer again" do
    sender =
      render_component(&FileTransfer.file_transfer/1,
        state: "failed",
        direction: "sending",
        on_retry: "ft_retry"
      )

    receiver =
      render_component(&FileTransfer.file_transfer/1,
        state: "failed",
        direction: "receiving",
        on_retry: "ft_retry"
      )

    assert sender =~ ~s(data-testid="file-transfer-retry")
    assert sender =~ ~s(phx-click="ft_retry")
    assert sender =~ "Try again"
    refute receiver =~ ~s(data-testid="file-transfer-retry")
  end

  test "renders a blocked-extension validation error" do
    html =
      render_component(P2PFileIsland,
        id: P2PFileIsland.id(),
        connected: true,
        action: ft("ft_validation_error", %{"error" => "Blocked file type: .exe"})
      )

    assert html =~ ~s(data-testid="lobby-ft-validation-error")
    assert html =~ "Blocked file type: .exe"
  end
end
