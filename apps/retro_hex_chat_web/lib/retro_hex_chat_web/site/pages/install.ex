defmodule RetroHexChatWeb.Site.Pages.Install do
  @moduledoc """
  `/install`: running Retro Hex Chat on a server of one's own — what it
  takes, the four steps with Docker Compose (the easiest way, not the only
  one: the parts any other setup needs are a tab of their own), the
  settings, keeping it up to date and what to do when something does not
  work. The same walkthrough as
  `docs/guide/self-hosting.md` in the repository, for a reader who has not
  opened it.

  The commands are identifiers and never msgids: what the reader types is
  what the shell expects, in every language.
  """
  use RetroHexChatWeb.Site.Page

  import RetroHexChatWeb.Components.Diagrams,
    only: [diagram_selfhost_stack: 1, diagram_selfhost_steps: 1]

  import RetroHexChatWeb.Components.UI.Fieldset, only: [dialog_section: 1]
  import RetroHexChatWeb.Components.UI.Landing.Screenshot
  import RetroHexChatWeb.Components.UI.Table

  alias RetroHexChatWeb.Icons
  alias RetroHexChatWeb.SEO
  alias RetroHexChatWeb.Site.Pages.Accessory

  @repository "https://github.com/rodrigomarchi/retrohexchat"
  @guide @repository <> "/blob/main/docs/guide/self-hosting.md"

  @impl RetroHexChatWeb.Site.Page
  def load(_params, _ctx) do
    {:ok,
     %{
       active_page: :install,
       repository: @repository,
       guide: @guide,
       result: Accessory.shot("in_chat"),
       windows: [
         Window.tabbed([
           Window.intro(
             dgettext("landing", "Run Retro Hex Chat on your own server"),
             :icon_server,
             taskbar_label: dgettext("landing", "Install"),
             heading_id: "install-heading",
             description:
               dgettext(
                 "landing",
                 "Retro Hex Chat is free and open source: run your own copy, on a server you control, under your own domain. The easiest way is the one on this page, Docker Compose, which starts the chat, its database, a bucket for files and automatic HTTPS with one command. It is not the only way: the Other ways tab shows what any setup needs."
               ),
             status: [dgettext("landing", "Self-hosting guide")]
           ),
           section(
             "why",
             dgettext("landing", "Why your own"),
             :icon_shield,
             &why_your_own/1,
             dgettext("landing", "Your server, your rules")
           ),
           section(
             "requirements",
             dgettext("landing", "Requirements"),
             :icon_server,
             &requirements/1,
             dgettext("landing", "A small server is enough")
           ),
           section(
             "steps",
             dgettext("landing", "Step by step"),
             :icon_terminal,
             &install_steps/1,
             dgettext("landing", "Four steps")
           ),
           section(
             "settings",
             dgettext("landing", "Settings"),
             :icon_btn_settings,
             &settings/1,
             dgettext("landing", "Everything lives in .env")
           ),
           section(
             "upkeep",
             dgettext("landing", "Updates and backups"),
             :icon_backup,
             &upkeep/1,
             dgettext("landing", "Keep it current and safe")
           ),
           section(
             "other-ways",
             dgettext("landing", "Other ways to run it"),
             :icon_wrench,
             &other_ways/1,
             dgettext("landing", "Docker Compose is one way, not the only one")
           ),
           section(
             "troubleshooting",
             dgettext("landing", "Troubleshooting"),
             :icon_question,
             &troubleshooting/1,
             dgettext("landing", "When something does not work")
           )
         ])
       ],
       canonical_path: "/install",
       json_ld: [
         SEO.breadcrumb_json_ld([
           {dgettext("landing", "Home"), "/"},
           {dgettext("landing", "Install"), "/install"}
         ])
       ],
       page_title:
         dgettext("landing", "Self-host Retro Hex Chat — your own chat server with Docker"),
       page_description:
         dgettext(
           "landing",
           "Run Retro Hex Chat on your own server: requirements, install with Docker Compose in four steps, settings, updates, backups and troubleshooting."
         )
     }}
  end

  defp section(id, title, icon, body, status) do
    Window.new(id, title, icon, width: 720, body: body, status: [status])
  end

  embed_templates "install/*"
end
