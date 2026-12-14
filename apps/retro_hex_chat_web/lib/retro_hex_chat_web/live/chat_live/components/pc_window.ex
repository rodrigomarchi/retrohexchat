defmodule RetroHexChatWeb.ChatLive.Components.PcWindow do
  @moduledoc """
  What every PC's window island (`DosWindow`, `ReactosWindow`,
  `KolibriosWindow`, `RiscosWindow`, `AtaristWindow`, `DslWindow`, `Pdp11Window`) does: keep the
  tab shown and the sheet open, so the window's own updates never send the
  reader back to the first tab, and record a boot when Open the PC is
  followed. Open the PC is a link to `/play/<pc>` in a tab of its own — the
  PC never runs in the chat's page, where it would share the chat's thread —
  and following it records a boot (`RetroHexChat.Pcs.boot/2`), which the
  PC's channel hears about.

  The same island is the PC's public page (`Site.Pages.ProgramPage`): there the
  parent sends `heading: "h1"`, and for a visitor a `sign_in_path` that Open
  the PC leads to instead of the PC's tab.

  Its events carry the PC's prefix (`dos_tab`, `reactos_show`), as the
  shared window (`Components.UI.PcCatalog`) sends them.

      use RetroHexChatWeb.ChatLive.Components.PcWindow,
        pc: :reactos, id: "reactos-sheet", catalog: RetroHexChat.Reactos.Catalog,
        sheets: RetroHexChatWeb.Reactos.Sheets,
        intro: ~w(reactos safety first-steps), screen: "reactos_screen"

  The island renders itself.
  """

  defmacro __using__(opts) do
    quote bind_quoted: [opts: opts] do
      use RetroHexChatWeb, :live_component

      use RetroHexChatWeb.ChatLive.Components.DialogIsland,
        id: Keyword.fetch!(opts, :id),
        known: [:session, :heading, :sign_in_path]

      alias RetroHexChat.Pcs
      alias RetroHexChatWeb.App.SessionHelpers
      alias RetroHexChatWeb.Site.Pages.Accessory

      @pc Keyword.fetch!(opts, :pc)
      @prefix Atom.to_string(@pc)
      @catalog Keyword.fetch!(opts, :catalog)
      @sheets Keyword.fetch!(opts, :sheets)
      @intro Keyword.fetch!(opts, :intro)
      @screen Keyword.fetch!(opts, :screen)
      @tab_path "/play/#{@prefix}"
      @tabs @intro ++ Enum.map(@catalog.categories(), &Atom.to_string/1)
      @tab_event @prefix <> "_tab"
      @show_event @prefix <> "_show"
      @back_event @prefix <> "_back"
      @open_event @prefix <> "_open_pc"

      @impl true
      @spec mount(Phoenix.LiveView.Socket.t()) :: {:ok, Phoenix.LiveView.Socket.t()}
      def mount(socket) do
        {:ok,
         assign(socket,
           id: @id,
           session: nil,
           heading: "h2",
           sign_in_path: nil,
           tab: hd(@intro),
           selected: nil,
           categories: @sheets.categories(),
           tab_path: @tab_path,
           screen: Accessory.picture(@screen),
           licences_url: Pcs.licences_url(@pc),
           source_url: Pcs.source_url(@pc)
         )}
      end

      @impl true
      @spec handle_event(String.t(), map(), Phoenix.LiveView.Socket.t()) ::
              {:noreply, Phoenix.LiveView.Socket.t()}
      def handle_event(@tab_event, %{"tab" => tab}, socket) when tab in @tabs,
        do: {:noreply, assign(socket, tab: tab)}

      def handle_event(@tab_event, _params, socket), do: {:noreply, socket}

      def handle_event(@show_event, %{"id" => id}, socket) do
        case @sheets.get(id) do
          {:ok, program} ->
            {:noreply, assign(socket, selected: program, tab: Atom.to_string(program.category))}

          :error ->
            {:noreply, socket}
        end
      end

      def handle_event(@back_event, _params, socket),
        do: {:noreply, assign(socket, selected: nil)}

      def handle_event(@open_event, _params, socket) do
        record_boot(socket)
        {:noreply, socket}
      end

      # A boot that cannot be recorded (the nickname lost its registration)
      # still opens the PC: the count is the chat's, not the PC's.
      defp record_boot(%{assigns: %{session: %{nickname: nickname}}}) do
        with {:ok, user_id} <- SessionHelpers.resolve_user_id(nickname),
             do: Pcs.boot(@pc, user_id)
      end

      defp record_boot(_socket), do: :ok
    end
  end
end
