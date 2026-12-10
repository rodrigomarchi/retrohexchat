defmodule RetroHexChatWeb.App.IdentifiedRedirectTest do
  @moduledoc """
  Who may follow one of our addresses to another host: an identified nickname
  goes on, a visitor or an unproven session is asked to sign in, a banned
  nickname goes where a ban sends it.
  """
  use RetroHexChatWeb.ConnCase, async: false

  alias RetroHexChat.Admin.ServerBans
  alias RetroHexChatWeb.App.IdentifiedRedirect

  defp follow(conn) do
    conn
    |> Plug.Conn.fetch_query_params()
    |> IdentifiedRedirect.redirect(:dos, "/?open=dos", fn conn ->
      Phoenix.Controller.redirect(conn, external: "https://example.test/pc")
    end)
  end

  test "an identified nickname goes on", %{conn: conn} do
    conn = conn |> init_test_session(chat_nickname: "Ok1", chat_pre_identified: true) |> follow()
    assert redirected_to(conn, 302) == "https://example.test/pc"
  end

  test "a visitor is asked to sign in for the feature, and brought back" do
    conn = build_conn() |> init_test_session(%{}) |> follow()
    assert redirected_to(conn, 302) =~ "signup=dos"
    assert redirected_to(conn, 302) =~ URI.encode_www_form("/?open=dos")
  end

  test "a banned nickname goes where a ban sends it" do
    nick = "Banned#{System.unique_integer([:positive])}"
    {:ok, _msg} = ServerBans.ban(nick, "admin", "testing", nil)

    conn = build_conn() |> init_test_session(chat_nickname: nick) |> follow()
    assert redirected_to(conn, 302) == "/connect?reason=banned"
  end
end
