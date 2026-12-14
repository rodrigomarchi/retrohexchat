defmodule RetroHexChatWeb.Components.UI.Site.TabbedPage do
  @moduledoc """
  A page of the site as one window with a tab per section
  (`RetroHexChatWeb.Site.Window.tabbed/2`): the sections a page declares, each
  drawn by its own body, behind tabs named and drawn as their windows were.
  The first section — the page's intro, with its `h1` — is the tab it opens
  on.

  Every section is in the first HTML the server sends, so a search engine
  reads all of it; the tabs only choose which one a person sees, in the
  browser, with nothing sent to the server.
  """
  use RetroHexChatWeb.Component

  import RetroHexChatWeb.Components.UI.Button
  import RetroHexChatWeb.Components.UI.Tabs

  alias RetroHexChatWeb.Site.Window

  @doc "The tabbed window's body: its sections, each under a tab of its own."
  @spec tabbed_page(map()) :: Phoenix.LiveView.Rendered.t()
  def tabbed_page(assigns) do
    # Called as a window's body, with the page's assigns as a plain map.
    page = Map.drop(assigns, [:sections, :window, :page, :tabs_id, :__changed__])

    assigns =
      assigns
      |> Map.put(:page, page)
      |> Map.put(:tabs_id, tabs_id(assigns.window, page))

    ~H"""
    <div class="flex min-h-0 flex-1 flex-col" data-testid="site-tabs">
      <.tabs
        :let={builder}
        id={@tabs_id}
        default={hd(@sections).id}
        class="flex min-h-0 flex-1 flex-col"
      >
        <.tabs_list wrap>
          <.tabs_trigger
            :for={section <- @sections}
            builder={builder}
            value={section.id}
            data-testid={"site-tab-#{section.id}"}
          >
            <:icon>{Window.icon(section)}</:icon>
            {Window.label(section)}
          </.tabs_trigger>
        </.tabs_list>

        <div class="min-h-0 flex-1 overflow-y-auto p-retro-10" data-testid="site-tabs-scroll">
          <.tabs_content
            :for={section <- @sections}
            builder={builder}
            value={section.id}
            data-testid={"site-tab-panel-#{section.id}"}
          >
            {section.body.(Window.body_assigns(section, @page))}
            <.contents
              :if={section == hd(@sections)}
              tabs_id={@tabs_id}
              sections={tl(@sections)}
            />
          </.tabs_content>
        </div>
      </.tabs>
    </div>
    """
  end

  attr :tabs_id, :string, required: true
  attr :sections, :list, required: true

  # Under the intro, the page's other tabs as buttons, each opening its
  # tab: what the window holds, seen from where it opens.
  defp contents(assigns) do
    ~H"""
    <nav
      :if={@sections != []}
      class="mt-retro-12"
      aria-label={dgettext("help", "Contents")}
      data-testid="site-tabs-contents"
    >
      <p class="mb-retro-6 text-sm font-bold">{dgettext("help", "Contents")}</p>
      <ul class="grid grid-cols-[repeat(auto-fill,minmax(11rem,1fr))] gap-retro-4">
        <li :for={section <- @sections}>
          <.button
            type="button"
            variant="secondary"
            class="h-full min-h-9 w-full justify-start whitespace-normal py-retro-4 text-left"
            phx-click={show_tab(@tabs_id, section.id)}
            data-testid={"site-tabs-contents-#{section.id}"}
          >
            <:icon>{Window.icon(section)}</:icon>
            {Window.label(section)}
          </.button>
        </li>
      </ul>
    </nav>
    """
  end

  # The tabs are named after the page's address: going from one tabbed page to
  # another draws new tabs, on the new page's first, instead of patching the
  # old ones — whose tab, chosen in the browser, would otherwise stay chosen.
  defp tabs_id(window, %{canonical_path: path}) when is_binary(path),
    do: "#{window.id}-tabs" <> String.replace(path, ~r/[^A-Za-z0-9]+/, "-")

  defp tabs_id(window, _page), do: "#{window.id}-tabs"
end
