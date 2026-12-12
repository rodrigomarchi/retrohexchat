# ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.Accessory
defmodule RetroHexChatWeb.Site.Pages.Kolibrios do
  @moduledoc """
  The public page of the KolibriOS PC, the desktop's PC that boots KolibriOS —
  a whole graphical system with games, demos and accessories on one floppy —
  in the browser: the page a search for "KolibriOS online" or "KolibriOS in
  the browser" should land on. Built by `Site.Pages.Accessory`; this says only
  what is KolibriOS's.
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
        key: "kolibrios",
        feature: :kolibrios,
        window: "kolibrios",
        path: "/kolibrios",
        name: "KolibriOS",
        icon: :icon_kolibrios,
        description:
          dgettext(
            "landing",
            "Use KolibriOS online for free: a PC booting KolibriOS, a whole desktop system on one floppy, in your browser, with Tetris, demos, a paint program and a text editor."
          ),
        title:
          dgettext("landing", "KolibriOS online: a whole system on one floppy, in your browser"),
        alt: dgettext("landing", "The KolibriOS window on the chat's desktop"),
        help: ~w(ui-kolibrios cmd-kolibrios keyboard-shortcuts),
        intro: &intro/1,
        panes: [
          {"how-it-works", dgettext("landing", "How it works"), :icon_shield, &how_it_works/1},
          {"on-the-pc", dgettext("landing", "What is on the PC"), :icon_kolibrios_games,
           &on_the_pc/1},
          {"games", dgettext("landing", "Games"), :icon_kolibrios_games, &games/1},
          {"demos", dgettext("landing", "Demos in 2D and 3D"), :icon_kolibrios_demos, &demos/1},
          {"accessories", dgettext("landing", "Accessories"), :icon_kolibrios_accessories,
           &accessories/1}
        ],
        how: &how/1
      },
      ctx
    )
  end

  embed_templates "kolibrios/*"
end
