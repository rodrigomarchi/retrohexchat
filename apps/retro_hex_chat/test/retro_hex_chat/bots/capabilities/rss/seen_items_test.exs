defmodule RetroHexChat.Bots.Capabilities.RSS.SeenItemsTest do
  use RetroHexChat.DataCase, async: true

  @moduletag :integration

  import Ecto.Query

  alias RetroHexChat.Bots.Capabilities.RSS.SeenItem
  alias RetroHexChat.Bots.Capabilities.RSS.SeenItems
  alias RetroHexChat.Bots.Queries
  alias RetroHexChat.Repo

  setup do
    feeds = [
      %{"id" => "f1", "url" => "https://example.com/a", "channel" => "#news"},
      %{"id" => "f2", "url" => "https://example.com/b", "channel" => "#news"}
    ]

    {:ok, bot} =
      Queries.create_bot(%{
        name: "SeenBot",
        nickname: "SeenBot",
        created_by: "admin",
        capabilities: %{"rss" => %{"enabled" => true, "feeds" => feeds}}
      })

    {:ok, bot: bot}
  end

  describe "known/3 and remember/3" do
    test "answers only what was remembered, per feed", %{bot: bot} do
      :ok = SeenItems.remember(bot.id, "f1", ["urn:1", "urn:2"])

      assert SeenItems.known(bot.id, "f1", ["urn:1", "urn:2", "urn:3"]) ==
               MapSet.new(["urn:1", "urn:2"])

      assert SeenItems.known(bot.id, "f2", ["urn:1"]) == MapSet.new()
      assert SeenItems.known(bot.id, "f1", []) == MapSet.new()
    end

    test "an identity of kilobytes is fine", %{bot: bot} do
      long = "urn:" <> String.duplicate("x", 8_100)
      :ok = SeenItems.remember(bot.id, "f1", [long])
      assert SeenItems.known(bot.id, "f1", [long]) == MapSet.new([long])
    end

    test "remembering again is idempotent and renews the item", %{bot: bot} do
      :ok = SeenItems.remember(bot.id, "f1", ["urn:1", "urn:1"])
      age(bot.id, "f1", 40)
      :ok = SeenItems.remember(bot.id, "f1", ["urn:1"])

      assert SeenItems.count(bot.id, "f1") == 1
      assert [seen_at] = Repo.all(from s in SeenItem, select: s.seen_at)
      assert DateTime.diff(DateTime.utc_now(), seen_at, :second) < 60
    end

    test "any?/2 tells a fresh feed from a known one", %{bot: bot} do
      refute SeenItems.any?(bot.id, "f1")
      :ok = SeenItems.remember(bot.id, "f1", ["urn:1"])
      assert SeenItems.any?(bot.id, "f1")
    end
  end

  describe "renew_feed/2 and forget/2" do
    test "renewing keeps a quiet feed from ageing out", %{bot: bot} do
      :ok = SeenItems.remember(bot.id, "f1", ["urn:1"])
      age(bot.id, "f1", 40)
      :ok = SeenItems.renew_feed(bot.id, "f1")

      assert %{expired: 0} = SeenItems.prune()
      assert SeenItems.count(bot.id, "f1") == 1
    end

    test "forgetting clears one feed only", %{bot: bot} do
      :ok = SeenItems.remember(bot.id, "f1", ["urn:1"])
      :ok = SeenItems.remember(bot.id, "f2", ["urn:1"])
      :ok = SeenItems.forget(bot.id, "f1")

      assert SeenItems.count(bot.id, "f1") == 0
      assert SeenItems.count(bot.id, "f2") == 1
    end

    test "deleting the bot deletes its record", %{bot: bot} do
      :ok = SeenItems.remember(bot.id, "f1", ["urn:1"])
      {:ok, _} = Queries.delete_bot(bot)
      assert Repo.aggregate(SeenItem, :count) == 0
    end
  end

  describe "absorb_legacy/2" do
    test "moves the list into the table and drops it from the feed", %{bot: bot} do
      feed = %{"id" => "f1", "seen" => ["urn:3", "urn:2", "urn:1"], "title" => "T"}

      assert SeenItems.absorb_legacy(bot.id, feed) == %{"id" => "f1", "title" => "T"}
      assert SeenItems.known(bot.id, "f1", ["urn:1", "urn:2", "urn:3"]) |> MapSet.size() == 3

      # Newest first in the list, so the newest carries the latest time.
      [newest | _] =
        Repo.all(from s in SeenItem, order_by: [desc: s.seen_at], select: s.identity_hash)

      assert newest == :crypto.hash(:sha256, "urn:3")
    end

    test "a single last_seen_link counts as seen", %{bot: bot} do
      feed = %{"id" => "f1", "last_seen_link" => "https://example.com/1"}
      assert SeenItems.absorb_legacy(bot.id, feed) == %{"id" => "f1"}
      assert SeenItems.any?(bot.id, "f1")
    end

    test "does not renew what the table already holds", %{bot: bot} do
      :ok = SeenItems.remember(bot.id, "f1", ["urn:1"])
      age(bot.id, "f1", 40)
      SeenItems.absorb_legacy(bot.id, %{"id" => "f1", "seen" => ["urn:1"]})

      assert %{expired: 1} = SeenItems.prune()
    end

    test "a feed without a list is returned as it is", %{bot: bot} do
      assert SeenItems.absorb_legacy(bot.id, %{"id" => "f1"}) == %{"id" => "f1"}
      refute SeenItems.any?(bot.id, "f1")
    end
  end

  describe "prune/1" do
    test "forgets items off the page past the retention, keeps the rest", %{bot: bot} do
      :ok = SeenItems.remember(bot.id, "f1", ["urn:old"])
      age(bot.id, "f1", 31)
      :ok = SeenItems.remember(bot.id, "f1", ["urn:new"])

      assert %{expired: 1, remaining: 1} = SeenItems.prune()
      assert SeenItems.known(bot.id, "f1", ["urn:old", "urn:new"]) == MapSet.new(["urn:new"])
    end

    test "forgets feeds that are no longer configured", %{bot: bot} do
      :ok = SeenItems.remember(bot.id, "f1", ["urn:1"])
      :ok = SeenItems.remember(bot.id, "gone", ["urn:1", "urn:2"])

      assert %{orphaned: 2} = SeenItems.prune()
      assert SeenItems.count(bot.id, "f1") == 1
    end

    test "cuts a feed down to the guard, keeping the newest", %{bot: bot} do
      :ok = SeenItems.remember(bot.id, "f1", ["urn:1", "urn:2", "urn:3", "urn:4"])

      assert %{capped: 2} = SeenItems.prune(max_per_feed: 2, batch: 1)

      assert SeenItems.known(bot.id, "f1", ~w(urn:1 urn:2 urn:3 urn:4)) ==
               MapSet.new(["urn:3", "urn:4"])
    end
  end

  describe "the migration's copy" do
    # The same statement the migration ran, against a bot that still carries its
    # list: the hash Postgres computes must be the one `known/3` looks for.
    test "hashes as Elixir does and keeps the newest latest", %{bot: bot} do
      feeds = [%{"id" => "f1", "url" => "u", "channel" => "#n", "seen" => ["urn:b", "urn:a"]}]
      {:ok, bot} = Queries.update_bot(bot, %{capabilities: %{"rss" => %{"feeds" => feeds}}})

      Repo.query!(migration_copy_sql())

      assert SeenItems.known(bot.id, "f1", ["urn:a", "urn:b"]) == MapSet.new(["urn:a", "urn:b"])

      [newest | _] =
        Repo.all(from s in SeenItem, order_by: [desc: s.seen_at], select: s.identity_hash)

      assert newest == :crypto.hash(:sha256, "urn:b")
    end
  end

  defp migration_copy_sql do
    path =
      Path.join(
        :code.priv_dir(:retro_hex_chat),
        "repo/migrations/20261215120000_create_bot_feed_seen_items.exs"
      )

    [_, sql] = Regex.run(~r/execute """\n(.*?)\n    """/s, File.read!(path))
    sql
  end

  defp age(bot_id, feed_id, days) do
    then = DateTime.add(DateTime.utc_now(), -days * 86_400, :second)

    from(s in SeenItem, where: s.bot_id == ^bot_id and s.feed_id == ^feed_id)
    |> Repo.update_all(set: [seen_at: then])
  end
end
