# ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.ProgramPage
defmodule RetroHexChatWeb.Site.Pages.AsciiArt do
  @moduledoc """
  The public page of ASCII Art, the text art maker of the desktop: the page a
  search for "ASCII art generator" or "text banner" should land on. Its window
  is the program's sheet, the one its "?" opens
  (`ChatLive.Components.ProgramSheetWindow`), built by
  `Site.Pages.ProgramPage`; this says only what is ASCII Art's.
  """
  use RetroHexChatWeb.Site.Page

  alias RetroHexChatWeb.ChatLive.Components.ProgramSheetWindow
  alias RetroHexChatWeb.Site.Pages.ProgramPage

  @impl RetroHexChatWeb.Site.Page
  def load(_params, ctx) do
    ProgramPage.load(
      %{
        key: "ascii_art",
        feature: :ascii_art,
        window: "ascii-art",
        path: "/ascii-art",
        name: dgettext("landing", "ASCII Art"),
        icon: :icon_ascii_art,
        island: ProgramSheetWindow,
        island_assigns: %{program: "ascii-art"},
        description:
          dgettext(
            "landing",
            "Make ASCII art in mIRC colours for free: text banners, pictures and pixel drawings, posted to a chat room as one message."
          ),
        title: dgettext("landing", "Free ASCII art generator: text banners in mIRC colours"),
        alt: dgettext("landing", "The word RETRO as a rainbow banner made of text characters")
      },
      ctx
    )
  end
end
