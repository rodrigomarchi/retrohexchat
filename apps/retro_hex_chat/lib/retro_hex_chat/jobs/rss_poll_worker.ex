defmodule RetroHexChat.Jobs.RSSPollWorker do
  @moduledoc """
  Durable RSS feed polling.

  Fetching and parsing happen outside the database lock. The decoded result is
  then applied against the latest bot row under `FOR UPDATE`, so a duplicate job
  cannot plan the same items from stale `seen` state.
  """

  use RetroHexChat.Jobs.OneJobPerKey,
    queue: :rss,
    max_attempts: 3,
    tags: ["bots", "rss"],
    keys: [:bot_id, :feed_id]

  use RetroHexChat.Jobs.Retry,
    timeout: :timer.minutes(5),
    cap_seconds: 30 * 60,
    step_seconds: 60

  alias RetroHexChat.Bots.Bot
  alias RetroHexChat.Bots.Capabilities.RSS
  alias RetroHexChat.Bots.Capabilities.RSS.Scheduler
  alias RetroHexChat.Bots.Capabilities.RSS.SeenItems
  alias RetroHexChat.Bots.Output
  alias RetroHexChat.Bots.Queries
  alias RetroHexChat.Bots.Server
  alias RetroHexChat.Jobs.BotCapability
  alias RetroHexChat.Net.HTTPRetry
  alias RetroHexChat.Observability

  require Logger

  @rss_capability "rss"
  @max_http_attempts 3

  @impl Oban.Worker
  @spec perform(Oban.Job.t()) :: :ok | {:cancel, String.t()} | {:error, term()}
  def perform(%Oban.Job{args: %{"bot_id" => bot_id, "feed_id" => feed_id}} = job) do
    Observability.span(
      [:retro_hex_chat, :bots, :rss, :poll],
      %{bot_id: bot_id, feed_id: feed_id, attempt: job_attempt(job)},
      fn -> do_perform(bot_id, feed_id, job) end,
      &poll_result_metadata/1
    )
  end

  @spec do_perform(integer(), String.t(), Oban.Job.t()) ::
          :ok | {:cancel, String.t()} | {:error, term()}
  defp do_perform(bot_id, feed_id, job) do
    Logger.debug("rss_poll_start bot_id=#{bot_id} feed_id=#{feed_id}")

    with {:ok, bot, feed} <- load_poll_target(bot_id, feed_id),
         fetch_result <- RSS.fetch_feed(feed),
         decoded <- RSS.decode_fetch_result(fetch_result, feed),
         {:ok, poll} <- persist_decoded_result(bot.id, feed_id, decoded),
         :ok <- deliver_poll(poll),
         :ok <- schedule_or_retry_after_fetch(poll, fetch_result, job) do
      Logger.info(log_line("rss_poll_stop", poll))
      :ok
    else
      {:cancel, reason} ->
        Logger.info(
          "rss_poll_cancel bot_id=#{bot_id} feed_id=#{feed_id} reason=#{log_value(reason)}"
        )

        {:cancel, reason}

      {:error, reason} ->
        Logger.warning(
          "rss_poll_error bot_id=#{bot_id} feed_id=#{feed_id} reason=#{log_value(reason)}"
        )

        {:error, reason}
    end
  end

  @spec load_poll_target(integer(), String.t()) :: {:ok, Bot.t(), map()} | {:cancel, String.t()}
  defp load_poll_target(bot_id, feed_id) do
    case Queries.get_bot(bot_id) do
      nil ->
        {:cancel, "bot not found"}

      %Bot{enabled: false} ->
        {:cancel, "bot disabled"}

      %Bot{} = bot ->
        with {:ok, rss_config} <- BotCapability.enabled_config(bot, @rss_capability),
             {:ok, feed} <- find_feed(rss_config, feed_id) do
          Observability.set_current_span_attributes(%{
            bot: bot.nickname,
            channel: feed["channel"],
            feed_url: feed["url"]
          })

          Logger.debug(
            "rss_poll_target bot_id=#{bot.id} bot=#{bot.nickname} feed_id=#{feed_id} " <>
              "channel=#{feed["channel"]} url=#{feed["url"]}"
          )

          {:ok, bot, feed}
        end
    end
  end

  @spec persist_decoded_result(integer(), String.t(), RSS.decoded_feed_result()) ::
          {:ok, map()} | {:cancel, String.t()} | {:error, term()}
  defp persist_decoded_result(bot_id, feed_id, decoded) do
    Queries.transact_locked(bot_id, &apply_under_lock(&1, feed_id, decoded))
  end

  @spec apply_under_lock(Bot.t(), String.t(), RSS.decoded_feed_result()) ::
          {:ok, map()} | {:cancel, String.t()} | {:error, term()}
  defp apply_under_lock(bot, feed_id, decoded) do
    with {:ok, rss_config} <- BotCapability.enabled_config(bot, @rss_capability),
         # Under the bot's lock, before anything reads what was seen: a list a
         # previous release kept in the config moves to its table first.
         rss_config = SeenItems.absorb_legacy_config(bot.id, rss_config),
         {:ok, feed} <- find_feed(rss_config, feed_id) do
      first_sight? = not SeenItems.any?(bot.id, feed_id)
      state = RSS.init_state(rss_config)
      {planned, new_state} = RSS.apply_decoded_result(feed, decoded, state, rss_config, bot.id)
      summary = poll_summary(bot.id, feed, decoded, planned, new_state, first_sight?)

      case persist_rss_state(bot, rss_config, new_state) do
        {:ok, updated_bot} ->
          Observability.set_current_span_attributes(summary)

          {:ok,
           %{
             bot: updated_bot,
             channel: feed["channel"],
             feed_id: feed_id,
             feed_url: feed["url"],
             planned: planned,
             poll_interval_ms: new_state.poll_interval_ms,
             summary: summary
           }}

        {:error, reason} ->
          {:error, reason}
      end
    else
      {:cancel, reason} -> {:cancel, reason}
    end
  end

  @spec find_feed(map(), String.t()) :: {:ok, map()} | {:cancel, String.t()}
  defp find_feed(rss_config, feed_id) do
    rss_config
    |> RSS.init_state()
    |> Map.fetch!(:feeds)
    |> Enum.find(&(&1["id"] == feed_id))
    |> case do
      nil -> {:cancel, "feed removed"}
      feed -> {:ok, feed}
    end
  end

  @spec persist_rss_state(Bot.t(), map(), map()) :: {:ok, Bot.t()} | {:error, term()}
  defp persist_rss_state(bot, rss_config, new_state) do
    updated_rss = Map.merge(rss_config, %{"feeds" => new_state.feeds})
    capabilities = Map.put(bot.capabilities || %{}, @rss_capability, updated_rss)

    case Queries.update_bot(bot, %{capabilities: capabilities}) do
      {:ok, updated_bot} -> {:ok, updated_bot}
      {:error, changeset} -> {:error, changeset}
    end
  end

  @spec deliver_poll(map()) :: :ok | {:error, term()}
  defp deliver_poll(%{planned: :ignore, bot: bot}) do
    sync_running_bot(bot)
  end

  defp deliver_poll(%{planned: planned, bot: bot, channel: channel}) do
    sync_running_bot(bot)

    case RSS.format_planned_result(planned) do
      {:multi_output, outputs} ->
        result = Output.send_many(channel, bot.nickname, outputs)

        Logger.debug(
          "rss_poll_deliver bot=#{bot.nickname} channel=#{channel} count=#{length(outputs)}"
        )

        result
    end
  end

  @spec sync_running_bot(Bot.t()) :: :ok
  defp sync_running_bot(bot) do
    Server.sync_capabilities(bot.nickname, bot.capabilities)
  catch
    :exit, _reason -> :ok
  end

  @spec schedule_next_poll(map()) :: :ok | {:error, term()}
  defp schedule_next_poll(
         %{bot: %Bot{id: bot_id}, feed_id: feed_id, poll_interval_ms: delay_ms} = poll
       ) do
    Scheduler.schedule_follow_up_poll(
      bot_id,
      feed_id,
      RSS.jitter(next_delay(poll, delay_ms))
    )
  end

  # A poll that could not read the feed has nothing to drain, so it waits its
  # interval — longer, the more often it has failed in a row.
  #
  # A poll that left items behind is not finished, so it does not wait out the
  # feed's interval — the ceiling exists to pace delivery, not to postpone it.
  # Without this a hundred-item page would trickle out over days.
  @spec next_delay(map(), non_neg_integer()) :: non_neg_integer()
  defp next_delay(%{summary: %{poll_status: "feed_error", failures: failures}}, delay_ms),
    do: RSS.retry_delay_ms(delay_ms, failures)

  defp next_delay(%{summary: %{pending_count: pending}}, delay_ms) when pending > 0 do
    min(RSS.drain_interval_ms(), delay_ms)
  end

  defp next_delay(_poll, delay_ms), do: delay_ms

  @spec schedule_or_retry_after_fetch(map(), RSS.Fetcher.result(), Oban.Job.t()) ::
          :ok | {:error, term()}
  defp schedule_or_retry_after_fetch(poll, fetch_result, job) do
    case retryable_fetch_error(fetch_result) do
      nil -> schedule_next_poll(poll)
      reason -> maybe_retry_fetch_error(poll, reason, job)
    end
  end

  @spec maybe_retry_fetch_error(map(), term(), Oban.Job.t()) :: :ok | {:error, term()}
  defp maybe_retry_fetch_error(poll, reason, job) do
    attempt = job_attempt(job)
    max_attempts = job_max_attempts(job)

    if attempt < max_attempts do
      Logger.warning(
        "rss_poll_retry bot_id=#{poll.bot.id} feed_id=#{poll.feed_id} reason=#{log_value(reason)} attempt=#{attempt}"
      )

      {:error, reason}
    else
      schedule_next_poll(poll)
    end
  end

  @spec retryable_fetch_error(RSS.Fetcher.result()) :: term() | nil
  defp retryable_fetch_error({:error, reason}) do
    if HTTPRetry.retryable?(reason), do: reason
  end

  defp retryable_fetch_error(_fetch_result), do: nil

  @spec job_attempt(Oban.Job.t()) :: pos_integer()
  defp job_attempt(%Oban.Job{attempt: attempt}) when is_integer(attempt) and attempt > 0,
    do: attempt

  defp job_attempt(_job), do: 1

  @spec job_max_attempts(Oban.Job.t()) :: pos_integer()
  defp job_max_attempts(%Oban.Job{max_attempts: max_attempts})
       when is_integer(max_attempts) and max_attempts > 0 do
    min(max_attempts, @max_http_attempts)
  end

  defp job_max_attempts(_job), do: @max_http_attempts

  @spec poll_summary(
          integer(),
          map(),
          RSS.decoded_feed_result(),
          RSS.planned_result(),
          map(),
          boolean()
        ) :: map()
  defp poll_summary(bot_id, feed, decoded, planned, new_state, first_sight?) do
    published_count = published_count(planned)
    source_item_count = decoded_item_count(decoded)
    status = poll_status(first_sight?, decoded, published_count, source_item_count)
    updated_feed = Enum.find(new_state.feeds, &(&1["id"] == feed["id"])) || feed

    %{
      channel: feed["channel"],
      feed_url: feed["url"],
      poll_status: status,
      source_item_count: source_item_count,
      published_count: published_count,
      seen_count: SeenItems.count(bot_id, feed["id"]),
      pending_count: updated_feed["pending"] || 0,
      failures: updated_feed["failures"] || 0,
      next_poll_ms: new_state.poll_interval_ms,
      last_error: updated_feed["last_error"]
    }
  end

  @spec poll_status(boolean(), RSS.decoded_feed_result(), non_neg_integer(), non_neg_integer()) ::
          String.t()
  defp poll_status(_first_sight?, {:error, _reason}, _published_count, _source_item_count),
    do: "feed_error"

  defp poll_status(_first_sight?, {:not_modified}, _published_count, _source_item_count),
    do: "not_modified"

  defp poll_status(_first_sight?, _decoded, published_count, _source_item_count)
       when published_count > 0,
       do: "published"

  defp poll_status(first_sight?, _decoded, _published_count, source_item_count) do
    if first_sight? and source_item_count > 0 do
      "seeded_baseline"
    else
      "no_new_items"
    end
  end

  @spec decoded_item_count(RSS.decoded_feed_result()) :: non_neg_integer()
  defp decoded_item_count({:ok, %{items: items}, _headers}) when is_list(items), do: length(items)
  defp decoded_item_count(_decoded), do: 0

  @spec published_count(RSS.planned_result()) :: non_neg_integer()
  defp published_count({:items, items, _feed_title}), do: length(items)
  defp published_count(:ignore), do: 0

  @spec poll_result_metadata(:ok | {:cancel, term()} | {:error, term()}) :: map()
  defp poll_result_metadata(:ok), do: %{result: "ok"}
  defp poll_result_metadata({:cancel, reason}), do: %{result: "cancel", reason: log_value(reason)}
  defp poll_result_metadata({:error, reason}), do: %{result: "error", reason: log_value(reason)}

  @spec log_line(String.t(), map()) :: String.t()
  defp log_line(event, poll) do
    summary = Map.get(poll, :summary, %{})
    bot = poll.bot

    [
      event,
      "bot_id=#{bot.id}",
      "bot=#{bot.nickname}",
      "feed_id=#{poll.feed_id}",
      "channel=#{poll.channel}",
      "url=#{poll.feed_url}",
      "status=#{Map.get(summary, :poll_status)}",
      "source_items=#{Map.get(summary, :source_item_count)}",
      "published=#{Map.get(summary, :published_count)}",
      "seen=#{Map.get(summary, :seen_count)}",
      "pending=#{Map.get(summary, :pending_count)}",
      "failures=#{Map.get(summary, :failures)}",
      "next_poll_ms=#{Map.get(summary, :next_poll_ms)}",
      "last_error=#{log_value(Map.get(summary, :last_error))}"
    ]
    |> Enum.join(" ")
  end

  @spec log_value(term()) :: String.t()
  defp log_value(nil), do: "none"
  defp log_value(value) when is_binary(value), do: value |> String.replace(~r/\s+/, "_")
  defp log_value(value) when is_atom(value), do: Atom.to_string(value)
  defp log_value(value), do: value |> inspect() |> String.replace(~r/\s+/, "_")
end
