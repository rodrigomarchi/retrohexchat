defmodule RetroHexChat.Jobs.RSSMessagePruneWorkerTest do
  use RetroHexChat.DataCase, async: false

  @moduletag :integration

  import Ecto.Query

  alias RetroHexChat.Chat.Message
  alias RetroHexChat.Chat.Reactions
  alias RetroHexChat.Chat.RSSMessages
  alias RetroHexChat.Jobs.RSSMessagePruneWorker
  alias RetroHexChat.Repo
  alias RetroHexChat.Services.RegisteredNick

  @channel "#prune-news"

  defp message(author, days_ago, origin \\ nil) do
    at = DateTime.add(DateTime.utc_now(), -days_ago * 86_400, :second)

    Repo.insert!(%Message{
      channel_name: @channel,
      author_nickname: author,
      content: "line #{System.unique_integer([:positive])}",
      content_format: if(origin, do: "markdown", else: "irc"),
      type: "message",
      origin: origin,
      inserted_at: at
    })
  end

  defp exists?(%Message{id: id}), do: Repo.exists?(from m in Message, where: m.id == ^id)

  test "forgets a feed's cards after thirty days and nothing else" do
    old_card = message("WireBot", 31, "rss")
    new_card = message("WireBot", 29, "rss")
    old_answer = message("WireBot", 90)
    old_person = message("reader", 90)

    attach_telemetry()

    assert {:ok, %{deleted: 1}} =
             RSSMessagePruneWorker.perform(%Oban.Job{args: %{}, attempt: 1, max_attempts: 3})

    refute exists?(old_card)
    assert exists?(new_card)
    assert exists?(old_answer)
    assert exists?(old_person)

    assert_receive {:telemetry_event, [:retro_hex_chat, :chat, :rss_messages, :prune, :stop],
                    %{duration: _}, %{result: "ok", deleted: 1}}
  end

  test "works through the backlog in batches until it is gone" do
    for _ <- 1..5, do: message("WireBot", 40, "rss")

    assert RSSMessages.prune(batch: 2) == %{deleted: 5}
    assert Repo.aggregate(Message, :count) == 0
  end

  test "a reaction goes with the card, a reply that quoted it stays" do
    card = message("WireBot", 40, "rss")

    Repo.insert!(%RegisteredNick{
      nickname: "reader",
      password_hash: "x",
      registered_at: DateTime.utc_now(),
      last_seen_at: DateTime.utc_now()
    })

    {:ok, _} = Reactions.toggle(card, "reader", "\u{1F44D}")

    reply =
      Repo.insert!(%Message{
        channel_name: @channel,
        author_nickname: "reader",
        content: "nice",
        content_format: "irc",
        type: "message",
        reply_to_id: card.id
      })

    assert %{deleted: 1} = RSSMessages.prune()
    assert Repo.one(from r in "message_reactions", select: count()) == 0
    assert %Message{reply_to_id: nil} = Repo.get!(Message, reply.id)
  end

  defp attach_telemetry do
    test_pid = self()
    handler_id = {__MODULE__, make_ref()}

    :telemetry.attach(
      handler_id,
      [:retro_hex_chat, :chat, :rss_messages, :prune, :stop],
      fn name, measurements, metadata, _ ->
        send(test_pid, {:telemetry_event, name, measurements, metadata})
      end,
      nil
    )

    on_exit(fn -> :telemetry.detach(handler_id) end)
  end
end
