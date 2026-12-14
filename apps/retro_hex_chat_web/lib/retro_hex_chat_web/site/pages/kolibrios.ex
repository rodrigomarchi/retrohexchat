# ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.ProgramPage
defmodule RetroHexChatWeb.Site.Pages.Kolibrios do
  @moduledoc """
  The public page of the KolibriOS PC, the desktop's PC that boots KolibriOS —
  a whole graphical system with games, demos and accessories on one floppy —
  in the browser: the page a search for "KolibriOS online" or "KolibriOS in
  the browser" should land on. Its window is the PC's own
  (`ChatLive.Components.KolibriosWindow`), built by `Site.Pages.ProgramPage`; this says
  only what is KolibriOS's.
  """
  use RetroHexChatWeb.Site.Page

  alias RetroHexChatWeb.ChatLive.Components.KolibriosWindow
  alias RetroHexChatWeb.Site.Pages.ProgramPage

  @impl RetroHexChatWeb.Site.Page
  def load(_params, ctx) do
    ProgramPage.load(
      %{
        key: "kolibrios",
        feature: :kolibrios,
        window: "kolibrios",
        path: "/kolibrios",
        name: "KolibriOS",
        icon: :icon_kolibrios,
        island: KolibriosWindow,
        description:
          dgettext(
            "landing",
            "Use KolibriOS online for free: a PC booting KolibriOS, a whole desktop system on one floppy, in your browser, with Tetris, demos, a paint program and a text editor."
          ),
        title:
          dgettext("landing", "KolibriOS online: a whole system on one floppy, in your browser"),
        alt: dgettext("landing", "The KolibriOS window on the chat's desktop")
      },
      ctx
    )
  end
end
