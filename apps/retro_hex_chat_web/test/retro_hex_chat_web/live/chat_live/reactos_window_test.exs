defmodule RetroHexChatWeb.ChatLive.ReactosWindowTest do
  @moduledoc """
  The ReactOS PC, from the desktop: a window that explains the PC and opens
  it in a tab of its own — the PC never runs inside the chat's page. Opening
  it records a boot of the ReactOS PC, which `#reactos` hears about.
  """
  use RetroHexChatWeb.LiveViewCase, async: false

  @moduletag :liveview

  import Ecto.Query, only: [from: 2]

  alias RetroHexChat.Pcs.Schema.Boot
  alias RetroHexChat.Repo
  alias RetroHexChat.Services.NickServ
  alias RetroHexChatWeb.Components.UI.AppGroups

  setup ctx do
    owner = "Ros#{uid()}"
    {:ok, _} = NickServ.register(owner, "password123")
    {:ok, view, _html} = ctx.conn |> chat_conn(owner, pre_identified: true) |> live("/")
    %{view: view}
  end

  defp reactos_boots, do: Repo.aggregate(from(b in Boot, where: b.pc == :reactos), :count)

  defp open(view) do
    submit_command_sync(view, "/reactos")
    view
  end

  test "/reactos opens the window, managed: it is drawn only while open", ctx do
    refute has_element?(ctx.view, ~s([data-testid="reactos-window"]))

    view = open(ctx.view)

    assert_push_event(view, "window_command", %{action: "open", id: "reactos"})
    assert has_element?(view, ~s([data-testid="reactos-window"]))
    assert "reactos" in :sys.get_state(view.pid).socket.assigns.open_windows
  end

  test "its menu entry opens it too", ctx do
    render_hook(ctx.view, "open_reactos", %{})

    assert_push_event(ctx.view, "window_command", %{action: "open", id: "reactos"})
  end

  test "Open the PC is a link to /play/reactos in a new tab, and records a ReactOS boot", ctx do
    view = open(ctx.view)

    link =
      ~s(.dos-catalog__footer a[data-testid="reactos-open-pc"][href="/play/reactos"][target="_blank"][rel="noopener"])

    assert has_element?(view, link)

    before = reactos_boots()
    view |> element(link) |> render_click()
    assert reactos_boots() == before + 1
  end

  test "it shows the PC's desktop, says what runs it and links its licences and source", ctx do
    html = ctx.view |> open() |> render()
    base = Application.fetch_env!(:retro_hex_chat, :arcade_base_url)

    assert html =~ ~r{<img[^>]*src="/images/tools/reactos_screen[^"]*\.webp"[^>]*alt="[^"]+"}
    assert html =~ "powered by ReactOS"
    assert html =~ ~s(href="#{base}/licenses/reactos.txt")
    assert html =~ ~s(href="#{base}/reactos/source/")
  end

  describe "what the window explains" do
    test "tabs for ReactOS, how it works and first steps, then one per category, each with an icon",
         ctx do
      view = open(ctx.view)

      for tab <- ~w(reactos safety first-steps games accessories system screensavers) do
        assert has_element?(view, ~s([data-testid="reactos-tab-#{tab}"] svg)), tab
      end

      html = render(view)
      assert html =~ "What is ReactOS?"
      assert html =~ "Why it is safe"
      assert html =~ "No sound"
      assert html =~ "Ctrl+Alt+Del"
    end

    test "a category lists its programs as cards with their pictures; a card opens the sheet, and Back returns",
         ctx do
      view = open(ctx.view)
      assert has_element?(view, ~s([data-testid="reactos-card-solitaire"]))
      assert render(view) =~ ~r{/images/reactos/solitaire[^"]*\.webp}

      view |> element(~s([data-testid="reactos-card-solitaire"])) |> render_click()
      assert has_element?(view, ~s([data-testid="reactos-sheet-solitaire"]))
      command = view |> element(~s([data-testid="reactos-command"])) |> render()
      assert command =~ "Start ▸ Programs ▸ Games ▸ Solitaire"
      assert render(view) =~ "type sol and press Enter"
      assert view |> element(~s([data-testid="reactos-quit"])) |> render() =~ "Alt+F4"

      view |> element(~s([data-testid="reactos-back"])) |> render_click()
      refute has_element?(view, ~s([data-testid="reactos-sheet-solitaire"]))
      assert has_element?(view, ~s([data-testid="reactos-card-solitaire"]))
    end

    test "the sheet's Open the PC records a boot too", ctx do
      view = open(ctx.view)
      view |> element(~s([data-testid="reactos-tab-accessories"])) |> render_click()
      view |> element(~s([data-testid="reactos-card-paint"])) |> render_click()

      before = reactos_boots()

      view
      |> element(~s([data-testid="reactos-sheet-paint"] [data-testid="reactos-open-pc"]))
      |> render_click()

      assert reactos_boots() == before + 1
    end

    test "the tab chosen is kept across the window's own updates", ctx do
      view = open(ctx.view)
      view |> element(~s([data-testid="reactos-tab-screensavers"])) |> render_click()
      view |> element(~s([data-testid="reactos-card-matrix"])) |> render_click()

      assert view |> element(~s([data-testid="reactos-tab-screensavers"])) |> render() =~
               ~s(data-state="active")
    end
  end

  test "a link of ours opens it (?open=reactos), as the site's page links it", ctx do
    {:ok, view, _html} =
      ctx.conn |> chat_conn("Lnk#{uid()}", pre_identified: true) |> live("/?open=reactos")

    assert_push_event(view, "window_command", %{action: "open", id: "reactos"})
  end

  test "Start > Accessories lists it, after the DOS Prompt" do
    items = AppGroups.items(:accessories)

    assert %{action: "open_reactos", icon_fn: :icon_reactos, label: "ReactOS"} =
             Enum.find(items, &(&1[:action] == "open_reactos"))

    actions = Enum.map(items, & &1[:action])

    assert Enum.find_index(actions, &(&1 == "open_reactos")) >
             Enum.find_index(actions, &(&1 == "open_dos"))
  end

  describe "a visitor" do
    test "asking for it is asked to register, with ReactOS's words and icon", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/")

      render_hook(view, "open_reactos", %{})

      assert_push_event(view, "analytics", %{name: "signup_prompt", params: %{feature: :reactos}})
      assert render(view) =~ "The ReactOS PC is for registered members."
      refute has_element?(view, ~s([data-testid="reactos-window"]))
    end
  end
end
