defmodule RetroHexChatWeb.App.DosController do
  @moduledoc """
  The DOS Prompt's own address, `/play/dos`: the name we can give out for a PC
  that runs on the static host, the way `/play/arcade/:game` is the arcade's.

  It only redirects. The boot is recorded by the window that opened the tab,
  so a link followed twice, or a page reloaded, is not a second boot.
  """
  use RetroHexChatWeb, :controller

  alias RetroHexChat.Dos
  alias RetroHexChatWeb.App.IdentifiedRedirect
  alias RetroHexChatWeb.App.Paths

  @spec show(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def show(conn, _params) do
    IdentifiedRedirect.redirect(conn, :dos, Paths.chat_window_path("dos"), fn conn ->
      redirect(conn, external: Dos.url())
    end)
  end
end
