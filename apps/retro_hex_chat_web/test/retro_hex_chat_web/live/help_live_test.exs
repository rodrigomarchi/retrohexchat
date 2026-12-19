defmodule RetroHexChatWeb.HelpLiveTest do
  use RetroHexChatWeb.ConnCase, async: true

  import Phoenix.Component, only: [sigil_H: 2]
  import Phoenix.LiveViewTest

  alias RetroHexChat.Chat.HelpTopics
  alias RetroHexChatWeb.Components.UI.Help.HelpViewer
  alias RetroHexChatWeb.HelpLive.ContentIndex
  alias RetroHexChatWeb.HelpLive.HelpHelpers

  @moduletag :liveview

  describe "GET /chat/help (static render)" do
    test "renders help page with all categories", %{conn: conn} do
      {:ok, _view, html} = live(conn, "/chat/help")

      assert html =~ "Help Topics"
      assert html =~ "Getting Started"
      assert html =~ "Chat &amp; Messaging"
      assert html =~ "Users &amp; Identity"
      assert html =~ "Channels"
      assert html =~ "Channel Modes"
      assert html =~ "Moderation"
      assert html =~ "Bots"
      assert html =~ "Automation"
      assert html =~ "Text Formatting"
      assert html =~ "User Interface"
      assert html =~ "Retro Games"
      assert html =~ "P2P Games: Action"
      assert html =~ "Arcade: FPS"
      assert html =~ "Arcade: Adventures"
    end

    test "defaults to welcome topic", %{conn: conn} do
      {:ok, _view, html} = live(conn, "/chat/help")

      assert html =~ "Welcome to RetroHexChat"
      assert html =~ "Quick Start"
    end

    test "has tree-view navigation", %{conn: conn} do
      {:ok, _view, html} = live(conn, "/chat/help")

      assert html =~ "tree-view"
    end
  end

  describe "GET /chat/help/:topic" do
    test "renders specific topic content", %{conn: conn} do
      {:ok, _view, html} = live(conn, "/chat/help/commands-overview")

      assert html =~ "IRC Commands Reference"
      assert html =~ "/join"
      assert html =~ "/quit"
    end

    test "renders language menu links that preserve the current topic", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/chat/help/commands-overview")

      assert has_element?(view, ~s(#help-menubar [data-testid="language-menu-item-pt_BR"]))

      assert has_element?(
               view,
               ~s(#help-menubar [data-testid="language-menu-item-pt_BR"] a[href="/pt-BR/chat/help/commands-overview"])
             )
    end

    test "renders keyboard shortcuts topic", %{conn: conn} do
      {:ok, _view, html} = live(conn, "/chat/help/keyboard-shortcuts")

      assert html =~ "Keyboard Shortcuts"
      assert html =~ "Ctrl+Shift"
    end

    test "a topic that does not exist answers 404", %{conn: conn} do
      assert_error_sent 404, fn -> get(conn, "/chat/help/nonexistent-topic-xyz") end
      assert_error_sent 404, fn -> get(conn, "/pt-BR/chat/help/m2565-phx-GPJXb5rq-KPHwFWB") end
    end

    test "redirects explicit welcome topic to the canonical help root", %{conn: conn} do
      assert {:error, {:redirect, %{to: "/chat/help"}}} = live(conn, "/chat/help/welcome")
    end

    test "redirects localized explicit welcome topic to the localized help root", %{conn: conn} do
      assert {:error, {:redirect, %{to: "/pt-BR/chat/help"}}} =
               live(conn, "/pt-BR/chat/help/welcome")
    end

    test "help root is the canonical URL for the welcome topic", %{conn: conn} do
      conn = get(conn, "/chat/help")
      html = html_response(conn, 200)

      assert html =~ "Welcome to RetroHexChat"
      assert html =~ "Quick Start"
      assert html =~ ~s(<link rel="canonical" href="https://retrohexchat.app/chat/help")
      assert html =~ ~s(<meta property="og:url" content="https://retrohexchat.app/chat/help")
      refute html =~ "https://retrohexchat.app/chat/help/welcome"
    end

    test "shows breadcrumbs for selected topic", %{conn: conn} do
      {:ok, _view, html} = live(conn, "/chat/help/cmd-join")

      assert html =~ "Breadcrumb"
      assert html =~ "Commands"
    end

    test "includes SEO meta tags in static render", %{conn: conn} do
      conn = get(conn, "/chat/help/commands-overview")
      html = html_response(conn, 200)

      assert html =~ ~s(<meta name="description")
      assert html =~ ~s(<meta property="og:title")
      assert html =~ ~s(<link rel="canonical")
    end

    test "static render includes exactly one h1", %{conn: conn} do
      conn = get(conn, "/chat/help/commands-overview")
      document = html_response(conn, 200) |> Floki.parse_document!()
      h1s = Floki.find(document, "h1")

      assert length(h1s) == 1
      assert h1s |> Floki.text() |> String.trim() == "IRC Commands Reference"
    end

    test "uses the desktop's first-paint JavaScript bundle", %{conn: conn} do
      conn = get(conn, "/chat/help/commands-overview")
      html = html_response(conn, 200)

      assert html =~ "/assets/js/desktop.js"
      refute html =~ "/assets/js/retrohex_content.js"
      refute html =~ "/assets/js/app.js"
    end

    test "localized help paths have clean self-referencing canonicals", %{conn: conn} do
      conn = get(conn, "/pt-BR/chat/help/commands-overview")
      html = html_response(conn, 200)

      assert html =~ ~s(lang="pt-BR")

      assert html =~
               ~s(<link rel="canonical" href="https://retrohexchat.app/pt-BR/chat/help/commands-overview")

      assert html =~
               ~s(<meta property="og:url" content="https://retrohexchat.app/pt-BR/chat/help/commands-overview")

      assert html =~
               ~s(rel="alternate" hreflang="x-default" href="https://retrohexchat.app/chat/help/commands-overview")

      refute html =~ "?locale="
    end

    test "topic structured data includes topic breadcrumb", %{conn: conn} do
      conn = get(conn, "/chat/help/commands-overview")
      document = conn |> html_response(200) |> Floki.parse_document!()

      entities =
        document
        |> Floki.find(~s(script[type="application/ld+json"]))
        |> Enum.map(&(&1 |> elem(2) |> hd() |> String.trim() |> Jason.decode!()))

      # A topic is the trail that reaches it and the documentation it is.
      assert Enum.map(entities, & &1["@type"]) == ["BreadcrumbList", "TechArticle"]

      json_ld = Enum.find(entities, &(&1["@type"] == "BreadcrumbList"))
      article = Enum.find(entities, &(&1["@type"] == "TechArticle"))

      assert article["url"] == "https://retrohexchat.app/chat/help/commands-overview"
      assert article["inLanguage"] == "en"
      assert article["headline"] =~ "IRC Commands Reference"

      assert List.last(json_ld["itemListElement"]) == %{
               "@type" => "ListItem",
               "position" => 3,
               "name" => "IRC Commands Reference",
               "item" => "https://retrohexchat.app/chat/help/commands-overview"
             }
    end

    test "a localized topic's breadcrumb walks the localized pages", %{conn: conn} do
      document =
        conn
        |> get("/pt-BR/chat/help/commands-overview")
        |> html_response(200)
        |> Floki.parse_document!()

      trail =
        document
        |> Floki.find(~s(script[type="application/ld+json"]))
        |> Enum.map(&(&1 |> elem(2) |> hd() |> String.trim() |> Jason.decode!()))
        |> Enum.find(&(&1["@type"] == "BreadcrumbList"))
        |> Map.fetch!("itemListElement")

      assert Enum.map(trail, & &1["item"]) == [
               "https://retrohexchat.app/pt-BR",
               "https://retrohexchat.app/pt-BR/chat/help",
               "https://retrohexchat.app/pt-BR/chat/help/commands-overview"
             ]

      assert Enum.map(Enum.take(trail, 2), & &1["name"]) == ["Início", "Ajuda"]
    end

    test "shows content header with icon and title", %{conn: conn} do
      {:ok, _view, html} = live(conn, "/chat/help/cmd-join")

      assert html =~ "/join"
      assert html =~ "Enter a chat channel"
    end
  end

  describe "cross-reference links" do
    test "help_link renders with proper topic URLs", %{conn: conn} do
      {:ok, _view, html} = live(conn, "/chat/help/cmd-ban")

      assert html =~ ~s(href="/chat/help/cmd-kick")
    end

    test "a localized topic links every other topic in its own language", %{conn: conn} do
      # A crawler reaches a language's topics only through these links: one
      # that points at the English path leaves the localized page undiscovered.
      # The language menu names the English version on purpose, with hreflang.
      document =
        conn |> get("/pt-BR/chat/help/cmd-ban") |> html_response(200) |> Floki.parse_document!()

      assert Floki.find(document, ~s(a[href="/pt-BR/chat/help/cmd-kick"])) != []
      assert Floki.find(document, ~s(a[href="/pt-BR/chat/help"])) != []

      english =
        document
        |> Floki.find(~s{a[href^="/chat/help"]:not([hreflang])})
        |> Floki.attribute("href")

      assert english == []
    end
  end

  describe "SEO" do
    test "page has h1 tag with topic title", %{conn: conn} do
      {:ok, _view, html} = live(conn, "/chat/help/commands-overview")

      assert html =~ "<h1"
      assert html =~ "IRC Commands Reference"
    end
  end

  describe "what a search engine reads first" do
    # `get/2`, not `live/2`: the dead render is the page an engine indexes.
    # The welcome topic lives at the help home.
    defp topic_path("welcome"), do: "/chat/help"
    defp topic_path(id), do: "/chat/help/#{id}"

    defp tree_hrefs(html) do
      html
      |> Floki.parse_document!()
      |> Floki.find(~s(nav[aria-label="Help navigation"] a))
      |> Floki.attribute("href")
    end

    test "a topic lists only its own category's topics in the tree", %{conn: conn} do
      hrefs = conn |> get("/chat/help/cmd-ban") |> html_response(200) |> tree_hrefs()

      assert "/chat/help/cmd-kick" in hrefs
      refute "/chat/help/feature-retro-games" in hrefs
      assert length(hrefs) < 40
    end

    test "the help home keeps every topic one step away", %{conn: conn} do
      hrefs = conn |> get("/chat/help") |> html_response(200) |> tree_hrefs()

      assert length(hrefs) == length(HelpTopics.all_topics())
    end

    test "once connected, every page has the whole tree", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/chat/help/cmd-ban")

      assert view |> render() |> tree_hrefs() |> length() == length(HelpTopics.all_topics())
    end

    test "the description opens the topic", %{conn: conn} do
      topic = HelpTopics.get_topic("cmd-autojoin")

      document =
        conn |> get("/chat/help/cmd-autojoin") |> html_response(200) |> Floki.parse_document!()

      assert document
             |> Floki.find(~s([data-testid="help-topic-description"]))
             |> Floki.text()
             |> String.trim() == topic.description
    end

    test "a description that repeats the opening sentence is not shown twice", %{conn: conn} do
      assert ContentIndex.description_repeats_opening?("mode-l")

      html = conn |> get("/chat/help/mode-l") |> html_response(200)

      refute html =~ ~s(data-testid="help-topic-description")
    end

    # The content pane is the viewer's topic (`help_topic/1` around the topic's
    # own content), so every topic is checked on that markup directly; the
    # pages fetched below prove the served page carries the same pane.
    defp see_also_problems(topic, content) do
      headings = content |> Floki.find("h2, h4") |> Enum.count(&(Floki.text(&1) =~ "See Also"))
      linked = content |> Floki.find("a") |> Floki.attribute("href")

      many = if headings > 1, do: ["#{topic.id} shows #{headings} See Also headings"], else: []

      unlinked =
        for related <- Map.get(topic, :see_also, []),
            HelpTopics.get_topic(related),
            topic_path(related) not in linked,
            do: "#{topic.id} lists #{related} as related but never links it"

      many ++ unlinked
    end

    defp content_pane(topic) do
      assigns = %{topic: topic}

      ~H"""
      <HelpViewer.help_topic topic={@topic}>
        <HelpHelpers.render_topic_content id={@topic.id} />
      </HelpViewer.help_topic>
      """
      |> rendered_to_string()
      |> Floki.parse_fragment!()
    end

    test "every topic has one See Also, and it reaches every related topic" do
      problems =
        Enum.flat_map(HelpTopics.all_topics(), &see_also_problems(&1, content_pane(&1)))

      assert problems == []
    end

    test "a served topic's pane is the topic as the viewer draws it", %{conn: conn} do
      for id <- ~w(welcome cmd-ban mode-l feature-arcade-doom-shareware keyboard-shortcuts) do
        topic = HelpTopics.get_topic(id)

        content =
          conn
          |> get(topic_path(id))
          |> html_response(200)
          |> Floki.parse_document!()
          |> Floki.find(~s([data-testid="help-content-pane"]))

        assert see_also_problems(topic, content) == []

        assert content |> Floki.find("a") |> Floki.attribute("href") ==
                 topic |> content_pane() |> Floki.find("a") |> Floki.attribute("href"),
               "#{id} serves links the viewer's topic does not draw"
      end
    end
  end

  describe "windowed help desktop (CHM viewer)" do
    test "renders the viewer as a window of the one desktop, with its CHM chrome", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/chat/help")

      assert has_element?(view, "#chat-desktop [data-testid=document-window-help]")
      assert has_element?(view, "[data-testid=help-content-pane]")
      assert has_element?(view, "[data-testid=help-search-input]")

      # The menus and the breadcrumb belong to the viewer window, not to a strip
      # across the desk: under its own title bar and along its own bottom edge.
      refute render(view) =~ ~s(data-testid="app-header")

      assert has_element?(
               view,
               ~s([data-testid=document-window-help] [data-window-menu] [data-testid=help-menu-bar])
             )

      assert has_element?(
               view,
               ~s([data-testid=document-window-help] [data-window-status] [data-testid=help-status-topic])
             )
    end

    test "search filters topics and links to them", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/chat/help")

      view
      |> form(~s(form[phx-change="help_search"]), %{q: "keyboard"})
      |> render_change()

      assert has_element?(
               view,
               ~s([data-testid=help-search-results] a[href="/chat/help/keyboard-shortcuts"])
             )
    end

    test "an empty search shows a no-results hint", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/chat/help")

      view
      |> form(~s(form[phx-change="help_search"]), %{q: "zzz-no-such-topic-xyz"})
      |> render_change()

      assert has_element?(view, "[data-testid=help-search-empty]")
    end

    test "switching to the Index tab activates it", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/chat/help")

      view |> element("[data-testid=help-tab-index]") |> render_click()

      assert has_element?(view, ~s([data-testid=help-tab-index][aria-selected="true"]))
    end
  end
end
