defmodule RetroHexChatWeb.ChatLive.Components.DosWindow do
  @moduledoc """
  Island for the DOS Prompt's window (`Components.UI.DosCatalog`): what DOS
  and FreeDOS are, how the PC runs and why it is safe, the first steps, and a
  tab per category of programs whose cards open a sheet in place.

  The island keeps the tab shown and the sheet open, so the window's own
  updates never send the reader back to the first tab. Open the PC is a link
  to `/play/dos` in a tab of its own — the PC never runs in the chat's page,
  where it would share the chat's thread — and following it records a boot
  (`RetroHexChat.Dos.boot/1`), which `#dos` hears about.
  """
  use RetroHexChatWeb, :live_component

  import RetroHexChatWeb.Components.UI.DosCatalog, only: [dos_catalog: 1]

  alias RetroHexChat.Dos
  alias RetroHexChat.Dos.Catalog
  alias RetroHexChatWeb.App.SessionHelpers
  alias RetroHexChatWeb.Dos.Sheets
  alias RetroHexChatWeb.Site.Pages.Accessory

  use RetroHexChatWeb.ChatLive.Components.DialogIsland, id: "dos-sheet", known: [:session]

  @tab_path "/play/dos"
  @tabs ~w(freedos safety first-steps) ++ Enum.map(Catalog.categories(), &Atom.to_string/1)

  @impl true
  @spec mount(Phoenix.LiveView.Socket.t()) :: {:ok, Phoenix.LiveView.Socket.t()}
  def mount(socket) do
    {:ok,
     assign(socket,
       id: @id,
       session: nil,
       tab: "freedos",
       selected: nil,
       categories: Sheets.categories(),
       tab_path: @tab_path,
       screen: Accessory.picture("dos_screen"),
       licences_url: Dos.licences_url(),
       source_url: Dos.source_url()
     )}
  end

  @impl true
  @spec handle_event(String.t(), map(), Phoenix.LiveView.Socket.t()) ::
          {:noreply, Phoenix.LiveView.Socket.t()}
  def handle_event("dos_tab", %{"tab" => tab}, socket) when tab in @tabs,
    do: {:noreply, assign(socket, tab: tab)}

  def handle_event("dos_tab", _params, socket), do: {:noreply, socket}

  def handle_event("dos_show", %{"id" => id}, socket) do
    case Sheets.get(id) do
      {:ok, program} ->
        {:noreply, assign(socket, selected: program, tab: Atom.to_string(program.category))}

      :error ->
        {:noreply, socket}
    end
  end

  def handle_event("dos_back", _params, socket), do: {:noreply, assign(socket, selected: nil)}

  def handle_event("dos_open_pc", _params, socket) do
    record_boot(socket)
    {:noreply, socket}
  end

  # A boot that cannot be recorded (the nickname lost its registration) still
  # opens the PC: the count is the chat's, not the PC's.
  defp record_boot(%{assigns: %{session: %{nickname: nickname}}}) do
    with {:ok, user_id} <- SessionHelpers.resolve_user_id(nickname), do: Dos.boot(user_id)
  end

  defp record_boot(_socket), do: :ok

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
        licences_url={@licences_url}
        source_url={@source_url}
      />
    </div>
    """
  end
end
