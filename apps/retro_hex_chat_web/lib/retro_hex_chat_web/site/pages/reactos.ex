# ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.ProgramPage
defmodule RetroHexChatWeb.Site.Pages.Reactos do
  @moduledoc """
  The public page of the ReactOS PC, the desktop's PC that runs ReactOS — a
  free system made to run Windows programs — in the browser: the page a search
  for "ReactOS online" or "ReactOS in the browser" should land on. Its window
  is the PC's own (`ChatLive.Components.ReactosWindow`), built by
  `Site.Pages.ProgramPage`; this says only what is ReactOS's.
  """
  use RetroHexChatWeb.Site.Page

  alias RetroHexChatWeb.ChatLive.Components.ReactosWindow
  alias RetroHexChatWeb.Site.Pages.ProgramPage

  @impl RetroHexChatWeb.Site.Page
  def load(_params, ctx) do
    ProgramPage.load(
      %{
        key: "reactos",
        feature: :reactos,
        window: "reactos",
        path: "/reactos",
        name: "ReactOS",
        icon: :icon_reactos,
        island: ReactosWindow,
        description:
          dgettext(
            "landing",
            "Use ReactOS online for free: a PC running ReactOS, a free system for Windows programs, in your browser, with Solitaire, Paint, WordPad and screen savers."
          ),
        title: dgettext("landing", "ReactOS online: a free Windows-like PC in your browser"),
        alt: dgettext("landing", "The ReactOS window on the chat's desktop")
      },
      ctx
    )
  end
end
