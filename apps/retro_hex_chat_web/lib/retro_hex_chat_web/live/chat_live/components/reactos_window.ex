defmodule RetroHexChatWeb.ChatLive.Components.ReactosWindow do
  @moduledoc """
  Island for the ReactOS PC's window (`Components.UI.ReactosCatalog`): what
  ReactOS is, how the PC runs and why it is safe, the first steps on its
  desktop, and a tab per category of programs whose cards open a sheet in
  place. Its state and Open the PC are every PC window's (`PcWindow`).
  """
  import RetroHexChatWeb.Components.UI.ReactosCatalog, only: [reactos_catalog: 1]

  use RetroHexChatWeb.ChatLive.Components.PcWindow,
    pc: :reactos,
    id: "reactos-sheet",
    catalog: RetroHexChat.Reactos.Catalog,
    sheets: RetroHexChatWeb.Reactos.Sheets,
    intro: ~w(reactos safety first-steps),
    screen: "reactos_screen"

  @impl true
  @spec render(map()) :: Phoenix.LiveView.Rendered.t()
  def render(assigns) do
    ~H"""
    <div id={@id} class="dos-sheet flex min-h-0 flex-1 flex-col" data-testid="reactos-sheet">
      <.reactos_catalog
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
