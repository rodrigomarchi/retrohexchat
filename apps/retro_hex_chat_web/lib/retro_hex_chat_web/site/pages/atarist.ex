# ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.ProgramPage
defmodule RetroHexChatWeb.Site.Pages.Atarist do
  @moduledoc """
  The public page of the Atari ST, the desktop's machine that runs EmuTOS — a free
  TOS — with free games and demos in the browser: the page a search for "Atari
  ST online" or "Atari ST emulator in the browser" should land on. Its window
  is the Atari ST's own (`ChatLive.Components.AtaristWindow`), built by
  `Site.Pages.ProgramPage`; this says only what is the Atari ST's.
  """
  use RetroHexChatWeb.Site.Page

  alias RetroHexChatWeb.ChatLive.Components.AtaristWindow
  alias RetroHexChatWeb.Site.Pages.ProgramPage

  @impl RetroHexChatWeb.Site.Page
  def load(_params, ctx) do
    ProgramPage.load(
      %{
        key: "atarist",
        feature: :atarist,
        window: "atarist",
        path: "/atarist",
        name: "Atari ST",
        icon: :icon_atarist,
        island: AtaristWindow,
        description:
          dgettext(
            "landing",
            "Use an Atari ST online for free: the free EmuTOS in your browser, with games and demos whose authors let anyone share them."
          ),
        title: dgettext("landing", "Atari ST online: free games and demos in your browser"),
        alt: dgettext("landing", "The Atari ST window on the chat's desktop")
      },
      ctx
    )
  end
end
