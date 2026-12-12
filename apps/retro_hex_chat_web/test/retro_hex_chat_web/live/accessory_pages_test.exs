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
  alias RetroHexChatWeb.ChatLive.Windows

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
    },
    %{
      path: "/dos",
      key: "dos",
      window: "dos",
      feature: :dos,
      name: "DOS Prompt",
      pictures: ~w(dos.webp dos_games.webp dos_code.webp dos_gem.webp)
    },
    %{
      path: "/reactos",
      key: "reactos",
      window: "reactos",
      feature: :reactos,
      name: "ReactOS",
      pictures:
        ~w(reactos.webp reactos_games.webp reactos_accessories.webp reactos_screensavers.webp)
    },
    %{
      path: "/kolibrios",
      key: "kolibrios",
      window: "kolibrios",
      feature: :kolibrios,
      name: "KolibriOS",
      pictures:
        ~w(kolibrios.webp kolibrios_games.webp kolibrios_demos.webp kolibrios_accessories.webp)
    },
    %{
      path: "/riscos",
      key: "riscos",
      window: "riscos",
      feature: :riscos,
      name: "RISC OS",
      pictures: ~w(riscos.webp riscos_games.webp riscos_accessories.webp)
    },
    %{
      path: "/atarist",
      key: "atarist",
      window: "atarist",
      feature: :atarist,
      name: "Atari ST",
      pictures: ~w(atarist.webp atarist_games.webp atarist_demos.webp)
    },
    %{
      path: "/dsl",
      key: "dsl",
      window: "dsl",
      feature: :dsl,
      name: "Damn Small Linux",
      pictures: ~w(dsl.webp dsl_games.webp dsl_apps.webp)
    },
    %{
      path: "/pdp11",
      key: "pdp11",
      window: "pdp11",
      feature: :pdp11,
      name: "PDP-11",
      pictures: ~w(pdp11.webp pdp11_games.webp pdp11_tools.webp)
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

  defp assigns(view), do: :sys.get_state(view.pid).socket.assigns
end
