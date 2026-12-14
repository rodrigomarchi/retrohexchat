# ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.ProgramPage
defmodule RetroHexChatWeb.Site.Pages.Dsl do
  @moduledoc """
  The public page of the DSL PC, the desktop's PC that runs Damn Small Linux
  in the browser: the page a search for "Damn Small Linux online" or "DSL in
  the browser" should land on. Its window is the PC's own
  (`ChatLive.Components.DslWindow`), built by `Site.Pages.ProgramPage`; this says only
  what is DSL's.
  """
  use RetroHexChatWeb.Site.Page

  alias RetroHexChatWeb.ChatLive.Components.DslWindow
  alias RetroHexChatWeb.Site.Pages.ProgramPage

  @impl RetroHexChatWeb.Site.Page
  def load(_params, ctx) do
    ProgramPage.load(
      %{
        key: "dsl",
        feature: :dsl,
        window: "dsl",
        path: "/dsl",
        name: "Damn Small Linux",
        icon: :icon_dsl,
        island: DslWindow,
        description:
          dgettext(
            "landing",
            "Use Damn Small Linux online for free: a whole Linux desktop from a 50 MB CD, in your browser, with its games and programs."
          ),
        title:
          dgettext("landing", "Damn Small Linux online: a whole Linux desktop in your browser"),
        alt: dgettext("landing", "The DSL window on the chat's desktop")
      },
      ctx
    )
  end
end
