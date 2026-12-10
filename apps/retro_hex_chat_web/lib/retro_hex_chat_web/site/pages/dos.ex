# ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.Accessory
defmodule RetroHexChatWeb.Site.Pages.Dos do
  @moduledoc """
  The public page of the DOS Prompt, the PC of the desktop that boots
  FreeDOS in the browser: the page a search for "DOS online" or "FreeDOS in
  the browser" should land on. Built by `Site.Pages.Accessory`; this says only
  what is the DOS Prompt's.
  """
  use RetroHexChatWeb.Site.Page

  import RetroHexChatWeb.Components.UI.Button

  # ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.Accessory
  import RetroHexChatWeb.Components.UI.Inset

  # ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.Accessory
  import RetroHexChatWeb.Components.UI.Landing.Screenshot

  # ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.Accessory
  alias RetroHexChatWeb.Icons

  # ex_dna:disable-for-next-line a page's declaration: its own words, built by Pages.Accessory
  alias RetroHexChatWeb.Site.Pages.Accessory

  @impl RetroHexChatWeb.Site.Page
  def load(_params, ctx) do
    Accessory.load(
      %{
        key: "dos",
        feature: :dos,
        window: "dos",
        path: "/dos",
        name: dgettext("landing", "DOS Prompt"),
        icon: :icon_dos,
        description:
          dgettext(
            "landing",
            "Use DOS online for free: a PC that boots FreeDOS in your browser, with DOS games, OpenGEM and Free Pascal, C and BASIC to program in."
          ),
        title: dgettext("landing", "DOS Prompt: FreeDOS online, in your browser"),
        alt: dgettext("landing", "The DOS Prompt at C:\\> on the chat's desktop"),
        help: ~w(ui-dos-prompt cmd-dos keyboard-shortcuts),
        intro: &intro/1,
        panes: [
          {"how-it-works", dgettext("landing", "How it works"), :icon_shield, &how_it_works/1},
          {"on-the-pc", dgettext("landing", "What is on the PC"), :icon_dos_games, &on_the_pc/1},
          {"games", dgettext("landing", "DOS games"), :icon_dos_games, &games/1},
          {"code", dgettext("landing", "Programming"), :icon_dos_code, &code/1},
          {"gem", dgettext("landing", "OpenGEM desktop"), :icon_dos_desktops, &gem/1}
        ],
        how: &how/1
      },
      ctx
    )
  end

  embed_templates "dos/*"
end
