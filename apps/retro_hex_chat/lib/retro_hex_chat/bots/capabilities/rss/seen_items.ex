defmodule RetroHexChat.Bots.Capabilities.RSS.SeenItems do
  @moduledoc """
  What each RSS feed has already shown, kept in `bot_feed_seen_items`.

  The record is what makes "only new items, never twice" survive a deploy. It
  lives in its own table rather than inside the bot's capabilities because it
  is the one part of a feed that grows: a list of thousands of identities in
  the JSONB was rewritten on every poll and copied into every running bot.

  A row is kept fresh by the feed itself. Every poll that reads the page
  renews the items still on it; a poll that cannot read the page (an error, or
  a 304 that sends no page) renews the whole feed, so a feed that is down or
  quiet never forgets what it showed. What has been off the page for the
  retention period cannot come back as news, and `prune/1` forgets it.
  """

  import Ecto.Query

  alias RetroHexChat.Bots.Capabilities.RSS.SeenItem
  alias RetroHexChat.Repo

  @retention_days 30
  # A guard, not the working bound: the retention keeps each feed near the size
  # of its page. This only stops a feed whose page is enormous.
  @max_per_feed 10_000
  @delete_batch 20_000
  @sweep_timeout :timer.minutes(2)

  @doc "The identities, among `identities`, this feed has already shown."
  @spec known(integer(), String.t(), [String.t()]) :: MapSet.t(String.t())
  def known(_bot_id, _feed_id, []), do: MapSet.new()

  def known(bot_id, feed_id, identities) do
    # An item with neither guid, link nor title has no identity to look up.
    by_hash =
      for identity <- identities, is_binary(identity), into: %{}, do: {hash(identity), identity}

    hashes = Map.keys(by_hash)

    from(s in SeenItem,
      where: s.bot_id == ^bot_id and s.feed_id == ^feed_id and s.identity_hash in ^hashes,
      select: s.identity_hash
    )
    |> Repo.all()
    |> MapSet.new(&Map.fetch!(by_hash, &1))
  end

  @doc """
  Records `identities`, oldest first, as on the feed's page now. Already known
  ones are renewed.
  """
  @spec remember(integer(), String.t(), [String.t()]) :: :ok
  def remember(_bot_id, _feed_id, []), do: :ok

  def remember(bot_id, feed_id, identities) do
    insert(bot_id, feed_id, identities,
      on_conflict: {:replace, [:seen_at]},
      conflict_target: [:bot_id, :feed_id, :identity_hash]
    )
  end

  @doc """
  Renews everything this feed remembers. For a poll that did not see the page,
  which says nothing about what is still on it.
  """
  @spec renew_feed(integer(), String.t()) :: :ok
  def renew_feed(bot_id, feed_id) do
    from(s in SeenItem, where: s.bot_id == ^bot_id and s.feed_id == ^feed_id)
    |> Repo.update_all(set: [seen_at: DateTime.utc_now()])

    :ok
  end

  @doc "Whether this feed has shown anything yet."
  @spec any?(integer(), String.t()) :: boolean()
  def any?(bot_id, feed_id) do
    from(s in SeenItem, where: s.bot_id == ^bot_id and s.feed_id == ^feed_id)
    |> Repo.exists?()
  end

  @doc "How many items this feed remembers."
  @spec count(integer(), String.t()) :: non_neg_integer()
  def count(bot_id, feed_id) do
    from(s in SeenItem, where: s.bot_id == ^bot_id and s.feed_id == ^feed_id)
    |> Repo.aggregate(:count)
  end

  @doc "Forgets a feed's whole record, for a feed that has been removed."
  @spec forget(integer() | nil, String.t() | nil) :: :ok
  def forget(bot_id, feed_id) when is_integer(bot_id) and is_binary(feed_id) do
    from(s in SeenItem, where: s.bot_id == ^bot_id and s.feed_id == ^feed_id)
    |> Repo.delete_all()

    :ok
  end

  def forget(_bot_id, _feed_id), do: :ok

  @doc """
  Moves a list still stored inside the feed's config into the table, and returns
  the feed without it.

  The list is newest first, as it was kept. Called before every decision about a
  feed, so a list a previous release wrote is never lost and never read twice.
  """
  @spec absorb_legacy(integer(), map()) :: map()
  def absorb_legacy(bot_id, feed) do
    legacy =
      case {Map.get(feed, "seen"), Map.get(feed, "last_seen_link")} do
        {seen, _} when is_list(seen) -> seen
        {_, link} when is_binary(link) -> [link]
        _ -> []
      end

    legacy = Enum.filter(legacy, &is_binary/1)

    if legacy != [] do
      # Insert only what is not already there: a list from a previous release
      # must not renew items the table has already let age.
      insert(bot_id, feed["id"], Enum.reverse(legacy), on_conflict: :nothing)
    end

    Map.drop(feed, ["seen", "last_seen_link"])
  end

  @doc "`absorb_legacy/2` for every feed of an RSS configuration."
  @spec absorb_legacy_config(integer(), map()) :: map()
  def absorb_legacy_config(bot_id, %{"feeds" => feeds} = config) when is_list(feeds) do
    %{config | "feeds" => Enum.map(feeds, &absorb_legacy(bot_id, &1))}
  end

  def absorb_legacy_config(_bot_id, config), do: config

  @doc """
  The daily sweep: forgets the feeds that no longer exist, the items that have
  been off their page for the retention period, and whatever a feed holds past
  the guard. Returns how many rows each step removed.
  """
  @spec prune(keyword()) :: %{
          orphaned: non_neg_integer(),
          expired: non_neg_integer(),
          capped: non_neg_integer(),
          remaining: non_neg_integer()
        }
  def prune(opts \\ []) do
    retention_days = Keyword.get(opts, :retention_days, @retention_days)
    max_per_feed = Keyword.get(opts, :max_per_feed, @max_per_feed)
    batch = Keyword.get(opts, :batch, @delete_batch)
    cutoff = DateTime.add(DateTime.utc_now(), -retention_days * 86_400, :second)

    orphaned = delete_in_batches(orphaned_sql(), [], batch)
    expired = delete_in_batches(expired_sql(), [cutoff], batch)
    capped = delete_in_batches(over_cap_sql(), [max_per_feed], batch)

    %{
      orphaned: orphaned,
      expired: expired,
      capped: capped,
      remaining: Repo.aggregate(SeenItem, :count, timeout: @sweep_timeout)
    }
  end

  # Oldest first in, so the newest carries the latest time and the guard in
  # `prune/1` keeps the newest when it has to cut.
  @spec insert(integer(), String.t(), [String.t()], keyword()) :: :ok
  defp insert(bot_id, feed_id, identities_oldest_first, conflict_opts) do
    now = DateTime.utc_now()
    count = Enum.count(identities_oldest_first, &is_binary/1)

    identities_oldest_first
    |> Enum.filter(&is_binary/1)
    |> Enum.with_index()
    |> Enum.map(fn {identity, index} ->
      %{
        bot_id: bot_id,
        feed_id: feed_id,
        identity_hash: hash(identity),
        seen_at: DateTime.add(now, index - count + 1, :microsecond)
      }
    end)
    |> Enum.uniq_by(& &1.identity_hash)
    |> Enum.chunk_every(5_000)
    |> Enum.each(&Repo.insert_all(SeenItem, &1, conflict_opts))

    :ok
  end

  @spec hash(String.t()) :: binary()
  defp hash(identity), do: :crypto.hash(:sha256, identity)

  # Each statement picks at most `batch` rows by ctid and deletes them, so a
  # large sweep never holds one long transaction over the table.
  @spec delete_in_batches(String.t(), list(), pos_integer()) :: non_neg_integer()
  defp delete_in_batches(select_ctids, params, batch, total \\ 0) do
    limit_param = "$#{length(params) + 1}"

    sql =
      "DELETE FROM bot_feed_seen_items WHERE ctid = ANY(ARRAY(" <>
        select_ctids <> " LIMIT " <> limit_param <> "))"

    %{num_rows: deleted} = Repo.query!(sql, params ++ [batch], timeout: @sweep_timeout)

    if deleted < batch,
      do: total + deleted,
      else: delete_in_batches(select_ctids, params, batch, total + deleted)
  end

  # The feeds that exist, worked out once per statement, so the anti-join never
  # opens a bot's capabilities per row.
  defp orphaned_sql do
    """
    WITH live AS MATERIALIZED (
      SELECT b.id AS bot_id, f->>'id' AS feed_id
      FROM bots b
      CROSS JOIN LATERAL jsonb_array_elements(
        CASE WHEN jsonb_typeof(b.capabilities->'rss'->'feeds') = 'array'
             THEN b.capabilities->'rss'->'feeds' ELSE '[]'::jsonb END
      ) AS f
    )
    SELECT s.ctid FROM bot_feed_seen_items s
    WHERE NOT EXISTS (
      SELECT 1 FROM live WHERE live.bot_id = s.bot_id AND live.feed_id = s.feed_id
    )
    """
  end

  defp expired_sql do
    "SELECT ctid FROM bot_feed_seen_items WHERE seen_at < $1"
  end

  defp over_cap_sql do
    """
    SELECT ranked.ctid FROM (
      SELECT ctid, row_number() OVER (PARTITION BY bot_id, feed_id ORDER BY seen_at DESC) AS rank
      FROM bot_feed_seen_items
    ) ranked
    WHERE ranked.rank > $1
    """
  end
end
