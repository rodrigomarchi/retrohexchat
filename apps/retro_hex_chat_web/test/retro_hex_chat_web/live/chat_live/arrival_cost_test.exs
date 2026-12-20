defmodule RetroHexChatWeb.ChatLive.ArrivalCostTest do
  @moduledoc """
  What a line costs each screen it reaches.

  A line said in a busy room reaches every reader at once. Whatever every
  reader would look up the same way — the author's character and flag, whether
  a card hangs off the line, the page behind a link — is looked up once where
  the line is broadcast (`RetroHexChat.Chat.MessageFacts`). A reader asks the
  database nothing for a plain line, and never writes for one with a link.
  """
  use RetroHexChatWeb.LiveViewCase, async: false

  @moduletag :liveview

  alias RetroHexChat.Channels.Server
  alias RetroHexChat.Chat.Service
  alias RetroHexChat.DataCase
  alias RetroHexChat.Services.NickServ

  setup do
    DataCase.keep_lobby_open()
    :ok
  end

  # Every query the given process makes while `fun` runs, as SQL.
  defp queries_by(pid, fun) do
    test = self()
    handler = "arrival-cost-#{System.unique_integer([:positive])}"

    :telemetry.attach(
      handler,
      [:retro_hex_chat, :repo, :query],
      fn _event, _measurements, metadata, _config ->
        if self() == pid, do: send(test, {:query, metadata.query})
      end,
      nil
    )

    on_exit(fn -> :telemetry.detach(handler) end)
    fun.()
    # The broadcast reaches the screen, which hands the line to its viewport as
    # a message to itself: two turns of the mailbox before it is decorated.
    _ = :sys.get_state(pid)
    _ = :sys.get_state(pid)
    :telemetry.detach(handler)

    Stream.repeatedly(fn ->
      receive do
        {:query, sql} -> sql
      after
        0 -> nil
      end
    end)
    |> Enum.take_while(&(&1 != nil))
  end

  defp channel, do: Server.default_channel()

  # A reader with the room on screen, which is where a line is decorated.
  defp reader(conn) do
    {:ok, view, _html} = conn |> chat_conn("Reader#{uid()}") |> live("/")
    render_click(view, "switch_channel", %{"channel" => channel()})
    assert :sys.get_state(view.pid).socket.assigns.show_status_tab == false
    view
  end

  test "a plain line asks the reader's database nothing", %{conn: conn} do
    reader = reader(conn)
    author = "Talker#{uid()}"

    queries =
      queries_by(reader.pid, fn ->
        {:ok, _} = Service.send_message(channel(), author, "hi all")
      end)

    assert queries == []
    assert render(reader) =~ "hi all"
  end

  test "a line with a link makes the reader write nothing", %{conn: conn} do
    reader = reader(conn)

    queries =
      queries_by(reader.pid, fn ->
        {:ok, _} =
          Service.send_message(
            channel(),
            "Linker#{uid()}",
            "see https://example.com/page-#{uid()}"
          )
      end)

    assert Enum.reject(queries, &(&1 =~ ~r/^\s*SELECT/i)) == []
  end

  # A line already on screen changes — every reader redraws it from the row the
  # change carries, asking the database nothing.
  describe "a line that changes" do
    setup %{conn: conn} do
      author = "Writer#{uid()}"
      {:ok, _} = Server.join(channel(), author)
      reader = reader(conn)
      {:ok, id} = Server.send_message(channel(), author, "first draft")
      message = %{id: id}
      _ = :sys.get_state(reader.pid)
      _ = :sys.get_state(reader.pid)
      %{reader: reader, author: author, message: message}
    end

    test "an edit", %{reader: reader, author: author, message: message} do
      queries =
        queries_by(reader.pid, fn ->
          {:ok, _} = Service.edit_message(message.id, author, "second draft")
        end)

      assert queries == []
      assert render(reader) =~ "second draft"
    end

    test "a reaction", %{reader: reader, message: message} do
      fan = "Fan#{uid()}"
      {:ok, _} = NickServ.register(fan, "password123")
      {:ok, _} = Server.join(channel(), fan)
      # The arrival is the room's news, drawn before the reaction is measured.
      _ = :sys.get_state(reader.pid)
      _ = :sys.get_state(reader.pid)

      queries =
        queries_by(reader.pid, fn ->
          {:ok, _} = Service.toggle_reaction(message.id, fan, "\u{1F44D}")
        end)

      assert queries == []
      assert render(reader) =~ "\u{1F44D}"
    end

    test "a delete", %{reader: reader, author: author, message: message} do
      queries =
        queries_by(reader.pid, fn -> {:ok, _} = Service.delete_message(message.id, author) end)

      assert queries == []
    end

    test "an answer moving its thread counter", %{reader: reader, message: message} do
      queries =
        queries_by(reader.pid, fn ->
          {:ok, _} =
            Service.send_message(channel(), "Answer#{uid()}", "an answer", "message",
              reply_to_id: message.id
            )
        end)

      assert queries == []
      assert render(reader) =~ "an answer"
    end

    test "the quotes of its answers", %{reader: reader, author: author, message: message} do
      for n <- 1..3 do
        {:ok, _} =
          Service.send_message(channel(), "Answer#{n}#{uid()}", "reply #{n}", "message",
            reply_to_id: message.id
          )
      end

      _ = :sys.get_state(reader.pid)
      _ = :sys.get_state(reader.pid)

      queries =
        queries_by(reader.pid, fn ->
          {:ok, _} = Service.edit_message(message.id, author, "quoted anew")
        end)

      assert queries == []
    end
  end

  # A card on screen is described again only for news about its kind of room,
  # and once for every reader of the same news.
  describe "cards on screen" do
    defp post_card(kind, target) do
      sharer = "Shr#{uid()}"
      {:ok, _} = NickServ.register(sharer, "password123")

      registered =
        RetroHexChat.Repo.get_by!(RetroHexChat.Services.RegisteredNick, nickname: sharer)

      {:ok, link} =
        RetroHexChat.ShareLinks.create(%{
          kind: kind,
          target: target,
          creator_id: registered.id,
          creator_nick: sharer
        })

      {:ok, _} =
        Service.send_message(channel(), sharer, "join https://retrohexchat.app/join/#{link.slug}")

      link
    end

    defp seat_news, do: {:share_cards_changed, channel(), make_ref()}

    defp settle(view) do
      _ = :sys.get_state(view.pid)
      _ = :sys.get_state(view.pid)
    end

    test "news about another kind of room touches no card", %{conn: conn} do
      reader = reader(conn)
      post_card("space", %{"channel" => "#elsewhere#{uid()}"})
      settle(reader)
      assert render(reader) =~ "share-message"

      queries =
        queries_by(reader.pid, fn ->
          Phoenix.PubSub.broadcast(
            RetroHexChat.PubSub,
            RetroHexChat.Topics.channel(channel()),
            seat_news()
          )
        end)

      assert queries == []
    end

    test "two readers of the same news describe the card once", %{conn: conn} do
      first = reader(conn)
      second = reader(build_conn())
      post_card("play", %{"game_id" => "hex_pong"})
      settle(first)
      settle(second)
      assert render(first) =~ "share-message"

      news = seat_news()
      test = self()
      handler = "card-news-#{uid()}"

      :telemetry.attach(
        handler,
        [:retro_hex_chat, :repo, :query],
        fn _event, _measurements, metadata, _config ->
          if metadata.query =~ ~s(FROM "share_links"), do: send(test, :described)
        end,
        nil
      )

      Phoenix.PubSub.broadcast(RetroHexChat.PubSub, RetroHexChat.Topics.channel(channel()), news)
      settle(first)
      settle(second)
      :telemetry.detach(handler)

      assert_received :described
      refute_received :described
    end
  end
end
