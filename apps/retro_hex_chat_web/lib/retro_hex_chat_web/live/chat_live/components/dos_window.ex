defmodule RetroHexChatWeb.ChatLive.Components.DosWindow do
  @moduledoc """
  Island for the DOS Prompt's window: a sheet that switches the PC on, then the
  PC itself — FreeDOS on v86, in an iframe from the static host that `DosHook`
  makes inside `#dos-screen`, a part LiveView never patches.

  The island keeps only whether the PC is on, whether the hook listens yet
  (`dos_ready` — the switch waits for it) and which question is asked.
  Closing the window or restarting the PC while it is on asks first, since
  nothing in it is saved. Switching it on, here or in a tab of its own, records
  a boot (`RetroHexChat.Dos.boot/1`), which `#dos` hears about.

  Always mounted: the iframe survives a reconnect, and the hook tells the new
  island the PC is still on (`dos_restore`) without counting another boot.
  """
  use RetroHexChatWeb, :live_component

  import RetroHexChatWeb.Components.UI.Button, only: [button: 1]
  import RetroHexChatWeb.Components.UI.ConfirmDialog, only: [confirm_dialog: 1]

  alias RetroHexChat.Dos
  alias RetroHexChatWeb.App.SessionHelpers
  alias RetroHexChatWeb.Icons
  alias RetroHexChatWeb.Site.Pages.Accessory

  use RetroHexChatWeb.ChatLive.Components.DialogIsland, id: "dos-frame", known: [:session]

  @tab_path "/play/dos"

  @impl true
  @spec mount(Phoenix.LiveView.Socket.t()) :: {:ok, Phoenix.LiveView.Socket.t()}
  def mount(socket) do
    {:ok,
     assign(socket,
       id: @id,
       session: nil,
       on?: false,
       ready?: false,
       asking: nil,
       tab_path: @tab_path,
       screen: Accessory.picture("dos_screen"),
       licences_url: Dos.licences_url(),
       source_url: Dos.source_url()
     )}
  end

  @impl true
  @spec handle_event(String.t(), map(), Phoenix.LiveView.Socket.t()) ::
          {:noreply, Phoenix.LiveView.Socket.t()}
  def handle_event("dos_power_on", _params, %{assigns: %{ready?: false}} = socket),
    do: {:noreply, socket}

  def handle_event("dos_power_on", _params, %{assigns: %{on?: true}} = socket),
    do: {:noreply, socket}

  def handle_event("dos_power_on", _params, socket) do
    record_boot(socket)

    {:noreply,
     socket
     |> assign(on?: true)
     |> push_event("dos:power_on", %{url: Dos.url() <> "?embed=1"})}
  end

  # The button is a link to `/play/dos` in a new tab, which the browser opens
  # on the click itself; the event only records the boot.
  def handle_event("dos_open_tab", _params, socket) do
    record_boot(socket)
    {:noreply, socket}
  end

  def handle_event("dos_ready", _params, socket), do: {:noreply, assign(socket, ready?: true)}

  def handle_event("dos_restore", _params, socket), do: {:noreply, assign(socket, on?: true)}

  def handle_event("dos_close", _params, %{assigns: %{on?: false}} = socket),
    do: {:noreply, close(socket)}

  def handle_event("dos_close", _params, socket), do: {:noreply, assign(socket, asking: :close)}

  def handle_event("dos_restart", _params, socket),
    do: {:noreply, assign(socket, asking: :restart)}

  def handle_event("dos_confirm", _params, %{assigns: %{asking: :close}} = socket) do
    {:noreply,
     socket
     |> assign(on?: false, asking: nil)
     |> push_event("dos:power_off", %{})
     |> close()}
  end

  def handle_event("dos_confirm", _params, %{assigns: %{asking: :restart}} = socket),
    do: {:noreply, socket |> assign(asking: nil) |> push_event("dos:restart", %{})}

  def handle_event("dos_confirm", _params, socket), do: {:noreply, socket}

  def handle_event("dos_cancel", _params, socket), do: {:noreply, assign(socket, asking: nil)}

  defp close(socket), do: push_event(socket, "window_command", %{action: "close", id: "dos"})

  # A boot that cannot be recorded (the nickname lost its registration) still
  # switches the PC on: the count is the chat's, not the PC's.
  defp record_boot(%{assigns: %{session: %{nickname: nickname}}}) do
    with {:ok, user_id} <- SessionHelpers.resolve_user_id(nickname), do: Dos.boot(user_id)
  end

  defp record_boot(_socket), do: :ok

  @impl true
  @spec render(map()) :: Phoenix.LiveView.Rendered.t()
  def render(assigns) do
    ~H"""
    <div
      id={@id}
      phx-hook="DosHook"
      data-screen-title={dgettext("chat", "DOS Prompt")}
      phx-target={@myself}
      data-on={to_string(@on?)}
      class="dos-window flex min-h-0 flex-1 flex-col"
    >
      <div :if={@on?} class="dos-toolbar flex items-center gap-1 p-1">
        <.button
          variant="outline"
          size="sm"
          phx-click="dos_restart"
          phx-target={@myself}
          data-testid="dos-restart"
        >
          <:icon><Icons.icon_btn_refresh class="h-4 w-4" /></:icon>
          {dpgettext("chat", "dos", "Restart")}
        </.button>
        <.button variant="outline" size="sm" data-dos-fullscreen data-testid="dos-fullscreen">
          <:icon><Icons.icon_fullscreen_enter class="h-4 w-4" /></:icon>
          {dgettext("chat", "Full screen")}
        </.button>
      </div>

      <div
        :if={not @on?}
        class="dos-sheet flex flex-1 flex-col items-center justify-center gap-3 p-4 text-center"
        data-testid="dos-sheet"
      >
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
        <p class="max-w-md text-xs">
          {dgettext(
            "chat",
            "Nothing is saved: switching it off, closing the window or leaving the page starts it afresh. Each program downloads the first time it is used."
          )}
        </p>
        <div class="flex gap-2">
          <.button
            phx-click="dos_power_on"
            phx-target={@myself}
            disabled={not @ready?}
            data-testid="dos-power-on"
          >
            <:icon><Icons.icon_plug class="h-4 w-4" /></:icon>
            {dgettext("chat", "Switch on")}
          </.button>
          <.button
            variant="outline"
            href={@tab_path}
            target="_blank"
            rel="noopener"
            phx-click="dos_open_tab"
            phx-target={@myself}
            data-testid="dos-open-tab"
          >
            <:icon><Icons.icon_browser class="h-4 w-4" /></:icon>
            {dgettext("chat", "Open in a tab")}
          </.button>
        </div>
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

      <%!-- Shown by `data-on`: LiveView updates only the data attributes of a
          part it does not patch. --%>
      <div
        id="dos-screen"
        phx-update="ignore"
        data-dos-screen
        data-on={to_string(@on?)}
        class="dos-screen min-h-0 flex-1"
        data-testid="dos-screen"
      >
      </div>

      <.confirm_dialog
        :if={@asking}
        id="dos-confirm"
        show
        scope={:window}
        testid="dos-confirm-dialog"
        confirm_testid="dos-confirm-ok"
        cancel_testid="dos-confirm-cancel"
        title={question(@asking)}
        message={dgettext("chat", "Nothing on the PC is saved: what is open in it will be lost.")}
        icon={:icon_dos}
        variant="destructive"
        confirm_label={answer(@asking)}
        on_confirm={JS.push("dos_confirm", target: @myself)}
        on_cancel={JS.push("dos_cancel", target: @myself)}
      />
    </div>
    """
  end

  defp question(:restart), do: dgettext("chat", "Restart the PC?")
  defp question(_asking), do: dgettext("chat", "Switch the PC off?")

  defp answer(:restart), do: dpgettext("chat", "dos", "Restart")
  defp answer(_asking), do: dgettext("chat", "Switch off")
end
