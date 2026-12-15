defmodule RetroHexChat.Jobs.BotFeedSeenPruneWorkerTest do
  use RetroHexChat.DataCase, async: false

  @moduletag :integration

  import Ecto.Query

  alias RetroHexChat.Bots.Capabilities.RSS.SeenItem
  alias RetroHexChat.Bots.Capabilities.RSS.SeenItems
  alias RetroHexChat.Bots.Queries
  alias RetroHexChat.Jobs.BotFeedSeenPruneWorker
  alias RetroHexChat.Repo

  setup do
    feeds = [%{"id" => "f1", "url" => "https://example.com/a", "channel" => "#news"}]

    {:ok, bot} =
      Queries.create_bot(%{
        name: "SweepBot",
        nickname: "SweepBot",
        created_by: "admin",
        capabilities: %{"rss" => %{"enabled" => true, "feeds" => feeds}}
      })

    {:ok, bot: bot}
  end

  test "forgets what left the page and removed feeds, reports it", %{bot: bot} do
    :ok = SeenItems.remember(bot.id, "f1", ["urn:old"])

    from(s in SeenItem, where: s.bot_id == ^bot.id)
    |> Repo.update_all(set: [seen_at: DateTime.add(DateTime.utc_now(), -31 * 86_400, :second)])

    :ok = SeenItems.remember(bot.id, "f1", ["urn:new"])
    :ok = SeenItems.remember(bot.id, "removed", ["urn:x"])

    attach_telemetry([:retro_hex_chat, :bots, :rss, :seen_prune, :stop])

    assert {:ok, summary} =
             BotFeedSeenPruneWorker.perform(%Oban.Job{args: %{}, attempt: 1, max_attempts: 3})

    assert %{orphaned: 1, expired: 1, capped: 0, remaining: 1} = summary
    assert SeenItems.known(bot.id, "f1", ["urn:old", "urn:new"]) == MapSet.new(["urn:new"])

    assert_receive {:telemetry_event, [:retro_hex_chat, :bots, :rss, :seen_prune, :stop],
                    %{duration: duration}, metadata}

    assert is_integer(duration)
    assert metadata.result == "ok"
    assert metadata.expired == 1
    assert metadata.orphaned == 1
  end

  defp attach_telemetry(event) do
    test_pid = self()
    handler_id = {__MODULE__, make_ref()}

    :telemetry.attach(
      handler_id,
      event,
      fn name, measurements, metadata, _ ->
        send(test_pid, {:telemetry_event, name, measurements, metadata})
      end,
      nil
    )

    on_exit(fn -> :telemetry.detach(handler_id) end)
  end
end
