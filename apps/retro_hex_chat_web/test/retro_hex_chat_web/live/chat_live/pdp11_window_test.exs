defmodule RetroHexChatWeb.ChatLive.Pdp11WindowTest do
  @moduledoc """
  The PDP-11, from the desktop: a window that explains the PDP-11 and opens
  it in a tab of its own — the PDP-11 never runs inside the chat's page. Opening
  it records a boot of the PDP-11, which `#pdp11` hears about.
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

  defp pdp11_boots, do: Repo.aggregate(from(b in Boot, where: b.pc == :pdp11), :count)

  defp open(view) do
    submit_command_sync(view, "/pdp11")
    view
  end

  test "/pdp11 opens the window, managed: it is drawn only while open", ctx do
    refute has_element?(ctx.view, ~s([data-testid="pdp11-window"]))

    view = open(ctx.view)

    assert_push_event(view, "window_command", %{action: "open", id: "pdp11"})
    assert has_element?(view, ~s([data-testid="pdp11-window"]))
    assert "pdp11" in :sys.get_state(view.pid).socket.assigns.open_windows
  end

  test "its menu entry opens it too", ctx do
    render_hook(ctx.view, "open_pdp11", %{})

    assert_push_event(ctx.view, "window_command", %{action: "open", id: "pdp11"})
  end

  test "Open the PDP-11 is a link to /play/pdp11 in a new tab, and records a PDP-11 boot",
       ctx do
    view = open(ctx.view)

    link =
      ~s(.dos-catalog__footer a[data-testid="pdp11-open-pc"][href="/play/pdp11"][target="_blank"][rel="noopener"])

    assert has_element?(view, link)

    before = pdp11_boots()
    view |> element(link) |> render_click()
    assert pdp11_boots() == before + 1
  end

  test "it shows the PDP-11's desktop, says what runs it and links its licences and source",
       ctx do
    html = ctx.view |> open() |> render()
    base = Application.fetch_env!(:retro_hex_chat, :arcade_base_url)

    assert html =~ ~r{<img[^>]*src="/images/tools/pdp11_screen[^"]*\.webp"[^>]*alt="[^"]+"}
    assert html =~ "powered by Unix"
    assert html =~ ~s(href="#{base}/licenses/pdp11.txt")
    assert html =~ ~s(href="#{base}/pdp11/source/")
  end

  describe "what the window explains" do
    test "tabs for the PDP-11, how it works and first steps, then one per category, each with an icon",
         ctx do
      view = open(ctx.view)

      for tab <- ~w(pdp11 safety first-steps games tools) do
        assert has_element?(view, ~s([data-testid="pdp11-tab-#{tab}"] svg)), tab
      end

      html = render(view)
      assert html =~ "What is the PDP-11?"
      assert html =~ "Why it is safe"
      assert html =~ "The System list"
      assert html =~ "Paul Nankervis"
      refute html =~ "simulated by v86"
    end

    test "a category lists its programs as cards with their pictures; a card opens the sheet, and Back returns",
         ctx do
      view = open(ctx.view)
      assert has_element?(view, ~s([data-testid="pdp11-card-adventure"]))
      assert render(view) =~ ~r{/images/pdp11/adventure[^"]*\.webp}

      view |> element(~s([data-testid="pdp11-card-adventure"])) |> render_click()
      assert has_element?(view, ~s([data-testid="pdp11-sheet-adventure"]))
      command = view |> element(~s([data-testid="pdp11-command"])) |> render()
      assert command =~ "System ▸ 2.11BSD"
      assert render(view) =~ "/usr/games/adventure"
      assert view |> element(~s([data-testid="pdp11-quit"])) |> render() =~ "yes and Enter"

      view |> element(~s([data-testid="pdp11-back"])) |> render_click()
      refute has_element?(view, ~s([data-testid="pdp11-sheet-adventure"]))
      assert has_element?(view, ~s([data-testid="pdp11-card-adventure"]))
    end

    test "the sheet's Open the PDP-11 records a boot too", ctx do
      view = open(ctx.view)
      view |> element(~s([data-testid="pdp11-tab-tools"])) |> render_click()
      view |> element(~s([data-testid="pdp11-card-cc"])) |> render_click()

      before = pdp11_boots()

      view
      |> element(~s([data-testid="pdp11-sheet-cc"] [data-testid="pdp11-open-pc"]))
      |> render_click()

      assert pdp11_boots() == before + 1
    end

    test "the tab chosen is kept across the window's own updates", ctx do
      view = open(ctx.view)
      view |> element(~s([data-testid="pdp11-tab-tools"])) |> render_click()
      view |> element(~s([data-testid="pdp11-card-vi"])) |> render_click()

      assert view |> element(~s([data-testid="pdp11-tab-tools"])) |> render() =~
               ~s(data-state="active")
    end
  end

  test "a link of ours opens it (?open=pdp11), as the site's page links it", ctx do
    {:ok, view, _html} =
      ctx.conn |> chat_conn("Lnk#{uid()}", pre_identified: true) |> live("/?open=pdp11")

    assert_push_event(view, "window_command", %{action: "open", id: "pdp11"})
  end

  test "Start > Accessories lists it, after the DOS Prompt" do
    items = AppGroups.items(:accessories)

    assert %{action: "open_pdp11", icon_fn: :icon_pdp11, label: "PDP-11"} =
             Enum.find(items, &(&1[:action] == "open_pdp11"))

    actions = Enum.map(items, & &1[:action])

    assert Enum.find_index(actions, &(&1 == "open_pdp11")) >
             Enum.find_index(actions, &(&1 == "open_dos"))
  end

  describe "a visitor" do
    test "asking for it is asked to register, with the PDP-11's words and icon", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/")

      render_hook(view, "open_pdp11", %{})

      assert_push_event(view, "analytics", %{
        name: "signup_prompt",
        params: %{feature: :pdp11}
      })

      assert render(view) =~ "The PDP-11 is for registered members."
      refute has_element?(view, ~s([data-testid="pdp11-window"]))
    end
  end
end
