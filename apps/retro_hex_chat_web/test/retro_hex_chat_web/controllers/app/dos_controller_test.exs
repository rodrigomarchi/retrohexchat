defmodule RetroHexChatWeb.App.DosControllerTest do
  @moduledoc """
  The DOS Prompt's own address: `/play/dos` sends a signed-in, identified
  nickname to the PC on the static host. Recording the boot is the window's
  job, which asked for the tab — the address records nothing, so a pasted link
  is never counted twice.
  """
  use RetroHexChatWeb.ConnCase, async: true

  alias RetroHexChat.Dos
  alias RetroHexChat.Dos.Schema.Boot
  alias RetroHexChat.Repo
  alias RetroHexChatWeb.App.Paths

  test "an identified nickname goes to the PC, and nothing is recorded", %{conn: conn} do
    conn =
      conn
      |> init_test_session(chat_nickname: "Player1", chat_pre_identified: true)
      |> get("/play/dos")

    assert redirected_to(conn, 302) == Dos.url()
    assert Repo.aggregate(Boot, :count) == 0
  end

  # `/play/:game` has the same shape; `dos` is not a Retro Game.
  test "the route is its own, not a Retro Game's", %{conn: conn} do
    conn =
      conn
      |> init_test_session(chat_nickname: "Player1", chat_pre_identified: true)
      |> get("/play/dos")

    assert conn.private.phoenix_controller == RetroHexChatWeb.App.DosController
  end

  test "a visitor is asked to sign in, and brought back to the DOS window" do
    conn = get(build_conn(), "/play/dos")

    assert redirected_to(conn, 302) ==
             Paths.visitor_sign_in_path(:dos, Paths.chat_window_path("dos"))
  end

  test "a session that never proved its nickname is asked the same" do
    conn = build_conn() |> init_test_session(chat_nickname: "Unproven1") |> get("/play/dos")

    assert redirected_to(conn, 302) =~ "signup=dos"
  end
end
