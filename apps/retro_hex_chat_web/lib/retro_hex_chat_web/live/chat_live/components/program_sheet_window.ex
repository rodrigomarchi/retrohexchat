defmodule RetroHexChatWeb.ChatLive.Components.ProgramSheetWindow do
  @moduledoc """
  Island for the sheet of a program of the desktop — Hex Paint, ASCII Art,
  Hex Radio (`Components.UI.ProgramSheet`): in the chat, the window the
  program's "?" opens (`paint-about`, `ascii-art-about`, `radio-about`); on
  the program's public page, the page itself (`Site.Pages.ProgramPage`),
  where the parent sends `heading: "h1"` and, for a visitor, a
  `sign_in_path` that Open leads to instead of the program.

  It holds nothing a reader changes on the server: its tabs switch in the
  browser, and Open is a link.
  """
  use RetroHexChatWeb, :live_component

  import RetroHexChatWeb.Components.UI.ProgramSheet, only: [program_sheet: 1]

  alias RetroHexChatWeb.App.Paths
  alias RetroHexChatWeb.ProgramSheets

  @doc "The window id of the sheet of the program whose window is `program`."
  @spec window_id(String.t()) :: String.t()
  def window_id(program), do: program <> "-about"

  @impl true
  @spec update(map(), Phoenix.LiveView.Socket.t()) :: {:ok, Phoenix.LiveView.Socket.t()}
  def update(assigns, socket) do
    {:ok,
     assign(socket,
       id: assigns.id,
       program: assigns.program,
       heading: Map.get(assigns, :heading, "h2"),
       sign_in_path: Map.get(assigns, :sign_in_path)
     )}
  end

  @impl true
  @spec render(map()) :: Phoenix.LiveView.Rendered.t()
  def render(assigns) do
    assigns =
      assign(assigns,
        sheet: ProgramSheets.get(assigns.program),
        open_path: Paths.chat_window_path(assigns.program)
      )

    ~H"""
    <div id={@id} class="flex min-h-0 flex-1 flex-col">
      <.program_sheet
        id={@id}
        sheet={@sheet}
        open_path={@open_path}
        sign_in_path={@sign_in_path}
        heading={@heading}
      />
    </div>
    """
  end
end
