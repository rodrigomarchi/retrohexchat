# ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.ProgramPage
defmodule RetroHexChatWeb.Site.Pages.Paint do
  @moduledoc """
  The public page of Hex Paint, the pixel drawing program of the desktop: the
  page a search for "pixel art online" or "paint online" should land on. Its
  window is the program's sheet, the one its "?" opens
  (`ChatLive.Components.ProgramSheetWindow`), built by
  `Site.Pages.ProgramPage`; this says only what is Hex Paint's.
  """
  use RetroHexChatWeb.Site.Page

  alias RetroHexChatWeb.ChatLive.Components.ProgramSheetWindow
  alias RetroHexChatWeb.Site.Pages.ProgramPage

  @impl RetroHexChatWeb.Site.Page
  def load(_params, ctx) do
    ProgramPage.load(
      %{
        key: "paint",
        feature: :paint,
        window: "paint",
        path: "/paint",
        name: "Hex Paint",
        icon: :icon_paint,
        island: ProgramSheetWindow,
        island_assigns: %{program: "paint"},
        description:
          dgettext(
            "landing",
            "Draw pixel art in your browser for free, in sixteen retro colours, and post your drawings to a chat room."
          ),
        title: dgettext("landing", "Hex Paint: draw pixel art online and share it in a chat"),
        alt: dgettext("landing", "Hex Paint open on a pixel-art heart over a starry night")
      },
      ctx
    )
  end
end
