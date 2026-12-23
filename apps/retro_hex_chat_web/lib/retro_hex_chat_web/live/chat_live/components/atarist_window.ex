defmodule RetroHexChatWeb.ChatLive.Components.AtaristWindow do
  @moduledoc """
  Island for the Atari ST's window (`Components.UI.AtaristCatalog`): what
  Atari ST is, how the Atari ST runs and why it is safe, the first steps on its
  desktop, and a tab per category of programs whose cards open a sheet in
  place. Its state and Open the Atari ST are every PC window's (`PcWindow`).
  """
  import RetroHexChatWeb.Components.UI.AtaristCatalog, only: [atarist_catalog: 1]

  use RetroHexChatWeb.ChatLive.Components.PcWindow,
    pc: :atarist,
    id: "atarist-sheet",
    catalog: RetroHexChat.Atarist.Catalog,
    sheets: RetroHexChatWeb.Atarist.Sheets,
    intro: ~w(atarist safety first-steps),
    screen: "atarist_screen"

  @impl true
  @spec render(map()) :: Phoenix.LiveView.Rendered.t()
  def render(assigns) do
    ~H"""
    <div id={@id} class="dos-sheet flex min-h-0 flex-1 flex-col" data-testid="atarist-sheet">
      <.atarist_catalog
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
