defmodule RetroHexChatWeb.Site.Pages.ProgramPage do
  @moduledoc """
  The public page of a program of the desktop, built once: one window in front
  of the chat, and what it holds is the program's own sheet — the same island
  the chat opens. A desktop PC's (`/dos`, `/reactos`, `/kolibrios`,
  `/riscos`, `/atarist`, `/dsl`, `/pdp11`) is its window
  (`ChatLive.Components.PcWindow`): intro tabs, a tab per category of
  programs, each program's sheet. Hex Paint's, ASCII Art's and Hex Radio's
  (`/paint`, `/ascii-art`, `/radio`) is the sheet their "?" opens
  (`ChatLive.Components.ProgramSheetWindow`). The page says nothing the
  window does not, so the two never drift apart.

  On the page the window's first heading is the page's `h1`. A member's Open
  opens the program as in the chat; a visitor's opens the sign-in window
  here, naming the program, and comes back to it once signed in.

  What the page says to a search engine — title, description, share card,
  structured data — is `Site.Pages.Accessory.head/1`'s, as for every program.
  """
  use Phoenix.Component
  use Gettext, backend: RetroHexChatWeb.Gettext

  alias RetroHexChatWeb.App.Paths
  alias RetroHexChatWeb.Site.Pages.Accessory
  alias RetroHexChatWeb.Site.Window

  @typedoc """
  A program's page: what `Accessory.head/1` reads, the visitor `feature` and
  the desktop `window` it signs in for, its `icon`, the `island` that draws
  the program's window and what else that island takes (`island_assigns`).
  """
  @type page :: %{
          required(:key) => String.t(),
          required(:feature) => atom(),
          required(:window) => String.t(),
          required(:icon) => atom(),
          required(:island) => module(),
          optional(:island_assigns) => map(),
          optional(atom()) => term()
        }

  @doc "The page's assigns, for its `Site.Page.load/2`."
  @spec load(page(), map()) :: {:ok, map()}
  def load(page, ctx) do
    {:ok,
     page
     |> Accessory.head()
     |> Map.put(:windows, [
       Window.new(page.key, page.name, page.icon,
         # The chat's window of the PC, at the same size.
         width: 900,
         height: 640,
         flush: true,
         body: &sheet/1,
         status: [dgettext("landing", "Free, in the browser")],
         assigns: %{
           island_assigns: Map.get(page, :island_assigns, %{}),
           island: page.island,
           island_id: "#{page.key}-page-sheet",
           session: session(ctx),
           sign_in_path: sign_in_path(page, ctx)
         }
       )
     ])}
  end

  @doc "The window's body: the PC's own window, an island of its own."
  @spec sheet(map()) :: Phoenix.LiveView.Rendered.t()
  def sheet(assigns) do
    ~H"""
    <.live_component
      module={@island}
      id={@island_id}
      {@island_assigns}
      session={@session}
      heading="h1"
      sign_in_path={@sign_in_path}
    />
    """
  end

  # A boot is recorded for the nickname that opened the PC, as in the chat.
  defp session(%{visitor?: false, nickname: nickname}) when is_binary(nickname),
    do: %{nickname: nickname}

  defp session(_ctx), do: nil

  # A visitor is asked for an account, and comes back to the PC's window.
  defp sign_in_path(page, %{visitor?: true}),
    do: Paths.visitor_sign_in_path(page.feature, Paths.chat_window_path(page.window))

  defp sign_in_path(_page, _ctx), do: nil
end
