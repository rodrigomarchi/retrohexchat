defmodule RetroHexChatWeb.ChatLive.Components.Pdp11Window do
  @moduledoc """
  Island for the PDP-11's window (`Components.UI.Pdp11Catalog`): what
  PDP-11 is, how the PDP-11 runs and why it is safe, the first steps on its
  desktop, and a tab per category of programs whose cards open a sheet in
  place. Its state and Open the PDP-11 are every PC window's (`PcWindow`).
  """
  import RetroHexChatWeb.Components.UI.Pdp11Catalog, only: [pdp11_catalog: 1]

  use RetroHexChatWeb.ChatLive.Components.PcWindow,
    pc: :pdp11,
    id: "pdp11-sheet",
    catalog: RetroHexChat.Pdp11.Catalog,
    sheets: RetroHexChatWeb.Pdp11.Sheets,
    intro: ~w(pdp11 safety first-steps),
    screen: "pdp11_screen"

  @impl true
  @spec render(map()) :: Phoenix.LiveView.Rendered.t()
  def render(assigns) do
    ~H"""
    <div id={@id} class="dos-sheet flex min-h-0 flex-1 flex-col" data-testid="pdp11-sheet">
      <.pdp11_catalog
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
