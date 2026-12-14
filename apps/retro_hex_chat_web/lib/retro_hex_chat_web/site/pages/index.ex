defmodule RetroHexChatWeb.Site.Pages.Index do
  @moduledoc false
  use RetroHexChatWeb.Site.Page

  import RetroHexChatWeb.Components.Diagrams
  import RetroHexChatWeb.Components.UI.Button

  import RetroHexChatWeb.Components.UI.Landing.GameCards,
    only: [arcade_game_links: 1, catalogue_link: 1]

  alias RetroHexChat.Channels.Server
  alias RetroHexChat.Games.Catalog
  alias RetroHexChatWeb.App.Paths
  alias RetroHexChatWeb.Endpoint
  alias RetroHexChatWeb.GameCatalog
  alias RetroHexChatWeb.Icons
  alias RetroHexChatWeb.PublicPages
  alias RetroHexChatWeb.SEO

  @impl RetroHexChatWeb.Site.Page
  def load(_params, _ctx) do
    arcade_count = length(GameCatalog.list(:arcade))

    description =
      dgettext(
        "landing",
        "Run your own chat server with channels, virtual spaces, private P2P calls, channel conferences, bots, and retro games. Open source, self-hosted, and MIT licensed."
      )

    {:ok,
     %{
       active_page: :home,
       sign_up_path: Paths.visitor_sign_in_path(:chat, Paths.chat_path(Server.default_channel())),
       windows: [
         Window.tabbed([
           Window.new(
             "retro-hex-chat-welcome",
             dgettext("landing", "Retro Hex Chat — Welcome"),
             :icon_chat,
             width: 560,
             taskbar_label: dgettext("landing", "Welcome"),
             body: &retro_hex_chat_welcome/1,
             status: [dgettext("landing", "Ready"), dgettext("landing", "v0.1.0")]
           ),
           Window.new("the-problem", dgettext("landing", "The Problem"), :icon_warning,
             width: 560,
             body: &the_problem/1,
             status: [dgettext("landing", "C:\\TRUTH\\")]
           ),
           Window.new("the-solution", dgettext("landing", "The Solution"), :icon_chat,
             width: 620,
             body: &the_solution/1,
             status: [{:check, dgettext("landing", "Ready")}]
           ),
           Window.new(
             "private-p2p-no-media-middleman",
             dgettext("landing", "Private P2P. No media middleman."),
             :icon_p2p,
             width: 680,
             taskbar_label: dgettext("landing", "Private P2P"),
             body: &private_p2p_no_media_middleman/1,
             status: [{:check, dgettext("landing", "Got it")}]
           ),
           Window.new(
             "three-ways-to-be-together",
             dgettext("landing", "Three ways to be together"),
             :icon_channels,
             width: 680,
             taskbar_label: dgettext("landing", "Three ways"),
             body: &three_ways_to_be_together/1,
             status: [{:check, dgettext("landing", "Chat / Space / Conference")}]
           ),
           Window.new("multiplayer-games", dgettext("landing", "Retro Games"), :icon_joystick,
             width: 460,
             body: &multiplayer_games/1,
             assigns: %{
               catalogue_path: PublicPages.localized_path("/games"),
               games:
                 Enum.map(
                   Catalog.base_games(),
                   &%{id: &1.id, name: &1.name, path: Paths.game_page_path(&1.id)}
                 )
             },
             status: [
               {:check,
                dngettext(
                  "landing",
                  "%{count} game",
                  "%{count} games",
                  length(Catalog.base_games()),
                  count: length(Catalog.base_games())
                )}
             ]
           ),
           Window.new("solo-arcade", dgettext("landing", "Arcade"), :icon_game_arcade,
             width: 460,
             body: &solo_arcade/1,
             assigns: %{
               catalogue_path: PublicPages.localized_path("/games"),
               arcade: GameCatalog.cards(:arcade)
             },
             status: [
               {:check,
                dngettext("landing", "%{count} game", "%{count} games", arcade_count,
                  count: arcade_count
                )}
             ]
           )
         ])
       ],
       canonical_path: "/",
       page_title:
         dgettext("landing", "Retro Hex Chat — Self-hosted chat, spaces, calls and games"),
       page_description: description,
       # The application is one entity, so it is described here and nowhere
       # else. The other six landing pages describe themselves instead.
       json_ld: [
         SEO.website_json_ld(),
         SEO.organization_json_ld(),
         SEO.software_application_json_ld(description)
       ]
     }}
  end

  embed_templates "index/*"
end
