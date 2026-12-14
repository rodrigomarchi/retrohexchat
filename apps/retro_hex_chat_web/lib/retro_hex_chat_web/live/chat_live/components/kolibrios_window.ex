defmodule RetroHexChatWeb.ChatLive.Components.KolibriosWindow do
  @moduledoc """
  Island for the KolibriOS PC's window (`Components.UI.KolibriosCatalog`): what
  KolibriOS is, how the PC runs and why it is safe, the first steps on its
  desktop, and a tab per category of programs whose cards open a sheet in
  place. Its state and Open the PC are every PC window's (`PcWindow`).
  """
  import RetroHexChatWeb.Components.UI.KolibriosCatalog, only: [kolibrios_catalog: 1]

  use RetroHexChatWeb.ChatLive.Components.PcWindow,
    pc: :kolibrios,
    id: "kolibrios-sheet",
    catalog: RetroHexChat.Kolibrios.Catalog,
    sheets: RetroHexChatWeb.Kolibrios.Sheets,
    intro: ~w(kolibrios safety first-steps),
    screen: "kolibrios_screen"

  @impl true
  @spec render(map()) :: Phoenix.LiveView.Rendered.t()
  def render(assigns) do
    ~H"""
    <div id={@id} class="dos-sheet flex min-h-0 flex-1 flex-col" data-testid="kolibrios-sheet">
      <.kolibrios_catalog
        id={@id}
        categories={@categories}
        selected={@selected}
        tab={@tab}
        screen={@screen}
        target={@myself}
        open_path={@tab_path}
        sign_in_path={@sign_in_path}
        heading={@heading}
        licences_url={@licences_url}
        source_url={@source_url}
      />
    </div>
    """
  end
end
