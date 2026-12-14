defmodule RetroHexChatWeb.ChatLive.Components.DosWindow do
  @moduledoc """
  Island for the DOS Prompt's window (`Components.UI.DosCatalog`): what DOS
  and FreeDOS are, how the PC runs and why it is safe, the first steps, and a
  tab per category of programs whose cards open a sheet in place. Its state
  and Open the PC are every PC window's (`PcWindow`).
  """
  import RetroHexChatWeb.Components.UI.DosCatalog, only: [dos_catalog: 1]

  use RetroHexChatWeb.ChatLive.Components.PcWindow,
    pc: :dos,
    id: "dos-sheet",
    catalog: RetroHexChat.Dos.Catalog,
    sheets: RetroHexChatWeb.Dos.Sheets,
    intro: ~w(freedos safety first-steps),
    screen: "dos_screen"

  @impl true
  @spec render(map()) :: Phoenix.LiveView.Rendered.t()
  def render(assigns) do
    ~H"""
    <div id={@id} class="dos-sheet flex min-h-0 flex-1 flex-col" data-testid="dos-sheet">
      <.dos_catalog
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
