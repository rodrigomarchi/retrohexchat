# ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.Accessory
defmodule RetroHexChatWeb.Site.Pages.Dsl do
  @moduledoc """
  The public page of the DSL PC, the desktop's PC that runs Damn Small Linux
  in the browser: the page a search for "Damn Small Linux online" or "DSL in
  the browser" should land on. Built by `Site.Pages.Accessory`; this says
  only what is DSL's.
  """
  use RetroHexChatWeb.Site.Page

  import RetroHexChatWeb.Components.UI.Button

  # ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.Accessory
  import RetroHexChatWeb.Components.UI.Inset

  # ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.Accessory
  import RetroHexChatWeb.Components.UI.Landing.Screenshot

  # ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.Accessory
  alias RetroHexChatWeb.Icons

  # ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.Accessory
  alias RetroHexChatWeb.Site.Pages.Accessory

  @impl RetroHexChatWeb.Site.Page
  def load(_params, ctx) do
    Accessory.load(
      %{
        key: "dsl",
        feature: :dsl,
        window: "dsl",
        path: "/dsl",
        name: "Damn Small Linux",
        icon: :icon_dsl,
        description:
          dgettext(
            "landing",
            "Use Damn Small Linux online for free: a whole Linux desktop from a 50 MB CD, in your browser, with its games and programs."
          ),
        title:
          dgettext("landing", "Damn Small Linux online: a whole Linux desktop in your browser"),
        alt: dgettext("landing", "The DSL window on the chat's desktop"),
        help: ~w(ui-dsl cmd-dsl keyboard-shortcuts),
        intro: &intro/1,
        panes: [
          {"how-it-works", dgettext("landing", "How it works"), :icon_shield, &how_it_works/1},
          {"on-the-pc", dgettext("landing", "What is on the PC"), :icon_dsl_games, &on_the_pc/1},
          {"games", dgettext("landing", "Games"), :icon_dsl_games, &games/1},
          {"programs", dgettext("landing", "Programs"), :icon_dsl_apps, &programs/1}
        ],
        how: &how/1
      },
      ctx
    )
  end

  embed_templates "dsl/*"
end
