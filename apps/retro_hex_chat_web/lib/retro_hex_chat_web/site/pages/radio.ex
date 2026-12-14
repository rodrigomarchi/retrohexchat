# ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.ProgramPage
defmodule RetroHexChatWeb.Site.Pages.Radio do
  @moduledoc """
  The public page of Hex Radio, the internet radio player of the desktop: the
  page a search for "online radio" or "internet radio player" should land on.
  Its window is the program's sheet, the one its "?" opens
  (`ChatLive.Components.ProgramSheetWindow`), built by
  `Site.Pages.ProgramPage`; this says only what is Hex Radio's.
  """
  use RetroHexChatWeb.Site.Page

  alias RetroHexChatWeb.ChatLive.Components.ProgramSheetWindow
  alias RetroHexChatWeb.Site.Pages.ProgramPage

  @impl RetroHexChatWeb.Site.Page
  def load(_params, ctx) do
    ProgramPage.load(
      %{
        key: "radio",
        feature: :radio,
        window: "radio",
        path: "/radio",
        name: "Hex Radio",
        icon: :icon_radio,
        island: ProgramSheetWindow,
        island_assigns: %{program: "radio"},
        description:
          dgettext(
            "landing",
            "Listen to internet radio for free in a retro player: thousands of stations from around the world, a spectrum and an equalizer."
          ),
        title:
          dgettext("landing", "Hex Radio: listen to internet radio online in a retro player"),
        alt:
          dgettext("landing", "Hex Radio playing a chiptune station, its spectrum lit in green")
      },
      ctx
    )
  end
end
