defmodule RetroHexChatWeb.ChatLive.Components.DosWindow do
  @moduledoc """
  Island for the DOS Prompt's window: what the PC is and what is on it, and
  the way to it — Open the PC, a link to `/play/dos` in a tab of its own. The
  PC never runs in the chat's page: an iframe of the static host is the same
  site, so it would share the chat's thread.

  Following the link records a boot (`RetroHexChat.Dos.boot/1`), which `#dos`
  hears about; the browser opens the tab on the click itself.
  """
  use RetroHexChatWeb, :live_component

  import RetroHexChatWeb.Components.UI.Button, only: [button: 1]

  alias RetroHexChat.Dos
  alias RetroHexChatWeb.App.SessionHelpers
  alias RetroHexChatWeb.Icons
  alias RetroHexChatWeb.Site.Pages.Accessory

  use RetroHexChatWeb.ChatLive.Components.DialogIsland, id: "dos-sheet", known: [:session]

  @tab_path "/play/dos"

  @impl true
  @spec mount(Phoenix.LiveView.Socket.t()) :: {:ok, Phoenix.LiveView.Socket.t()}
  def mount(socket) do
    {:ok,
     assign(socket,
       id: @id,
       session: nil,
       tab_path: @tab_path,
       screen: Accessory.picture("dos_screen"),
       licences_url: Dos.licences_url(),
       source_url: Dos.source_url()
     )}
  end

  @impl true
  @spec handle_event(String.t(), map(), Phoenix.LiveView.Socket.t()) ::
          {:noreply, Phoenix.LiveView.Socket.t()}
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
      <div class="flex flex-1 flex-col items-center justify-center gap-3 p-4 text-center">
        <img
          src={@screen.src}
          width={@screen.width}
          height={@screen.height}
          alt={dgettext("chat", "The PC at the C:\\> prompt, under its banner")}
          class="dos-sheet__screen"
          data-testid="dos-sheet-screen"
        />
        <p class="max-w-md">
          {dgettext(
            "chat",
            "A PC running FreeDOS, with DOS programs, games and programming languages. Type HELP, MENU, GEM or GAMES at the prompt."
          )}
        </p>
      </div>
      <div class="dos-sheet__footer flex flex-wrap items-center justify-center gap-2 p-2">
        <.button
          href={@tab_path}
          target="_blank"
          rel="noopener"
          phx-click="dos_open_pc"
          phx-target={@myself}
          class="font-bold"
          data-testid="dos-open-pc"
        >
          <:icon><Icons.icon_dos class="h-4 w-4" /></:icon>
          {dgettext("chat", "Open the PC")}
        </.button>
        <p class="dos-sheet__credits text-xs" data-testid="dos-credits">
          <span>powered by FreeDOS</span>
          <a href={@licences_url} target="_blank" rel="noopener" class="underline">
            {dgettext("chat", "Licenses")}
          </a>
          <a href={@source_url} target="_blank" rel="noopener" class="underline">
            {dgettext("chat", "Source code")}
          </a>
        </p>
      </div>
    </div>
    """
  end
end
