# ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.ProgramPage
defmodule RetroHexChatWeb.Site.Pages.Dos do
  @moduledoc """
  The public page of the DOS Prompt, the PC of the desktop that boots
  FreeDOS in the browser: the page a search for "DOS online" or "FreeDOS in
  the browser" should land on. Its window is the DOS Prompt's own
  (`ChatLive.Components.DosWindow`), built by `Site.Pages.ProgramPage`; this says only
  what is the DOS Prompt's.
  """
  use RetroHexChatWeb.Site.Page

  alias RetroHexChatWeb.ChatLive.Components.DosWindow
  alias RetroHexChatWeb.Site.Pages.ProgramPage

  @impl RetroHexChatWeb.Site.Page
  def load(_params, ctx) do
    ProgramPage.load(
      %{
        key: "dos",
        feature: :dos,
        window: "dos",
        path: "/dos",
        name: dgettext("landing", "DOS Prompt"),
        icon: :icon_dos,
        island: DosWindow,
        description:
          dgettext(
            "landing",
            "Use DOS online for free: a PC that boots FreeDOS in your browser, with DOS games, OpenGEM and Free Pascal, C and BASIC to program in."
          ),
        title: dgettext("landing", "DOS Prompt: FreeDOS online, in your browser"),
        alt: dgettext("landing", "The DOS Prompt at C:\\> on the chat's desktop")
      },
      ctx
    )
  end
end
