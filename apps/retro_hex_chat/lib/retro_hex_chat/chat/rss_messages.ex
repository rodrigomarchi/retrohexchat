defmodule RetroHexChat.Chat.RSSMessages do
  @moduledoc """
  How long a feed bot's cards stay in a channel's history.

  The feed bots publish tens of thousands of news cards a day, and nearly every
  line in `messages` is one of them. A card is news: after a month nobody
  scrolls back to it, and keeping it only grows the table. What people write,
  what other bots say, and a feed bot's answers to commands are never touched —
  only a line stored with `origin = "rss"` (see `Bots.Output`) is.

  One statement, served by the partial index on the cards' `inserted_at`, run in
  batches so no sweep holds a long transaction over the busiest table. A
  reaction on a card goes with it; a reply that quoted it keeps its own text.
  """

  alias RetroHexChat.Repo

  @retention_days 30
  @batch 5_000
  @timeout :timer.minutes(2)

  @delete_batch """
  DELETE FROM messages WHERE id IN (
    SELECT id FROM messages
    WHERE origin = 'rss' AND inserted_at < $1
    ORDER BY id
    LIMIT $2
  )
  """

  @doc "Deletes the cards older than the retention period. Returns how many."
  @spec prune(keyword()) :: %{deleted: non_neg_integer()}
  def prune(opts \\ []) do
    retention_days = Keyword.get(opts, :retention_days, @retention_days)
    batch = Keyword.get(opts, :batch, @batch)
    cutoff = DateTime.add(DateTime.utc_now(), -retention_days * 86_400, :second)

    %{deleted: delete_in_batches(cutoff, batch, 0)}
  end

  @spec delete_in_batches(DateTime.t(), pos_integer(), non_neg_integer()) :: non_neg_integer()
  defp delete_in_batches(cutoff, batch, total) do
    %{num_rows: deleted} = Repo.query!(@delete_batch, [cutoff, batch], timeout: @timeout)

    if deleted < batch,
      do: total + deleted,
      else: delete_in_batches(cutoff, batch, total + deleted)
  end
end
