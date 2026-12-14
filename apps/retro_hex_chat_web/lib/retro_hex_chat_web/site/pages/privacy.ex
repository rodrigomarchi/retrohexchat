defmodule RetroHexChatWeb.Site.Pages.Privacy do
  @moduledoc """
  The privacy policy: what the site keeps, what reaches someone else, and what a
  person can do about it.

  Every sentence states what the code does today — the inventory was taken from
  the code on 2026-12-14. A change to what is stored, logged, set in a cookie or
  sent to a third party changes this page in the same commit, with its date.
  """
  use RetroHexChatWeb.Site.Page

  alias RetroHexChatWeb.SEO

  @contact "retrohexchat@gmail.com"

  @doc "The address privacy requests are written to."
  @spec contact() :: String.t()
  def contact, do: @contact

  @impl RetroHexChatWeb.Site.Page
  def load(_params, _ctx) do
    {:ok,
     %{
       active_page: :privacy,
       contact: @contact,
       windows: [
         Window.tabbed([
           Window.intro(dgettext("landing", "Privacy Policy"), :icon_privacy,
             taskbar_label: dgettext("landing", "Privacy"),
             heading_id: "privacy-heading",
             description:
               dgettext(
                 "landing",
                 "What Retro Hex Chat keeps about you, what reaches other companies, and what you can do about it. Retro Hex Chat is run by the Retro Hex Chat project. Write to %{email} with any question or request about your data.",
                 email: @contact
               ),
             status: [dgettext("landing", "Last updated: December 14, 2026")]
           ),
           Window.new("what-we-keep", dgettext("landing", "What We Keep"), :icon_database,
             width: 600,
             body: &what_we_keep/1,
             status: [dgettext("landing", "Stored on our servers")]
           ),
           Window.new("cookies", dgettext("landing", "Cookies and Storage"), :icon_browser,
             width: 600,
             body: &cookies/1,
             status: [dgettext("landing", "Kept in your browser")]
           ),
           Window.new("third-parties", dgettext("landing", "Other Companies"), :icon_globe,
             width: 600,
             body: &third_parties/1,
             status: [dgettext("landing", "What leaves our servers")]
           ),
           Window.new("calls", dgettext("landing", "Calls and P2P"), :icon_p2p,
             width: 600,
             body: &calls/1,
             status: [dgettext("landing", "Private calls and group calls")]
           ),
           Window.new("your-choices", dgettext("landing", "Your Choices"), :icon_shield,
             width: 600,
             body: &your_choices/1,
             status: [dgettext("landing", "Deleting, asking, age")]
           )
         ])
       ],
       canonical_path: "/privacy",
       page_title: dgettext("landing", "Privacy Policy — Retro Hex Chat"),
       page_description:
         dgettext(
           "landing",
           "How Retro Hex Chat handles your data: what is stored, the cookies it sets, what Google Analytics receives, how calls work, and how to delete your account."
         ),
       json_ld: [
         SEO.breadcrumb_json_ld([
           {dgettext("landing", "Home"), "/"},
           {dgettext("landing", "Privacy"), "/privacy"}
         ])
       ]
     }}
  end

  embed_templates "privacy/*"
end
