# ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.ProgramPage
defmodule RetroHexChatWeb.Site.Pages.Riscos do
  @moduledoc """
  The public page of the RISC OS PC, the desktop's PC that runs RISC OS 5 —
  the Acorn desktop — on an emulated Risc PC in the browser: the page a search
  for "RISC OS online" or "RISC OS in the browser" should land on. Its window
  is the PC's own (`ChatLive.Components.RiscosWindow`), built by
  `Site.Pages.ProgramPage`; this says only what is RISC OS's.
  """
  use RetroHexChatWeb.Site.Page

  alias RetroHexChatWeb.ChatLive.Components.RiscosWindow
  alias RetroHexChatWeb.Site.Pages.ProgramPage

  @impl RetroHexChatWeb.Site.Page
  def load(_params, ctx) do
    ProgramPage.load(
      %{
        key: "riscos",
        feature: :riscos,
        window: "riscos",
        path: "/riscos",
        name: "RISC OS",
        icon: :icon_riscos,
        island: RiscosWindow,
        description:
          dgettext(
            "landing",
            "Use RISC OS online for free: an Acorn Risc PC running RISC OS 5 in your browser, with Draw, Paint, Maestro and its games."
          ),
        title: dgettext("landing", "RISC OS online: the Acorn desktop in your browser"),
        alt: dgettext("landing", "The RISC OS window on the chat's desktop")
      },
      ctx
    )
  end
end
