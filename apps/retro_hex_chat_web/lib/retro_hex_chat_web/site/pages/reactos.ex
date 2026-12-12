# ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.Accessory
defmodule RetroHexChatWeb.Site.Pages.Reactos do
  @moduledoc """
  The public page of the ReactOS PC, the desktop's PC that runs ReactOS — a
  free system made to run Windows programs — in the browser: the page a
  search for "ReactOS online" or "ReactOS in the browser" should land on.
  Built by `Site.Pages.Accessory`; this says only what is ReactOS's.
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
        key: "reactos",
        feature: :reactos,
        window: "reactos",
        path: "/reactos",
        name: "ReactOS",
        icon: :icon_reactos,
        description:
          dgettext(
            "landing",
            "Use ReactOS online for free: a PC running ReactOS, a free system for Windows programs, in your browser, with Solitaire, Paint, WordPad and screen savers."
          ),
        title: dgettext("landing", "ReactOS online: a free Windows-like PC in your browser"),
        alt: dgettext("landing", "The ReactOS window on the chat's desktop"),
        help: ~w(ui-reactos cmd-reactos keyboard-shortcuts),
        intro: &intro/1,
        panes: [
          {"how-it-works", dgettext("landing", "How it works"), :icon_shield, &how_it_works/1},
          {"on-the-pc", dgettext("landing", "What is on the PC"), :icon_reactos_games,
           &on_the_pc/1},
          {"games", dgettext("landing", "Card games and Minesweeper"), :icon_reactos_games,
           &games/1},
          {"accessories", dgettext("landing", "Paint, WordPad and Notepad"),
           :icon_reactos_accessories, &accessories/1},
          {"screensavers", dgettext("landing", "Screen savers"), :icon_reactos_screensavers,
           &screensavers/1}
        ],
        how: &how/1
      },
      ctx
    )
  end

  embed_templates "reactos/*"
end
