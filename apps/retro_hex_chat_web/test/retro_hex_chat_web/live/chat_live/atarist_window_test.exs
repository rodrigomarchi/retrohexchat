defmodule RetroHexChatWeb.ChatLive.AtaristWindowTest do
  @moduledoc """
  The Atari ST, from the desktop: a window that explains the Atari ST and opens
  it in a tab of its own — the Atari ST never runs inside the chat's page. Opening
  it records a boot of the Atari ST, which `#atarist` hears about.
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

  defp atarist_boots, do: Repo.aggregate(from(b in Boot, where: b.pc == :atarist), :count)

  defp open(view) do
    submit_command_sync(view, "/atarist")
    view
  end

  test "/atarist opens the window, managed: it is drawn only while open", ctx do
    refute has_element?(ctx.view, ~s([data-testid="atarist-window"]))

    view = open(ctx.view)

    assert_push_event(view, "window_command", %{action: "open", id: "atarist"})
    assert has_element?(view, ~s([data-testid="atarist-window"]))
    assert "atarist" in :sys.get_state(view.pid).socket.assigns.open_windows
  end

  test "its menu entry opens it too", ctx do
    render_hook(ctx.view, "open_atarist", %{})

    assert_push_event(ctx.view, "window_command", %{action: "open", id: "atarist"})
  end

  test "Open the Atari ST is a link to /play/atarist in a new tab, and records an Atari ST boot",
       ctx do
    view = open(ctx.view)

    link =
      ~s(.dos-catalog__footer a[data-testid="atarist-open-pc"][href="/play/atarist"][target="_blank"][rel="noopener"])

    assert has_element?(view, link)

    before = atarist_boots()
    view |> element(link) |> render_click()
    assert atarist_boots() == before + 1
  end

  test "it shows the Atari ST's desktop, says what runs it and links its licences and source",
       ctx do
    html = ctx.view |> open() |> render()
    base = Application.fetch_env!(:retro_hex_chat, :arcade_base_url)

    assert html =~ ~r{<img[^>]*src="/images/tools/atarist_screen[^"]*\.webp"[^>]*alt="[^"]+"}
    assert html =~ "powered by EmuTOS"
    assert html =~ ~s(href="#{base}/licenses/atarist.txt")
    assert html =~ ~s(href="#{base}/atarist/source/")
  end

  describe "what the window explains" do
    test "tabs for Atari ST, how it works and first steps, then one per category, each with an icon",
         ctx do
      view = open(ctx.view)

      for tab <- ~w(atarist safety first-steps games demos system) do
        assert has_element?(view, ~s([data-testid="atarist-tab-#{tab}"] svg)), tab
      end

      html = render(view)
      assert html =~ "What is the Atari ST?"
      assert html =~ "Why it is safe"
      assert html =~ "The Disk list"
      assert html =~ "simulated by EstyJS"
      refute html =~ "simulated by v86"
    end

    test "a category lists its programs as cards with their pictures; a card opens the sheet, and Back returns",
         ctx do
      view = open(ctx.view)
      assert has_element?(view, ~s([data-testid="atarist-card-nova"]))
      assert render(view) =~ ~r{/images/atarist/nova[^"]*\.webp}

      view |> element(~s([data-testid="atarist-card-nova"])) |> render_click()
      assert has_element?(view, ~s([data-testid="atarist-sheet-nova"]))
      command = view |> element(~s([data-testid="atarist-command"])) |> render()
      assert command =~ "Disk ▸ Nova Defense"
      assert render(view) =~ "Pick Nova Defense in the Disk list"
      assert view |> element(~s([data-testid="atarist-quit"])) |> render() =~ "Pick another disk"

      view |> element(~s([data-testid="atarist-back"])) |> render_click()
      refute has_element?(view, ~s([data-testid="atarist-sheet-nova"]))
      assert has_element?(view, ~s([data-testid="atarist-card-nova"]))
    end

    test "the sheet's Open the Atari ST records a boot too", ctx do
      view = open(ctx.view)
      view |> element(~s([data-testid="atarist-tab-demos"])) |> render_click()
      view |> element(~s([data-testid="atarist-card-stepback"])) |> render_click()

      before = atarist_boots()

      view
      |> element(~s([data-testid="atarist-sheet-stepback"] [data-testid="atarist-open-pc"]))
      |> render_click()

      assert atarist_boots() == before + 1
    end

    test "the tab chosen is kept across the window's own updates", ctx do
      view = open(ctx.view)
      view |> element(~s([data-testid="atarist-tab-demos"])) |> render_click()
      view |> element(~s([data-testid="atarist-card-tstd0hmg"])) |> render_click()

      assert view |> element(~s([data-testid="atarist-tab-demos"])) |> render() =~
               ~s(data-state="active")
    end
  end

  test "a link of ours opens it (?open=atarist), as the site's page links it", ctx do
    {:ok, view, _html} =
      ctx.conn |> chat_conn("Lnk#{uid()}", pre_identified: true) |> live("/?open=atarist")

    assert_push_event(view, "window_command", %{action: "open", id: "atarist"})
  end

  test "Start > Accessories lists it, after the DOS Prompt" do
    items = AppGroups.items(:accessories)

    assert %{action: "open_atarist", icon_fn: :icon_atarist, label: "Atari ST"} =
             Enum.find(items, &(&1[:action] == "open_atarist"))

    actions = Enum.map(items, & &1[:action])

    assert Enum.find_index(actions, &(&1 == "open_atarist")) >
             Enum.find_index(actions, &(&1 == "open_dos"))
  end

  describe "a visitor" do
    test "asking for it is asked to register, with Atari ST's words and icon", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/")

      render_hook(view, "open_atarist", %{})

      assert_push_event(view, "analytics", %{
        name: "signup_prompt",
        params: %{feature: :atarist}
      })

      assert render(view) =~ "The Atari ST is for registered members."
      refute has_element?(view, ~s([data-testid="atarist-window"]))
    end
  end
end
