defmodule RetroHexChatWeb.App.PcControllerTest do
  @moduledoc """
  The desktop PCs' own addresses: `/play/dos`, `/play/reactos` and `/play/kolibrios`,
  `/play/riscos` send a
  signed-in, identified nickname to the PC on the static host. Recording the
  boot is the window's job, which asked for the tab — the address records
  nothing, so a pasted link is never counted twice.
  """
  use RetroHexChatWeb.ConnCase, async: true

  alias RetroHexChat.Pcs
  alias RetroHexChat.Pcs.Schema.Boot
  alias RetroHexChat.Repo
  alias RetroHexChatWeb.App.Paths

  for pc <- [:dos, :reactos, :kolibrios, :riscos, :atarist, :dsl, :pdp11] do
    @pc pc
    @path "/play/#{pc}"
    @window Atom.to_string(pc)

    describe "#{@path}" do
      test "an identified nickname goes to the PC, and nothing is recorded", %{conn: conn} do
        conn =
          conn
          |> init_test_session(chat_nickname: "Player1", chat_pre_identified: true)
          |> get(@path)

        assert redirected_to(conn, 302) == Pcs.url(@pc)
        assert Repo.aggregate(Boot, :count) == 0
      end

      # `/play/:game` has the same shape; a PC is not a Retro Game.
      test "the route is its own, not a Retro Game's", %{conn: conn} do
        conn =
          conn
          |> init_test_session(chat_nickname: "Player1", chat_pre_identified: true)
          |> get(@path)

        assert conn.private.phoenix_controller == RetroHexChatWeb.App.PcController
        assert conn.private.phoenix_action == @pc
      end

      test "a visitor is asked to sign in, and brought back to the PC's window" do
        conn = get(build_conn(), @path)

        assert redirected_to(conn, 302) ==
                 Paths.visitor_sign_in_path(@pc, Paths.chat_window_path(@window))
      end

      test "a session that never proved its nickname is asked the same" do
        conn = build_conn() |> init_test_session(chat_nickname: "Unproven1") |> get(@path)

        assert redirected_to(conn, 302) =~ "signup=#{@window}"
      end
    end
  end
end
