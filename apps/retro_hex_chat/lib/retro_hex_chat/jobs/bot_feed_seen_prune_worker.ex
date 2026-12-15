defmodule RetroHexChat.Jobs.BotFeedSeenPruneWorker do
  @moduledoc """
  The daily sweep of what RSS feeds have already shown.

  The record grows with every item a feed publishes, so without this it is a
  table that only ever accumulates. Forgetting is safe for what the sweep
  removes: an item off its feed's page for the retention period cannot come
  back as news, a feed that was removed has nobody to announce to, and the
  per-feed guard only trims the oldest of a feed whose page is enormous. See
  `RetroHexChat.Bots.Capabilities.RSS.SeenItems`.
  """

  use RetroHexChat.Jobs.MaintenanceWorker,
    tags: ["bots", "rss"],
    timeout: :timer.minutes(15)

  alias RetroHexChat.Bots.Capabilities.RSS.SeenItems
  alias RetroHexChat.Jobs.ResultMetadata
  alias RetroHexChat.Observability

  @impl Oban.Worker
  @spec perform(Oban.Job.t()) :: {:ok, map()} | {:error, term()}
  def perform(%Oban.Job{}) do
    Observability.span(
      [:retro_hex_chat, :bots, :rss, :seen_prune],
      %{},
      fn -> {:ok, SeenItems.prune()} end,
      ResultMetadata.summary([:orphaned, :expired, :capped, :remaining])
    )
  end
end
