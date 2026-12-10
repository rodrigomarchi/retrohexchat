defmodule RetroHexChatWeb.App.IdentifiedRedirect do
  @moduledoc """
  Who may follow one of our addresses to a program on another host — the
  arcade's games, the DOS Prompt: what the chat itself asks, a signed-in,
  identified nickname. Anybody else — a visitor, a session that never proved
  its name — lands in the chat with the sign-in window open on the feature,
  and comes back to it there once signed in. A banned nickname goes where a
  ban always sends it.
  """
  import Phoenix.Controller, only: [redirect: 2]
  import Plug.Conn, only: [get_session: 1]

  alias RetroHexChatWeb.App.Paths
  alias RetroHexChatWeb.App.SessionNickname

  @doc """
  Runs `go` for an identified nickname; otherwise redirects to sign in for
  `feature`, returning to `return_to`, or to the ban notice.
  """
  @spec redirect(Plug.Conn.t(), atom(), String.t(), (Plug.Conn.t() -> Plug.Conn.t())) ::
          Plug.Conn.t()
  def redirect(conn, feature, return_to, go) do
    session = get_session(conn)

    case SessionNickname.resolve(session) do
      {:ok, nickname} ->
        if SessionNickname.identified?(session, nickname),
          do: go.(conn),
          else: ask_to_sign_in(conn, feature, return_to)

      :banned ->
        redirect(conn, to: "/connect?reason=banned")

      :visitor ->
        ask_to_sign_in(conn, feature, return_to)
    end
  end

  defp ask_to_sign_in(conn, feature, return_to),
    do: redirect(conn, to: Paths.visitor_sign_in_path(feature, return_to))
end
