# ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.ProgramPage
defmodule RetroHexChatWeb.Site.Pages.Pdp11 do
  @moduledoc """
  The public page of the PDP-11, the desktop's machine that runs Unix V5 and
  2.11BSD in the browser: the page a search for "PDP-11 emulator online" or
  "Unix V5 in the browser" should land on. Its window is the PDP-11's own
  (`ChatLive.Components.Pdp11Window`), built by `Site.Pages.ProgramPage`; this says
  only what is the PDP-11's.
  """
  use RetroHexChatWeb.Site.Page

  alias RetroHexChatWeb.ChatLive.Components.Pdp11Window
  alias RetroHexChatWeb.Site.Pages.ProgramPage

  @impl RetroHexChatWeb.Site.Page
  def load(_params, ctx) do
    ProgramPage.load(
      %{
        key: "pdp11",
        feature: :pdp11,
        window: "pdp11",
        path: "/pdp11",
        name: "PDP-11",
        icon: :icon_pdp11,
        island: Pdp11Window,
        description:
          dgettext(
            "landing",
            "Use a PDP-11 online for free: Unix V5 from 1974 and 2.11BSD in your browser, with Adventure, Zork, the C compiler and vi."
          ),
        title: dgettext("landing", "PDP-11 online: Unix V5 and 2.11BSD in your browser"),
        alt: dgettext("landing", "The PDP-11 window on the chat's desktop")
      },
      ctx
    )
  end
end
