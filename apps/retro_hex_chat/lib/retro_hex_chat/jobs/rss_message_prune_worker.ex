defmodule RetroHexChat.Jobs.RSSMessagePruneWorker do
  @moduledoc """
  The daily sweep of feed bots' news cards older than a month. The rule and its
  reasons live in `RetroHexChat.Chat.RSSMessages`.
  """

  use RetroHexChat.Jobs.MaintenanceWorker,
    tags: ["chat", "rss"],
    timeout: :timer.minutes(15)

  alias RetroHexChat.Chat.RSSMessages
  alias RetroHexChat.Jobs.ResultMetadata
  alias RetroHexChat.Observability

  @impl Oban.Worker
  @spec perform(Oban.Job.t()) :: {:ok, map()} | {:error, term()}
  def perform(%Oban.Job{}) do
    Observability.span(
      [:retro_hex_chat, :chat, :rss_messages, :prune],
      %{},
      fn -> {:ok, RSSMessages.prune()} end,
      ResultMetadata.summary([:deleted])
    )
  end
end
