defmodule RetroHexChatWeb.AccessoryPagesTest do
  @moduledoc """
  The public pages of Hex Paint, ASCII Art and Hex Radio: each program shown in the
  pictures the capture took, described to a search engine as the web
  application it is, and a way in — straight to the program for a member,
  through an account for a visitor.

  The generic landing checks — one h1, the taskbar, a unique title and
  description — run over all of them from `Site.PagesTest`; what is asserted here is
  what is particular to them.
  """
  use RetroHexChatWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  @moduletag :liveview

  alias RetroHexChat.DataCase
  alias RetroHexChatWeb.App.Paths
  alias RetroHexChatWeb.ChatLive.Components.ProgramSheetWindow
  alias RetroHexChatWeb.ChatLive.Windows
  alias RetroHexChatWeb.Components.UI.AtaristCatalog
  alias RetroHexChatWeb.Components.UI.DosCatalog
  alias RetroHexChatWeb.Components.UI.DslCatalog
  alias RetroHexChatWeb.Components.UI.KolibriosCatalog
  alias RetroHexChatWeb.Components.UI.Pdp11Catalog
  alias RetroHexChatWeb.Components.UI.ReactosCatalog
  alias RetroHexChatWeb.Components.UI.RiscosCatalog
  alias RetroHexChatWeb.Site.Pages.Accessory

  @pages [
    %{
      path: "/paint",
      key: "paint",
      window: "paint",
      feature: :paint,
      name: "Hex Paint",
      pictures: ~w(paint.webp in_chat.webp)
    },
    %{
      path: "/ascii-art",
      key: "ascii_art",
      window: "ascii-art",
      feature: :ascii_art,
      name: "ASCII Art",
      pictures: ~w(ascii_art.webp in_chat.webp)
    },
    %{
      path: "/radio",
      key: "radio",
      window: "radio",
      feature: :radio,
      name: "Hex Radio",
      pictures: ~w(radio.webp radio_equalizer.webp)
    }
  ]

  defp document(conn, path),
    do: conn |> get(path) |> html_response(200) |> Floki.parse_document!()

  for page <- @pages do
    @page page

    test "#{@page.path} shows the program in the capture's pictures, each with its size and words",
         %{conn: conn} do
      images =
        conn
        |> document(@page.path)
        |> Floki.find("img")
        |> Enum.filter(&(Floki.attribute(&1, "src") |> List.first("") =~ "/images/tools/"))

      sources =
        images
        |> Enum.flat_map(&Floki.attribute(&1, "src"))
        |> Enum.map(&(&1 |> Path.basename() |> String.replace(~r/-[0-9a-f]{32}/, "")))
        |> Enum.uniq()
        |> Enum.sort()

      assert sources == Enum.sort(@page.pictures)

      for image <- images do
        assert [_width] = Floki.attribute(image, "width")
        assert [alt] = Floki.attribute(image, "alt")
        assert alt != ""
      end
    end

    test "#{@page.path} is described as a web application and shared with its own card",
         %{conn: conn} do
      document = document(conn, @page.path)

      json_ld =
        document
        |> Floki.find(~s(script[type="application/ld+json"]))
        |> Enum.map(&(&1 |> Floki.children() |> Enum.join() |> Jason.decode!()))

      assert %{"name" => name, "url" => url} =
               Enum.find(json_ld, &(&1["@type"] == "WebApplication"))

      assert name == @page.name
      assert url =~ @page.path

      assert document
             |> Floki.find(~s(meta[property="og:image"]))
             |> Floki.attribute("content")
             |> List.first() =~ "/images/tools/og/#{@page.key}"
    end

    test "#{@page.path} asks a visitor for an account, then opens the program", %{conn: conn} do
      {:ok, view, _html} = live(conn, @page.path)

      assert view
             |> element(~s([data-testid="#{String.replace(@page.key, "_", "-")}-open"]))
             |> render() =~
               Paths.visitor_sign_in_path(@page.feature, Paths.chat_window_path(@page.window))
               |> Phoenix.HTML.html_escape()
               |> Phoenix.HTML.safe_to_string()
    end

    test "#{@page.path} opens the program on the desktop for a member", %{conn: conn} do
      # The member's desktop joins the lobby as it mounts.
      DataCase.keep_lobby_open()
      {:ok, view, _html} = conn |> chat_conn("acc#{uid()}") |> live(@page.path)

      view
      |> element(~s([data-testid="#{String.replace(@page.key, "_", "-")}-open"]))
      |> render_click()

      assert_patch(view, Paths.chat_window_path(@page.window))
      window = @page.window
      assert_push_event(view, "window_command", %{action: "open", id: ^window})
      if Windows.managed?(window), do: assert(window in assigns(view).open_windows)
    end
  end

  # A PC's page is the PC's own window, in front of the chat (`Site.Pages.ProgramPage`).
  @pcs [
    %{
      key: "dos",
      name: "DOS Prompt",
      heading: "DOS online: a FreeDOS PC in your browser",
      catalog: &DosCatalog.dos_catalog/1,
      sheets: RetroHexChatWeb.Dos.Sheets,
      tab: "freedos",
      features: [puzzles: "dos_games", programming: "dos_code", desktops: "dos_gem"]
    },
    %{
      key: "reactos",
      name: "ReactOS",
      heading: "ReactOS online: a free Windows-like system in your browser",
      catalog: &ReactosCatalog.reactos_catalog/1,
      sheets: RetroHexChatWeb.Reactos.Sheets,
      tab: "reactos",
      features: [
        games: "reactos_games",
        accessories: "reactos_accessories",
        screensavers: "reactos_screensavers"
      ]
    },
    %{
      key: "kolibrios",
      name: "KolibriOS",
      heading: "KolibriOS online: a whole system on one floppy, in your browser",
      catalog: &KolibriosCatalog.kolibrios_catalog/1,
      sheets: RetroHexChatWeb.Kolibrios.Sheets,
      tab: "kolibrios",
      features: [
        accessories: "kolibrios_accessories",
        demos: "kolibrios_demos",
        games: "kolibrios_games"
      ]
    },
    %{
      key: "riscos",
      name: "RISC OS",
      heading: "RISC OS online: the Acorn desktop in your browser",
      catalog: &RiscosCatalog.riscos_catalog/1,
      sheets: RetroHexChatWeb.Riscos.Sheets,
      tab: "riscos",
      features: [accessories: "riscos_accessories", games: "riscos_games"]
    },
    %{
      key: "atarist",
      name: "Atari ST",
      heading: "Atari ST online: free games and demos in your browser",
      catalog: &AtaristCatalog.atarist_catalog/1,
      sheets: RetroHexChatWeb.Atarist.Sheets,
      tab: "atarist",
      features: [demos: "atarist_demos", games: "atarist_games"]
    },
    %{
      key: "dsl",
      name: "Damn Small Linux",
      heading: "Damn Small Linux online: a whole Linux desktop in your browser",
      catalog: &DslCatalog.dsl_catalog/1,
      sheets: RetroHexChatWeb.Dsl.Sheets,
      tab: "dsl",
      features: [games: "dsl_games", apps: "dsl_apps"]
    },
    %{
      key: "pdp11",
      name: "PDP-11",
      heading: "PDP-11 online: Unix V5 and 2.11BSD in your browser",
      catalog: &Pdp11Catalog.pdp11_catalog/1,
      sheets: RetroHexChatWeb.Pdp11.Sheets,
      tab: "pdp11",
      features: [games: "pdp11_games", tools: "pdp11_tools"]
    }
  ]

  for pc <- @pcs do
    @pc pc

    describe "/#{@pc.key}, the PC's own window" do
      test "is one window, the PC's window, in front of the chat", %{conn: conn} do
        document = document(conn, "/#{@pc.key}")

        assert [_group] = Floki.find(document, ~s([data-testid="site-windows"]))

        assert ["site-window-#{@pc.key}"] ==
                 document
                 |> Floki.find(~s([data-window-group]))
                 |> Enum.flat_map(&Floki.attribute(&1, "data-testid"))

        assert [_catalog] =
                 Floki.find(document, ~s(#site-#{@pc.key} [data-testid="#{@pc.key}-catalog"]))
      end

      test "its first heading is the page's h1, the window in the chat keeps an h2",
           %{conn: conn} do
        document = document(conn, "/#{@pc.key}")

        assert [h1] = Floki.find(document, "h1")
        assert Floki.attribute(h1, "id") == ["#{@pc.key}-heading"]
        assert Floki.text(h1) =~ @pc.heading

        html =
          render_component(@pc.catalog, %{
            id: "#{@pc.key}-sheet",
            categories: @pc.sheets.categories(),
            tab: @pc.tab,
            screen: Accessory.picture("#{@pc.key}_screen"),
            target: nil,
            open_path: "/play/#{@pc.key}",
            licences_url: "/licences",
            source_url: "/source"
          })

        assert html =~ "<h2"
        refute html =~ "<h1"
        refute html =~ ~s(id="#{@pc.key}-heading")
        refute html =~ "fetchpriority"
      end

      test "fetches the PC's screen first, the page's largest picture", %{conn: conn} do
        assert [screen] =
                 conn
                 |> document("/#{@pc.key}")
                 |> Floki.find(~s([data-testid="#{@pc.key}-sheet-screen"]))

        assert Floki.attribute(screen, "fetchpriority") == ["high"]
      end

      test "links the PC's help topics, in the reader's language", %{conn: conn} do
        for prefix <- ["", "/pt-BR"] do
          links =
            conn
            |> document("#{prefix}/#{@pc.key}")
            |> Floki.find(~s(#site-#{@pc.key} [data-testid="pc-help"] a))
            |> Enum.flat_map(&Floki.attribute(&1, "href"))

          assert length(links) == 3
          assert Enum.all?(links, &String.starts_with?(&1, "#{prefix}/chat/help/"))
          assert "#{prefix}/chat/help/keyboard-shortcuts" in links
        end
      end

      test "opens each category's picture at the top of its tab", %{conn: conn} do
        document = document(conn, "/#{@pc.key}")

        for {category, picture} <- @pc.features do
          assert [img] =
                   Floki.find(document, ~s([data-testid="#{@pc.key}-feature-#{category}"] img))

          assert [src] = Floki.attribute(img, "src")
          assert src =~ "/images/tools/#{picture}"
          assert [alt] = Floki.attribute(img, "alt")
          assert alt != ""
        end

        featured = Keyword.keys(@pc.features)

        for {category, _programs} <- @pc.sheets.categories(), category not in featured do
          assert Floki.find(document, ~s([data-testid="#{@pc.key}-feature-#{category}"])) == []
        end
      end

      test "is described as a web application and shared with its own card", %{conn: conn} do
        document = document(conn, "/#{@pc.key}")

        json_ld =
          document
          |> Floki.find(~s(script[type="application/ld+json"]))
          |> Enum.map(&(&1 |> Floki.children() |> Enum.join() |> Jason.decode!()))

        assert %{"name" => name, "url" => url} =
                 Enum.find(json_ld, &(&1["@type"] == "WebApplication"))

        assert name == @pc.name
        assert url =~ "/#{@pc.key}"

        assert document
               |> Floki.find(~s(meta[property="og:image"]))
               |> Floki.attribute("content")
               |> List.first() =~ "/images/tools/og/#{@pc.key}"
      end

      test "asks a visitor for an account in the sign-in window, in this tab", %{conn: conn} do
        {:ok, view, _html} = live(conn, "/#{@pc.key}")

        feature = String.to_existing_atom(@pc.key)
        sign_in = Paths.visitor_sign_in_path(feature, Paths.chat_window_path(@pc.key))
        button = element(view, ~s(#site-#{@pc.key} [data-testid="#{@pc.key}-open-pc"]))
        html = render(button)

        assert html =~ sign_in |> Phoenix.HTML.html_escape() |> Phoenix.HTML.safe_to_string()
        refute html =~ ~s(target="_blank")

        render_click(button)
        assert_patch(view, sign_in)
      end

      test "lets a visitor open a program's sheet", %{conn: conn} do
        {:ok, view, _html} = live(conn, "/#{@pc.key}")
        [{_category, [program | _rest]} | _more] = @pc.sheets.categories()

        view
        |> element(~s(#site-#{@pc.key} [data-testid="#{@pc.key}-card-#{program.id}"]))
        |> render_click()

        assert has_element?(
                 view,
                 ~s(#site-#{@pc.key} [data-testid="#{@pc.key}-sheet-#{program.id}"])
               )
      end

      test "opens the PC in a tab of its own for a member", %{conn: conn} do
        DataCase.keep_lobby_open()
        {:ok, view, _html} = conn |> chat_conn("acc#{uid()}") |> live("/#{@pc.key}")

        html =
          view |> element(~s(#site-#{@pc.key} [data-testid="#{@pc.key}-open-pc"])) |> render()

        assert html =~ ~s(href="/play/#{@pc.key}")
        assert html =~ ~s(target="_blank")
      end
    end
  end

  # Hex Paint's, ASCII Art's and Hex Radio's pages are the sheet their "?"
  # opens in the chat (`Site.Pages.ProgramPage`).
  @programs [
    %{path: "/paint", window: "paint", key: "paint", help: 4},
    %{path: "/ascii-art", window: "ascii-art", key: "ascii_art", help: 4},
    %{path: "/radio", window: "radio", key: "radio", help: 3}
  ]

  for program <- @programs do
    @program program

    describe "#{@program.path}, the program's sheet" do
      test "is one window, the sheet, its h1 on the first tab", %{conn: conn} do
        document = document(conn, @program.path)
        prefix = @program.window

        assert ["site-window-#{@program.key}"] ==
                 document
                 |> Floki.find("[data-window-group]")
                 |> Enum.flat_map(&Floki.attribute(&1, "data-testid"))

        assert [_sheet] = Floki.find(document, ~s([data-testid="#{prefix}-sheet"]))
        assert [h1] = Floki.find(document, "h1")
        assert Floki.attribute(h1, "id") == ["#{prefix}-heading"]

        assert [main] = Floki.find(document, ~s([data-testid="#{prefix}-about"] img))
        assert Floki.attribute(main, "fetchpriority") == ["high"]
      end

      test "links its help topics, in the reader's language", %{conn: conn} do
        for prefix <- ["", "/pt-BR"] do
          links =
            conn
            |> document(prefix <> @program.path)
            |> Floki.find(~s([data-testid="pc-help"] a))
            |> Enum.flat_map(&Floki.attribute(&1, "href"))

          assert length(links) == @program.help
          assert Enum.all?(links, &String.starts_with?(&1, "#{prefix}/chat/help/"))
        end
      end

      test "the chat's sheet heads its first tab with an h2, fetches nothing first" do
        html =
          render_component(ProgramSheetWindow,
            id: "#{@program.window}-about-sheet",
            program: @program.window
          )

        assert html =~ "<h2"
        refute html =~ "<h1"
        refute html =~ "fetchpriority"
      end

      test "asks a visitor for an account in the sign-in window, in this tab", %{conn: conn} do
        {:ok, view, _html} = live(conn, @program.path)

        feature = String.to_existing_atom(@program.key)
        sign_in = Paths.visitor_sign_in_path(feature, Paths.chat_window_path(@program.window))
        html = view |> element(~s([data-testid="#{@program.window}-open"])) |> render()

        assert html =~ sign_in |> Phoenix.HTML.html_escape() |> Phoenix.HTML.safe_to_string()
        refute html =~ ~s(target="_blank")
      end

      test "the program's About opens the sheet in the chat for a member", %{conn: conn} do
        DataCase.keep_lobby_open()
        {:ok, view, _html} = conn |> chat_conn("acc#{uid()}") |> live("/")

        render_hook(view, "open_program_sheet", %{"program" => @program.window})

        assert "#{@program.window}-about" in assigns(view).open_windows
        assert has_element?(view, ~s([data-testid="#{@program.window}-about-window"]))

        assert has_element?(
                 view,
                 ~s([data-testid="#{@program.window}-about-window"] [data-testid="#{@program.window}-sheet"])
               )
      end
    end
  end

  test "no About opens for a program with no sheet", %{conn: conn} do
    DataCase.keep_lobby_open()
    {:ok, view, _html} = conn |> chat_conn("acc#{uid()}") |> live("/")

    render_hook(view, "open_program_sheet", %{"program" => "admin-console"})
    refute "admin-console-about" in assigns(view).open_windows
    refute "admin-console" in assigns(view).open_windows
  end

  defp assigns(view), do: :sys.get_state(view.pid).socket.assigns
end
