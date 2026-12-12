defmodule RetroHexChatWeb.ChatLive.KolibriosWindowTest do
  @moduledoc """
  The KolibriOS PC, from the desktop: a window that explains the PC and opens
  it in a tab of its own — the PC never runs inside the chat's page. Opening
  it records a boot of the KolibriOS PC, which `#kolibrios` hears about.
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

  defp kolibrios_boots, do: Repo.aggregate(from(b in Boot, where: b.pc == :kolibrios), :count)

  defp open(view) do
    submit_command_sync(view, "/kolibrios")
    view
  end

  test "/kolibrios opens the window, managed: it is drawn only while open", ctx do
    refute has_element?(ctx.view, ~s([data-testid="kolibrios-window"]))

    view = open(ctx.view)

    assert_push_event(view, "window_command", %{action: "open", id: "kolibrios"})
    assert has_element?(view, ~s([data-testid="kolibrios-window"]))
    assert "kolibrios" in :sys.get_state(view.pid).socket.assigns.open_windows
  end

  test "its menu entry opens it too", ctx do
    render_hook(ctx.view, "open_kolibrios", %{})

    assert_push_event(ctx.view, "window_command", %{action: "open", id: "kolibrios"})
  end

  test "Open the PC is a link to /play/kolibrios in a new tab, and records a KolibriOS boot",
       ctx do
    view = open(ctx.view)

    link =
      ~s(.dos-catalog__footer a[data-testid="kolibrios-open-pc"][href="/play/kolibrios"][target="_blank"][rel="noopener"])

    assert has_element?(view, link)

    before = kolibrios_boots()
    view |> element(link) |> render_click()
    assert kolibrios_boots() == before + 1
  end

  test "it shows the PC's desktop, says what runs it and links its licences and source", ctx do
    html = ctx.view |> open() |> render()
    base = Application.fetch_env!(:retro_hex_chat, :arcade_base_url)

    assert html =~ ~r{<img[^>]*src="/images/tools/kolibrios_screen[^"]*\.webp"[^>]*alt="[^"]+"}
    assert html =~ "powered by KolibriOS"
    assert html =~ ~s(href="#{base}/licenses/kolibrios.txt")
    assert html =~ ~s(href="#{base}/kolibrios/source/")
  end

  describe "what the window explains" do
    test "tabs for KolibriOS, how it works and first steps, then one per category, each with an icon",
         ctx do
      view = open(ctx.view)

      for tab <- ~w(kolibrios safety first-steps games demos accessories system) do
        assert has_element?(view, ~s([data-testid="kolibrios-tab-#{tab}"] svg)), tab
      end

      html = render(view)
      assert html =~ "What is KolibriOS?"
      assert html =~ "Why it is safe"
      assert html =~ "With sound"
      assert html =~ "Win+R"
      assert html =~ "Ctrl+Alt+Del"
    end

    test "a category lists its programs as cards with their pictures; a card opens the sheet, and Back returns",
         ctx do
      view = open(ctx.view)
      assert has_element?(view, ~s([data-testid="kolibrios-card-tetris"]))
      assert render(view) =~ ~r{/images/kolibrios/tetris[^"]*\.webp}

      view |> element(~s([data-testid="kolibrios-card-tetris"])) |> render_click()
      assert has_element?(view, ~s([data-testid="kolibrios-sheet-tetris"]))
      command = view |> element(~s([data-testid="kolibrios-command"])) |> render()
      assert command =~ "Desktop ▸ TETRIS"
      assert render(view) =~ "type /sys/games/tetris and press Enter"
      assert view |> element(~s([data-testid="kolibrios-quit"])) |> render() =~ "Alt+F4"

      view |> element(~s([data-testid="kolibrios-back"])) |> render_click()
      refute has_element?(view, ~s([data-testid="kolibrios-sheet-tetris"]))
      assert has_element?(view, ~s([data-testid="kolibrios-card-tetris"]))
    end

    test "the sheet's Open the PC records a boot too", ctx do
      view = open(ctx.view)
      view |> element(~s([data-testid="kolibrios-tab-accessories"])) |> render_click()
      view |> element(~s([data-testid="kolibrios-card-animage"])) |> render_click()

      before = kolibrios_boots()

      view
      |> element(~s([data-testid="kolibrios-sheet-animage"] [data-testid="kolibrios-open-pc"]))
      |> render_click()

      assert kolibrios_boots() == before + 1
    end

    test "the tab chosen is kept across the window's own updates", ctx do
      view = open(ctx.view)
      view |> element(~s([data-testid="kolibrios-tab-demos"])) |> render_click()
      view |> element(~s([data-testid="kolibrios-card-plasma"])) |> render_click()

      assert view |> element(~s([data-testid="kolibrios-tab-demos"])) |> render() =~
               ~s(data-state="active")
    end
  end

  test "a link of ours opens it (?open=kolibrios), as the site's page links it", ctx do
    {:ok, view, _html} =
      ctx.conn |> chat_conn("Lnk#{uid()}", pre_identified: true) |> live("/?open=kolibrios")

    assert_push_event(view, "window_command", %{action: "open", id: "kolibrios"})
  end

  test "Start > Accessories lists it, after the DOS Prompt" do
    items = AppGroups.items(:accessories)

    assert %{action: "open_kolibrios", icon_fn: :icon_kolibrios, label: "KolibriOS"} =
             Enum.find(items, &(&1[:action] == "open_kolibrios"))

    actions = Enum.map(items, & &1[:action])

    assert Enum.find_index(actions, &(&1 == "open_kolibrios")) >
             Enum.find_index(actions, &(&1 == "open_dos"))
  end

  describe "a visitor" do
    test "asking for it is asked to register, with KolibriOS's words and icon", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/")

      render_hook(view, "open_kolibrios", %{})

      assert_push_event(view, "analytics", %{
        name: "signup_prompt",
        params: %{feature: :kolibrios}
      })

      assert render(view) =~ "The KolibriOS PC is for registered members."
      refute has_element?(view, ~s([data-testid="kolibrios-window"]))
    end
  end
end
