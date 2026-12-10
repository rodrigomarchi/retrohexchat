defmodule RetroHexChatWeb.ChatLive.DosWindowTest do
  @moduledoc """
  The DOS Prompt, from the desktop: a sheet that switches the PC on, the PC in
  the window (an iframe the browser makes, kept across reconnects), and the
  questions asked before anything throws the session away — closing the
  window or restarting the PC. Opening it in its own tab is a boot too.

  The PC itself runs in the browser; here it is the events the hook receives.
  """
  use RetroHexChatWeb.LiveViewCase, async: false

  @moduletag :liveview

  alias RetroHexChat.Dos.Schema.Boot
  alias RetroHexChat.Repo
  alias RetroHexChat.Services.NickServ
  alias RetroHexChatWeb.Components.UI.AppGroups

  setup ctx do
    owner = "Dos#{uid()}"
    {:ok, _} = NickServ.register(owner, "password123")
    {:ok, view, _html} = ctx.conn |> chat_conn(owner, pre_identified: true) |> live("/")
    %{view: view}
  end

  defp boots, do: Repo.aggregate(Boot, :count)

  # The window as the browser draws it: the hook has loaded and says so.
  defp ready(view) do
    render_hook(element(view, "#dos-frame"), "dos_ready", %{})
    view
  end

  defp click(view, testid), do: view |> element(~s([data-testid="#{testid}"])) |> render_click()

  defp close(view),
    do:
      view
      |> element(~s([data-testid="dos-window"] [data-window-control="close"]))
      |> render_click()

  defp power_on(view) do
    view |> ready() |> click("dos-power-on")
    assert_push_event(view, "dos:power_on", %{url: _})
    view
  end

  test "/dos opens the window on its sheet, with the PC off", ctx do
    submit_command_sync(ctx.view, "/dos")

    assert_push_event(ctx.view, "window_command", %{action: "open", id: "dos"})
    html = render(ctx.view)
    assert html =~ ~s(data-testid="dos-window")
    assert html =~ ~s(data-testid="dos-power-on")
    assert html =~ ~s(data-testid="dos-open-tab")
    assert html =~ "FreeDOS"
    refute html =~ ~s(data-testid="dos-restart")
  end

  test "its sheet shows the PC's screen, says what runs it and links its licences", ctx do
    html = render(ctx.view)
    base = Application.fetch_env!(:retro_hex_chat, :arcade_base_url)

    assert html =~ ~r{<img[^>]*src="/images/tools/dos_screen[^"]*\.webp"[^>]*alt="[^"]+"}
    assert html =~ "powered by FreeDOS"
    assert html =~ ~s(href="#{base}/licenses/freedos.txt")
  end

  test "its menu entry opens it too", ctx do
    render_hook(ctx.view, "open_dos", %{})

    assert_push_event(ctx.view, "window_command", %{action: "open", id: "dos"})
  end

  test "switching it on records a boot and hands the browser the PC to start", ctx do
    before = boots()
    ctx.view |> ready() |> click("dos-power-on")

    base = Application.fetch_env!(:retro_hex_chat, :arcade_base_url)
    expected = base <> "/freedos/index.html?embed=1"
    assert_push_event(ctx.view, "dos:power_on", %{url: ^expected})
    assert boots() == before + 1

    html = render(ctx.view)
    assert html =~ ~s(data-testid="dos-restart")
    assert html =~ ~s(data-testid="dos-fullscreen")
    # The PC's frame lives in a part LiveView never patches.
    assert html =~ ~r/id="dos-screen"[^>]*phx-update="ignore"[^>]*data-on="true"/
  end

  test "the switch waits for the screen's code to be in the page", ctx do
    assert has_element?(ctx.view, ~s([data-testid="dos-power-on"][disabled]))

    ready(ctx.view)
    refute has_element?(ctx.view, ~s([data-testid="dos-power-on"][disabled]))
  end

  # A double click sends the event twice before the button is gone.
  test "switching it on again while it is on does nothing", ctx do
    view = power_on(ctx.view)

    render_hook(element(view, "#dos-frame"), "dos_power_on", %{})
    refute_push_event(view, "dos:power_on", %{})
  end

  test "closing it while off closes at once", ctx do
    close(ctx.view)

    assert_push_event(ctx.view, "window_command", %{action: "close", id: "dos"})
    refute render(ctx.view) =~ ~s(data-testid="dos-confirm-dialog")
  end

  test "closing it while on asks first: cancel keeps it, confirm switches it off", ctx do
    view = power_on(ctx.view)

    close(view)
    assert render(view) =~ "Switch the PC off?"
    refute_push_event(view, "window_command", %{action: "close", id: "dos"})

    click(view, "dos-confirm-cancel")
    refute render(view) =~ "Switch the PC off?"
    assert render(view) =~ ~s(data-testid="dos-restart")

    close(view)
    click(view, "dos-confirm-ok")
    assert_push_event(view, "dos:power_off", %{})
    assert_push_event(view, "window_command", %{action: "close", id: "dos"})
    assert render(view) =~ ~s(data-testid="dos-power-on")
  end

  test "restarting asks first, then restarts the PC", ctx do
    view = power_on(ctx.view)

    click(view, "dos-restart")
    assert render(view) =~ "Restart the PC?"

    click(view, "dos-confirm-ok")
    assert_push_event(view, "dos:restart", %{})
    refute render(view) =~ "Restart the PC?"
  end

  test "after a reconnect the browser says the PC is still on; no new boot is counted", ctx do
    before = boots()
    render_hook(element(ctx.view, "#dos-frame"), "dos_restore", %{})

    assert boots() == before
    assert render(ctx.view) =~ ~s(data-testid="dos-restart")
  end

  # A link the browser opens on the click itself: a tab opened later, from a
  # server event, is a pop-up the browser blocks.
  test "opening it in a tab is a link to /play/dos, and a boot too", ctx do
    assert ctx.view
           |> element(~s(a[data-testid="dos-open-tab"][href="/play/dos"][target="_blank"]))
           |> has_element?()

    before = boots()
    click(ctx.view, "dos-open-tab")
    assert boots() == before + 1
  end

  test "a link of ours opens it (?open=dos), as the site's page links it", ctx do
    {:ok, view, _html} =
      ctx.conn |> chat_conn("Lnk#{uid()}", pre_identified: true) |> live("/?open=dos")

    assert_push_event(view, "window_command", %{action: "open", id: "dos"})
  end

  test "Start > Accessories lists it, by its translated name" do
    assert %{action: "open_dos", icon_fn: :icon_dos, label: "DOS Prompt"} =
             Enum.find(AppGroups.items(:accessories), &(&1[:action] == "open_dos"))
  end

  describe "a visitor" do
    test "asking for it is asked to register, with the DOS Prompt's words and icon", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/")

      render_hook(view, "open_dos", %{})

      assert_push_event(view, "analytics", %{name: "signup_prompt", params: %{feature: :dos}})
      assert render(view) =~ "The DOS Prompt is for registered members."
      refute_push_event(view, "window_command", %{action: "open", id: "dos"})
    end

    test "never gets the window drawn, so its switch cannot be reached", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/")

      refute has_element?(view, ~s([data-testid="dos-window"]))
      refute has_element?(view, "#dos-frame")
    end
  end
end
