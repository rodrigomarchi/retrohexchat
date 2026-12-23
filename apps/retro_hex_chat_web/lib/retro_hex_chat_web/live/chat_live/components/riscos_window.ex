defmodule RetroHexChatWeb.ChatLive.Components.RiscosWindow do
  @moduledoc """
  Island for the Risc PC's window (`Components.UI.RiscosCatalog`): what
  RISC OS is, how the Risc PC runs and why it is safe, the first steps on its
  desktop, and a tab per category of programs whose cards open a sheet in
  place. Its state and Open RISC OS are every PC window's (`PcWindow`).
  """
  import RetroHexChatWeb.Components.UI.RiscosCatalog, only: [riscos_catalog: 1]

  use RetroHexChatWeb.ChatLive.Components.PcWindow,
    pc: :riscos,
    id: "riscos-sheet",
    catalog: RetroHexChat.Riscos.Catalog,
    sheets: RetroHexChatWeb.Riscos.Sheets,
    intro: ~w(riscos safety first-steps),
    screen: "riscos_screen"

  @impl true
  @spec render(map()) :: Phoenix.LiveView.Rendered.t()
  def render(assigns) do
    ~H"""
    <div id={@id} class="dos-sheet flex min-h-0 flex-1 flex-col" data-testid="riscos-sheet">
      <.riscos_catalog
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
