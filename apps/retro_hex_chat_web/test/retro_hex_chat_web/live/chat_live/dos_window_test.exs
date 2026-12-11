defmodule RetroHexChatWeb.ChatLive.DosWindowTest do
  @moduledoc """
  The DOS Prompt, from the desktop: a window that explains the PC and opens
  it in a tab of its own — the PC never runs inside the chat's page, where it
  would share the chat's thread. Opening it records a boot, which `#dos`
  hears about.
  """
  use RetroHexChatWeb.LiveViewCase, async: false

  @moduletag :liveview

  alias RetroHexChat.Dos.Schema.Boot
  alias RetroHexChat.Repo
  alias RetroHexChat.Services.NickServ
  alias RetroHexChatWeb.Components.UI.AppGroups
  alias RetroHexChatWeb.Site.Address

  setup ctx do
    owner = "Dos#{uid()}"
    {:ok, _} = NickServ.register(owner, "password123")
    {:ok, view, _html} = ctx.conn |> chat_conn(owner, pre_identified: true) |> live("/")
    %{view: view}
  end

  defp boots, do: Repo.aggregate(Boot, :count)

  defp open(view) do
    submit_command_sync(view, "/dos")
    view
  end

  test "/dos opens the window, managed: it is drawn only while open", ctx do
    refute has_element?(ctx.view, ~s([data-testid="dos-window"]))

    view = open(ctx.view)

    assert_push_event(view, "window_command", %{action: "open", id: "dos"})
    assert has_element?(view, ~s([data-testid="dos-window"]))
    assert "dos" in :sys.get_state(view.pid).socket.assigns.open_windows
  end

  test "its menu entry opens it too", ctx do
    render_hook(ctx.view, "open_dos", %{})

    assert_push_event(ctx.view, "window_command", %{action: "open", id: "dos"})
  end

  test "the PC is never in the window: no frame, no switch", ctx do
    html = ctx.view |> open() |> render()

    refute html =~ ~s(id="dos-screen")
    refute html =~ ~s(data-testid="dos-power-on")
    refute html =~ "DosHook"
  end

  test "Open the PC is a link to /play/dos in a new tab, and records a boot", ctx do
    view = open(ctx.view)

    link =
      ~s(.dos-catalog__footer a[data-testid="dos-open-pc"][href="/play/dos"][target="_blank"][rel="noopener"])

    assert has_element?(view, link)

    before = boots()
    view |> element(link) |> render_click()
    assert boots() == before + 1
  end

  test "it shows the PC's screen, says what runs it and links its licences and source", ctx do
    html = ctx.view |> open() |> render()
    base = Application.fetch_env!(:retro_hex_chat, :arcade_base_url)

    assert html =~ ~r{<img[^>]*src="/images/tools/dos_screen[^"]*\.webp"[^>]*alt="[^"]+"}
    assert html =~ "powered by FreeDOS"
    assert html =~ ~s(href="#{base}/licenses/freedos.txt")
    assert html =~ ~s(href="#{base}/freedos/source/")
  end

  describe "what the window explains" do
    test "tabs for FreeDOS, how it works and first steps, then one per category, each with an icon",
         ctx do
      view = open(ctx.view)

      for tab <-
            ~w(freedos safety first-steps action adventures puzzles desktops editors tools programming) do
        assert has_element?(view, ~s([data-testid="dos-tab-#{tab}"] svg)), tab
      end

      html = render(view)
      assert html =~ "What was DOS?"
      assert html =~ "Why it is safe"
      assert html =~ "WebAssembly"
      assert html =~ "CD .."
    end

    test "a category lists its programs as cards; a card opens the sheet in place, and Back returns",
         ctx do
      view = open(ctx.view)
      assert has_element?(view, ~s([data-testid="dos-card-vitetris"]))

      view |> element(~s([data-testid="dos-card-vitetris"])) |> render_click()
      assert has_element?(view, ~s([data-testid="dos-sheet-vitetris"]))
      refute has_element?(view, ~s([data-testid="dos-card-vitetris"]))
      assert view |> element(~s([data-testid="dos-command"])) |> render() =~ "VITETRIS"
      assert has_element?(view, ~s([data-testid="dos-quit"]))
      assert has_element?(view, ~s([data-testid="dos-category-desktops"]))

      view |> element(~s([data-testid="dos-back"])) |> render_click()
      refute has_element?(view, ~s([data-testid="dos-sheet-vitetris"]))
      assert has_element?(view, ~s([data-testid="dos-card-vitetris"]))
    end

    test "the sheet's Open the PC records a boot too", ctx do
      view = open(ctx.view)
      view |> element(~s([data-testid="dos-card-nethack"])) |> render_click()

      before = boots()

      view
      |> element(~s([data-testid="dos-sheet-nethack"] [data-testid="dos-open-pc"]))
      |> render_click()

      assert boots() == before + 1
    end

    test "the tab chosen is kept across the window's own updates", ctx do
      view = open(ctx.view)
      view |> element(~s([data-testid="dos-tab-editors"])) |> render_click()
      view |> element(~s([data-testid="dos-card-vim"])) |> render_click()

      assert view |> element(~s([data-testid="dos-tab-editors"])) |> render() =~
               ~s(data-state="active")
    end

    test "an unknown program asked for is no sheet", ctx do
      view = open(ctx.view)
      view |> element(~s([data-testid="dos-card-vitetris"])) |> render_click(%{"id" => "no_such"})
      refute render(view) =~ ~s(data-testid="dos-sheet-no_such")
    end
  end

  test "a link of ours opens it (?open=dos), as the site's page links it", ctx do
    {:ok, view, _html} =
      ctx.conn |> chat_conn("Lnk#{uid()}", pre_identified: true) |> live("/?open=dos")

    assert_push_event(view, "window_command", %{action: "open", id: "dos"})
  end

  # On a phone only the window in front shows: a chat brought forward after
  # the program covered it, and the link seemed to do nothing.
  test "a link that opens a program never brings the chat in front of it", ctx do
    {:ok, view, _html} =
      ctx.conn |> chat_conn("Lnk#{uid()}", pre_identified: true) |> live("/?open=radio")

    _ = render(view)
    assert_push_event(view, "window_command", %{action: "open", id: "radio"})
    refute_push_event(view, "window_command", %{action: "focus", id: "chat"})
  end

  # Only the home's address catching up right after arriving keeps the chat
  # behind; a later move from / to a conversation is the reader's, and the
  # chat comes forward.
  test "going from the home to a conversation later brings the chat forward", ctx do
    {:ok, view, _html} = ctx.conn |> chat_conn("Mv#{uid()}", pre_identified: true) |> live("/")
    _ = render(view)
    lobby = :sys.get_state(view.pid).socket.assigns |> Address.chat_path()

    render_patch(view, "/")
    flush_window_commands()
    render_patch(view, lobby)
    assert_push_event(view, "window_command", %{action: "focus", id: "chat"})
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
      refute has_element?(view, ~s([data-testid="dos-window"]))
    end
  end

  defp flush_window_commands do
    receive do
      {_ref, {:push_event, "window_command", _payload}} -> flush_window_commands()
    after
      50 -> :ok
    end
  end
end
