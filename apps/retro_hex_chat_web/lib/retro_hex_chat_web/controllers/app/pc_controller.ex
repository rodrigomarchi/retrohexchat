defmodule RetroHexChatWeb.App.PcController do
  @moduledoc """
  The desktop PCs' own addresses, `/play/dos`, `/play/reactos`,
  `/play/kolibrios`, `/play/riscos`, `/play/atarist`, `/play/dsl` and `/play/pdp11`: the names
  we can give out for PCs that run on the static host, the way
  `/play/arcade/:game` is the arcade's.

  They only redirect. The boot is recorded by the window that opened the
  tab, so a link followed twice, or a page reloaded, is not a second boot.
  """
  use RetroHexChatWeb, :controller

  alias RetroHexChat.Pcs
  alias RetroHexChatWeb.App.IdentifiedRedirect
  alias RetroHexChatWeb.App.Paths

  @doc "The DOS Prompt's PC."
  @spec dos(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def dos(conn, _params), do: open(conn, :dos)

  @doc "The ReactOS PC."
  @spec reactos(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def reactos(conn, _params), do: open(conn, :reactos)

  @doc "The KolibriOS PC."
  @spec kolibrios(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def kolibrios(conn, _params), do: open(conn, :kolibrios)

  @doc "The RISC OS PC."
  @spec riscos(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def riscos(conn, _params), do: open(conn, :riscos)

  @doc "The Atari ST."
  @spec atarist(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def atarist(conn, _params), do: open(conn, :atarist)

  @doc "The DSL PC."
  @spec dsl(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def dsl(conn, _params), do: open(conn, :dsl)

  @doc "The PDP-11."
  @spec pdp11(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def pdp11(conn, _params), do: open(conn, :pdp11)

  defp open(conn, pc) do
    window = Atom.to_string(pc)

    IdentifiedRedirect.redirect(conn, pc, Paths.chat_window_path(window), fn conn ->
      redirect(conn, external: Pcs.url(pc))
    end)
  end
end
