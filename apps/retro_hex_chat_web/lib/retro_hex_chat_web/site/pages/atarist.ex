# ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.Accessory
defmodule RetroHexChatWeb.Site.Pages.Atarist do
  @moduledoc """
  The public page of the Atari ST, the desktop's PC that runs EmuTOS — a free
  TOS — with free games and demos in the browser: the page a search for
  "Atari ST online" or "Atari ST emulator in the browser" should land on.
  Built by `Site.Pages.Accessory`; this says only what is the Atari ST's.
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
        key: "atarist",
        feature: :atarist,
        window: "atarist",
        path: "/atarist",
        name: "Atari ST",
        icon: :icon_atarist,
        description:
          dgettext(
            "landing",
            "Use an Atari ST online for free: the free EmuTOS in your browser, with games and demos whose authors let anyone share them."
          ),
        title: dgettext("landing", "Atari ST online: free games and demos in your browser"),
        alt: dgettext("landing", "The Atari ST window on the chat's desktop"),
        help: ~w(ui-atarist cmd-atarist keyboard-shortcuts),
        intro: &intro/1,
        panes: [
          {"how-it-works", dgettext("landing", "How it works"), :icon_shield, &how_it_works/1},
          {"on-the-pc", dgettext("landing", "What is on the PC"), :icon_atarist_games,
           &on_the_pc/1},
          {"games", dgettext("landing", "Games"), :icon_atarist_games, &games/1},
          {"demos", dgettext("landing", "Demos"), :icon_atarist_demos, &demos/1}
        ],
        how: &how/1
      },
      ctx
    )
  end

  embed_templates "atarist/*"
end
