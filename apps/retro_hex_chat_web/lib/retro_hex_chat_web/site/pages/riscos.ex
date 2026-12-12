# ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.Accessory
defmodule RetroHexChatWeb.Site.Pages.Riscos do
  @moduledoc """
  The public page of the RISC OS PC, the desktop's PC that runs RISC OS 5 —
  the Acorn desktop — on an emulated Risc PC in the browser: the page a search
  for "RISC OS online" or "RISC OS in the browser" should land on. Built by
  `Site.Pages.Accessory`; this says only what is RISC OS's.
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
        key: "riscos",
        feature: :riscos,
        window: "riscos",
        path: "/riscos",
        name: "RISC OS",
        icon: :icon_riscos,
        description:
          dgettext(
            "landing",
            "Use RISC OS online for free: an Acorn Risc PC running RISC OS 5 in your browser, with Draw, Paint, Maestro and its games."
          ),
        title: dgettext("landing", "RISC OS online: the Acorn desktop in your browser"),
        alt: dgettext("landing", "The RISC OS window on the chat's desktop"),
        help: ~w(ui-riscos cmd-riscos keyboard-shortcuts),
        intro: &intro/1,
        panes: [
          {"how-it-works", dgettext("landing", "How it works"), :icon_shield, &how_it_works/1},
          {"on-the-pc", dgettext("landing", "What is on the PC"), :icon_riscos_games,
           &on_the_pc/1},
          {"games", dgettext("landing", "Games"), :icon_riscos_games, &games/1},
          {"accessories", dgettext("landing", "Draw, Paint and Maestro"),
           :icon_riscos_accessories, &accessories/1}
        ],
        how: &how/1
      },
      ctx
    )
  end

  embed_templates "riscos/*"
end
