defmodule RetroHexChatWeb.ComposerPlaceholderTest do
  use RetroHexChatWeb.LiveViewCase, async: false

  @moduletag :liveview

  test "composer placeholder follows the active channel after switch_tab", %{conn: conn} do
    nick = "probe#{uid()}"
    {:ok, view, _html} = live(chat_conn(conn, nick), "/")

    view
    |> element(~s([data-testid="chat-input-form"]))
    |> render_submit(%{"input" => "/join #probe1"})

    assert render(view) =~ "Message to #probe1"

    render_click(view, "switch_tab", %{"type" => "channel", "label" => "#lobby"})
    assert render(view) =~ "Message to #lobby"

    render_click(view, "switch_tab", %{"type" => "channel", "label" => "#probe1"})
    assert render(view) =~ "Message to #probe1"
  end

  # The form and its field are locked around every change and submit, and put
  # back from a snapshot when the reply lands — a snapshot that can name the
  # conversation before. The field's hook reads the server's placeholder from
  # the composer's wrapper, which no lock touches.
  test "the composer's wrapper carries the placeholder the field must show", %{conn: conn} do
    {:ok, view, _html} = live(chat_conn(conn, "probe#{uid()}"), "/")

    submit_command_sync(view, "/join #probe2")

    assert has_element?(
             view,
             ~s([data-testid="chat-input"][data-placeholder^="Message to #probe2"])
           )

    render_click(view, "switch_tab", %{"type" => "channel", "label" => "#lobby"})

    assert has_element?(
             view,
             ~s([data-testid="chat-input"][data-placeholder^="Message to #lobby"])
           )
  end
end
