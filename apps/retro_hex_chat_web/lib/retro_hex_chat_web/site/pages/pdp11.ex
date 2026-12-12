# ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.Accessory
defmodule RetroHexChatWeb.Site.Pages.Pdp11 do
  @moduledoc """
  The public page of the PDP-11, the desktop's PC that runs Unix V5 and
  2.11BSD in the browser: the page a search for "PDP-11 emulator online" or
  "Unix V5 in the browser" should land on. Built by `Site.Pages.Accessory`;
  this says only what is the PDP-11's.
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
        key: "pdp11",
        feature: :pdp11,
        window: "pdp11",
        path: "/pdp11",
        name: "PDP-11",
        icon: :icon_pdp11,
        description:
          dgettext(
            "landing",
            "Use a PDP-11 online for free: Unix V5 from 1974 and 2.11BSD in your browser, with Adventure, Zork, the C compiler and vi."
          ),
        title: dgettext("landing", "PDP-11 online: Unix V5 and 2.11BSD in your browser"),
        alt: dgettext("landing", "The PDP-11 window on the chat's desktop"),
        help: ~w(ui-pdp11 cmd-pdp11 keyboard-shortcuts),
        intro: &intro/1,
        panes: [
          {"how-it-works", dgettext("landing", "How it works"), :icon_shield, &how_it_works/1},
          {"on-the-pc", dgettext("landing", "What is on the PC"), :icon_pdp11_games,
           &on_the_pc/1},
          {"games", dgettext("landing", "Games"), :icon_pdp11_games, &games/1},
          {"tools", dgettext("landing", "Unix tools"), :icon_pdp11_tools, &tools/1}
        ],
        how: &how/1
      },
      ctx
    )
  end

  embed_templates "pdp11/*"
end
