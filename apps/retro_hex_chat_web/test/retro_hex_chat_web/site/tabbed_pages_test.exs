defmodule RetroHexChatWeb.Site.TabbedPagesTest do
  @moduledoc """
  The pages of the site with no program window behind them are one window
  with a tab per section (`Site.Window.tabbed/2`): the window a reader meets
  over the chat, the page's one `h1` on the tab it opens on, and every section
  in the HTML a search engine reads. The first tab lists the others, each a
  button that opens its tab.
  """
  use RetroHexChatWeb.ConnCase, async: true

  @moduletag :liveview

  # Each page and the sections it declares, the tab it opens on first.
  @pages [
    {"/", ~w(retro-hex-chat-welcome the-problem the-solution private-p2p-no-media-middleman
             three-ways-to-be-together multiplayer-games solo-arcade)},
    {"/features",
     ~w(intro real-time-chat channels virtual-spaces channel-conferences private-p2p-calls-files
        multiplayer-games solo-arcade bots administration built-in-help irc-commands)},
    {"/games", ~w(intro arcade multiplayer)},
    {"/mirc-commands",
     ~w(intro parity-talking parity-channels parity-operators parity-services parity-automation
        parity-elsewhere read-next)},
    {"/irc-chat", ~w(intro rooms who-runs keep-your-nickname questions read-next)},
    {"/mirc-online", ~w(intro the-window carries-over not-mirc questions read-next)},
    {"/community", ~w(intro open-source support-the-project tech-stack)},
    {"/install", ~w(intro why requirements steps settings upkeep other-ways troubleshooting)},
    {"/faq", ~w(intro getting-started technical-community)},
    {"/spaces", ~w(intro places creator help)}
  ]

  defp document(conn, path),
    do: conn |> get(path) |> html_response(200) |> Floki.parse_document!()

  for {path, sections} <- @pages, prefix <- ["", "/pt-BR"] do
    @path prefix <> if(path == "/" and prefix != "", do: "", else: path)
    @sections sections

    test "#{@path} is one window, a tab per section, its h1 on the first", %{conn: conn} do
      document = document(conn, @path)

      assert ["site-window-page"] ==
               document
               |> Floki.find("[data-window-group]")
               |> Enum.flat_map(&Floki.attribute(&1, "data-testid"))

      assert Enum.map(@sections, &"site-tab-#{&1}") ==
               document
               |> Floki.find(~s(button[data-testid^="site-tab-"]))
               |> Enum.flat_map(&Floki.attribute(&1, "data-testid"))

      for section <- @sections do
        assert [panel] = Floki.find(document, ~s([data-testid="site-tab-panel-#{section}"]))
        assert Floki.text(panel) |> String.trim() != ""
      end

      assert [_h1] = Floki.find(document, "h1")
      [first | _rest] = @sections
      assert [_h1] = Floki.find(document, ~s([data-testid="site-tab-panel-#{first}"] h1))
    end

    test "#{@path} lists its other tabs under the intro, a button each", %{conn: conn} do
      [first | rest] = @sections

      assert Enum.map(rest, &"site-tabs-contents-#{&1}") ==
               conn
               |> document(@path)
               |> Floki.find(
                 ~s([data-testid="site-tab-panel-#{first}"] [data-testid="site-tabs-contents"] button)
               )
               |> Enum.flat_map(&Floki.attribute(&1, "data-testid"))
    end
  end
end
