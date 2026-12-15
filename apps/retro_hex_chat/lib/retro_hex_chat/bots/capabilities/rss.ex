defmodule RetroHexChat.Bots.Capabilities.RSS do
  @moduledoc """
  RSS/Atom feed reader capability. Polls feeds and posts new items to channels.

  Commands:
  - `!Bot rss add <url> <#channel>` — add a feed
  - `!Bot rss list` — list feeds
  - `!Bot rss remove <id>` — remove a feed
  - `!Bot rss check <id>` — force check now
  """
  use Gettext, backend: RetroHexChat.Gettext

  use RetroHexChat.Bots.Capability

  alias RetroHexChat.Bots.Capabilities.RSS.FeedParser
  alias RetroHexChat.Bots.Capabilities.RSS.Fetcher
  alias RetroHexChat.Bots.Capabilities.RSS.Scheduler
  alias RetroHexChat.Bots.Capabilities.RSS.SeenItems
  alias RetroHexChat.Bots.Capability
  alias RetroHexChat.Bots.Feeds
  alias RetroHexChat.Bots.Policy
  alias RetroHexChat.Scraper
  alias RetroHexChat.Scraper.Card
  alias RetroHexChat.Scraper.Markup
  alias RetroHexChat.Text

  require Logger

  @impl true
  @spec name() :: atom()
  def name, do: :rss

  @impl true
  @spec description() :: String.t()
  def description, do: dgettext("bots", "RSS feed reader that posts updates to channels")

  # The feed list has to outlive a deploy, or the bot forgets its feeds. What
  # each feed has already shown outlives it too, in `RSS.SeenItems`.
  @impl true
  @spec durable_keys() :: [atom()]
  def durable_keys, do: [:feeds]

  @parse_timeout_ms 20_000

  # How many items one poll announces. A feed page is not a burst budget: a
  # first read of a busy newsroom carries a hundred items, and delivering them
  # together auto-ignored the wire bots for every reader counting. What does not
  # fit is not dropped — it stays unseen and the next batch takes it, which is
  # why a remainder schedules a follow-up in minutes rather than waiting out the
  # feed's whole interval.
  @default_max_items_per_poll 10
  # How soon a feed with a backlog comes back for the rest.
  @drain_interval_ms :timer.seconds(45)
  # A feed that keeps failing is asked less often: twice, four times, then at
  # most eight times its interval, and never less than once a day.
  @max_failure_backoff 8
  @max_retry_delay_ms :timer.hours(24)

  @type decoded_feed_result ::
          {:ok, FeedParser.feed_info(), Fetcher.headers()}
          | {:not_modified}
          | {:error, String.t()}
  @type planned_result :: :ignore | {:items, [FeedParser.feed_item()], String.t() | nil}

  @impl true
  @spec init_state(map()) :: map()
  def init_state(config) do
    feeds = Map.get(config, "feeds", [])
    poll_interval_ms = Map.get(config, "poll_interval_min", 30) * 60 * 1000

    %{
      feeds: Enum.map(feeds, &normalize_feed/1),
      poll_interval_ms: poll_interval_ms
    }
  end

  # A list of seen items a previous release kept inside the feed is never held
  # here: it belongs to `RSS.SeenItems`, which takes it on the feed's next poll.
  @spec normalize_feed(map()) :: map()
  defp normalize_feed(feed) do
    Map.merge(
      %{
        "etag" => nil,
        "last_modified" => nil,
        "title" => nil,
        "last_error" => nil,
        "last_polled_at" => nil
      },
      Map.drop(feed, ["seen", "last_seen_link"])
    )
  end

  @impl true
  @spec init_timers(map(), atom(), map(), map()) :: map()
  # A feed that has never been polled is fetched almost at once so provisioning
  # publishes the current page and records it as history. Feeds already running
  # keep their cadence.
  @first_poll_delay_ms 3_000

  def init_timers(server_state, _cap_name, config, cap_state) do
    interval = Map.get(config, "poll_interval_min", 30) * 60 * 1000

    Enum.each(cap_state.feeds, fn feed ->
      delay = jitter(if feed["last_polled_at"], do: interval, else: @first_poll_delay_ms)

      case Scheduler.schedule_poll(server_state.bot_id, feed["id"], delay) do
        :ok ->
          :ok

        {:error, reason} ->
          Logger.warning("RSS poll schedule failed for #{feed["id"]}: #{inspect(reason)}")
      end
    end)

    server_state
  end

  @impl true
  @spec handle_message(String.t(), String.t(), RetroHexChat.Bots.Capability.bot_context()) ::
          RetroHexChat.Bots.Capability.capability_result()
  def handle_message(content, _author, ctx) do
    state = ctx.capability_state
    config = ctx.config

    case parse_command(content, ctx) do
      {:rss, "list"} ->
        if_admin(ctx, fn -> handle_list(state) end)

      {:rss, "add " <> rest} ->
        if_admin(ctx, fn -> handle_add(rest, state, ctx) end)

      {:rss, "remove " <> id} ->
        if_admin(ctx, fn -> handle_remove(String.trim(id), state, ctx) end)

      {:rss, "check " <> id} ->
        if_admin(ctx, fn -> handle_check(String.trim(id), state, config, ctx) end)

      # A subcommand this capability does not have, or none at all.
      _other ->
        :ignore
    end
  end

  # A bot's feed list is server configuration, not channel furniture. Changing it
  # points the server's own HTTP client at a URL somebody chose and aims the
  # output at a channel they may not even be in; reading it hands back every
  # address the server has been told to fetch. Both belong to whoever runs the
  # server — not to whoever happens to hold ops in the room the bot is sitting in.
  @spec if_admin(map(), (-> RetroHexChat.Bots.Capability.capability_result())) ::
          RetroHexChat.Bots.Capability.capability_result()
  defp if_admin(ctx, fun) do
    if Policy.admin?(Map.get(ctx, :author)) do
      fun.()
    else
      {:reply, dgettext("bots", "Only server administrators can manage feeds.")}
    end
  end

  @impl true
  @spec handle_timer(term(), map(), RetroHexChat.Bots.Capability.bot_context()) ::
          {RetroHexChat.Bots.Capability.capability_result(), map()}
  def handle_timer(%{type: :poll, feed_id: feed_id}, state, ctx) do
    poll_feed(feed_id, state, ctx.config, ctx.bot_id)
  end

  def handle_timer(_payload, state, _ctx), do: {:ignore, state}

  @impl true
  @spec reschedule_delay(map(), map()) :: :no_reschedule
  def reschedule_delay(_payload, _cap_state), do: :no_reschedule

  @impl true
  @spec default_config() :: map()
  def default_config do
    %{
      "enabled" => true,
      "feeds" => [],
      "poll_interval_min" => 30,
      "max_feeds" => 5,
      "max_items_per_poll" => @default_max_items_per_poll
    }
  end

  @impl true
  @spec commands() :: [%{trigger: String.t(), description: String.t()}]
  # ex_dna:disable-for-next-line a capability's command list: literal gettext data
  def commands do
    [
      %{trigger: "rss add", description: dgettext("bots", "Add an RSS feed")},
      %{trigger: "rss list", description: dgettext("bots", "List RSS feeds")},
      %{trigger: "rss remove", description: dgettext("bots", "Remove an RSS feed")},
      %{trigger: "rss check", description: dgettext("bots", "Force check a feed now")}
    ]
  end

  # ── Command Parsing ──

  @spec parse_command(String.t(), Capability.bot_context()) :: {:rss, String.t()} | :ignore
  # ex_dna:disable-for-next-line a capability's own command word and list texts
  defp parse_command(content, ctx) do
    case Capability.subcommand(content, ctx, "rss") do
      {:ok, sub} -> {:rss, Capability.downcase_verb(sub)}
      :error -> :ignore
    end
  end

  # ── Handlers ──

  @spec handle_list(map()) :: RetroHexChat.Bots.Capability.capability_result()
  defp handle_list(state) do
    Capability.list_reply(
      state.feeds,
      dgettext("bots", "No RSS feeds configured."),
      dgettext("bots", "RSS Feeds:"),
      fn f ->
        dgettext("bots", "  %{id} | %{title} | %{channel} | %{url}",
          id: f["id"],
          title: f["title"] || dgettext("bots", "(untitled)"),
          channel: f["channel"],
          url: Text.truncate(f["url"], 40)
        )
      end
    )
  end

  @spec handle_add(String.t(), map(), map()) :: RetroHexChat.Bots.Capability.capability_result()
  defp handle_add(rest, state, ctx) do
    case String.split(rest, " ", parts: 2) do
      [url, channel] -> add_feed(url, channel, state, ctx)
      [_url] -> {:reply, dgettext("bots", "Missing channel. Usage: rss add <url> <#channel>")}
      _ -> {:reply, dgettext("bots", "Usage: rss add <url> <#channel>")}
    end
  end

  @spec add_feed(String.t(), String.t(), map(), map()) ::
          RetroHexChat.Bots.Capability.capability_result()
  defp add_feed(url, channel, state, ctx) do
    request = %{
      bot_name: ctx.bot_name,
      joined_channels: Map.get(ctx, :joined_channels, []),
      feeds: state.feeds,
      max_feeds: Feeds.max_feeds(ctx.config)
    }

    case Feeds.build(request, url, channel) do
      {:ok, feed} ->
        {:reply,
         dgettext("bots", "Feed '%{id}' added: %{url} → %{channel}",
           id: feed["id"],
           url: feed["url"],
           channel: feed["channel"]
         ), %{state | feeds: state.feeds ++ [feed]}}

      {:error, reason} ->
        {:reply, reason}
    end
  end

  @spec handle_remove(String.t(), map(), map()) ::
          RetroHexChat.Bots.Capability.capability_result()
  defp handle_remove(id, state, ctx) do
    if find_feed(state.feeds, id) do
      new_feeds = Enum.reject(state.feeds, &(&1["id"] == id))
      Scheduler.cancel_poll(Map.get(ctx, :bot_id), id)
      SeenItems.forget(Map.get(ctx, :bot_id), id)
      {:reply, dgettext("bots", "Feed '%{id}' removed.", id: id), %{state | feeds: new_feeds}}
    else
      {:reply, dgettext("bots", "Feed '%{id}' not found.", id: id)}
    end
  end

  @spec handle_check(String.t(), map(), map(), map()) ::
          RetroHexChat.Bots.Capability.capability_result()
  # A forced check is a poll that happens now, so it must publish what it finds.
  # Reporting "new items found" and dropping the headlines marked them as seen
  # without anyone having seen them — the news was consumed and could never
  # arrive, not even on the next scheduled poll.
  defp handle_check(id, state, config, %{channel: channel} = ctx) do
    case find_feed(state.feeds, id) do
      nil ->
        {:reply, dgettext("bots", "Feed '%{id}' not found.", id: id)}

      %{"channel" => target} when target != channel ->
        # Publishing here would put the feed's items in the wrong room. Leave
        # them for the scheduled poll rather than consume them out of sight.
        {:reply,
         dgettext("bots", "Feed '%{id}' posts to %{channel}. Ask there to check it.",
           id: id,
           channel: target
         )}

      _feed ->
        case poll_feed(id, state, config, ctx.bot_id) do
          {{:multi_output, outputs}, new_state} ->
            {:multi_output, outputs, new_state}

          {:ignore, new_state} ->
            # Keep the state: it carries when the poll ran and why it failed.
            {:reply, dgettext("bots", "Feed '%{id}' checked. Nothing new.", id: id), new_state}
        end
    end
  end

  # ── Polling ──

  @spec poll_feed(String.t(), map(), map(), integer()) ::
          {RetroHexChat.Bots.Capability.capability_result(), map()}
  def poll_feed(feed_id, state, config, bot_id) do
    case find_feed(state.feeds, feed_id) do
      nil ->
        {:ignore, state}

      feed ->
        decoded = feed |> fetch_feed() |> decode_fetch_result(feed)
        {planned, new_state} = apply_decoded_result(feed, decoded, state, config, bot_id)
        {format_planned_result(planned), new_state}
    end
  end

  # Items left behind by the per-poll ceiling are on the page the feed last
  # sent, and that page is not kept. Asking only for changes would get a 304
  # and nothing to drain from, so a feed with a backlog asks for the page.
  @spec fetch_feed(map()) :: Fetcher.result()
  def fetch_feed(feed) do
    if (feed["pending"] || 0) > 0 do
      Fetcher.impl().fetch(feed["url"], nil, nil)
    else
      Fetcher.impl().fetch(feed["url"], feed["etag"], feed["last_modified"])
    end
  end

  @spec decode_fetch_result(Fetcher.result(), map()) :: decoded_feed_result()
  def decode_fetch_result({:ok, xml, headers}, _feed) do
    case parse_feed(xml) do
      {:ok, feed_info} ->
        {:ok, feed_info, headers}

      {:error, reason} ->
        {:error, "unreadable feed: #{inspect(reason)}"}
    end
  end

  def decode_fetch_result({:not_modified}, _feed), do: {:not_modified}

  def decode_fetch_result({:error, reason}, feed) do
    Logger.warning("RSS fetch error for #{feed["url"]}: #{inspect(reason)}")
    {:error, describe_error(reason)}
  end

  @doc """
  What a poll's result means for the feed: the items to announce, and the
  feed's state after it. Records in `RSS.SeenItems` what the page showed.
  """
  @spec apply_decoded_result(map(), decoded_feed_result(), map(), map(), integer()) ::
          {planned_result(), map()}
  def apply_decoded_result(feed, {:ok, feed_info, headers}, state, config, bot_id) do
    max_items = Map.get(config, "max_items_per_poll", @default_max_items_per_poll)
    publish(feed, feed_info, headers, state, max_items, bot_id)
  end

  # No page to look at, so nothing on it can be said to have gone: the feed
  # keeps everything it remembers, however long it stays quiet or down.
  def apply_decoded_result(feed, {:not_modified}, state, _config, bot_id) do
    SeenItems.renew_feed(bot_id, feed["id"])
    {:ignore, note_poll(state, feed, nil)}
  end

  def apply_decoded_result(feed, {:error, reason}, state, _config, bot_id) do
    SeenItems.renew_feed(bot_id, feed["id"])
    {:ignore, note_poll(state, feed, reason)}
  end

  @spec format_planned_result(planned_result()) ::
          RetroHexChat.Bots.Capability.capability_result()
  def format_planned_result(:ignore), do: :ignore

  def format_planned_result({:items, items, feed_title}),
    do: {:multi_output, format_items(items, feed_title)}

  @spec parse_feed(String.t()) :: {:ok, FeedParser.feed_info()} | {:error, term()}
  defp parse_feed(xml) do
    task = Task.async(fn -> FeedParser.parse(xml) end)

    case Task.yield(task, @parse_timeout_ms) || Task.shutdown(task, :brutal_kill) do
      {:ok, result} -> result
      {:exit, reason} -> {:error, reason}
      nil -> {:error, :timeout}
    end
  end

  @spec publish(map(), FeedParser.feed_info(), map(), map(), integer(), integer()) ::
          {planned_result(), map()}
  defp publish(feed, feed_info, headers, state, max_items, bot_id) do
    page = Enum.map(feed_info.items, &identity/1)
    seen = SeenItems.known(bot_id, feed["id"], page)
    {to_post, posted} = plan_publication(seen, feed_info.items, max_items)
    pending = pending_count(seen, feed_info.items, length(to_post))

    # What is still on the page is renewed, and the batch joins it. What the
    # ceiling left out stays unseen, so the next poll takes it.
    still_on_page = page |> Enum.filter(&MapSet.member?(seen, &1)) |> Enum.reverse()
    SeenItems.remember(bot_id, feed["id"], still_on_page ++ posted)

    updated =
      feed
      |> Map.put("title", feed_info.title || feed["title"])
      |> Map.put("etag", headers[:etag])
      |> Map.put("last_modified", headers[:last_modified])
      # `pending` is what tells the worker to come back soon.
      |> Map.put("pending", pending)
      |> Map.put("last_polled_at", DateTime.utc_now() |> DateTime.to_iso8601())
      |> Map.put("last_error", nil)
      |> Map.put("failures", 0)

    new_state = update_feed(state, feed["id"], updated)

    if to_post == [] do
      {:ignore, new_state}
    else
      {{:items, to_post, updated["title"]}, new_state}
    end
  end

  @doc """
  Decides what to announce, given what has already been announced.

  Pure on purpose: this is the whole "only new items, never twice" rule, and it
  is worth testing without a network in the way.

    * An item is recognised by identity, not by position, so a feed that pins a
      post to the top or reorders on update cannot make old news look new.
    * Only what is actually posted is marked seen, so the per-poll ceiling
      drains across later polls instead of losing items. That holds for the
      first sight of a feed too: a page of a hundred leaves ninety unseen and
      the follow-up poll takes the next ten.
    * Oldest first, so a backlog drains in the order it was published rather
      than newest-first and backwards.

  The first sight used to be a separate rule — announce the newest few, then
  mark the *whole page* seen so a restart would not replay it. That silently
  discarded everything the ceiling excluded, which only looked harmless while
  the ceiling was ten thousand. Marking just the batch makes the two cases the
  same rule, and a restart mid-drain resumes instead of replaying.

  Returns `{items_to_post, identities_to_remember}`, oldest first.
  """
  @spec plan_publication(Enumerable.t(String.t()), [FeedParser.feed_item()], pos_integer()) ::
          {[FeedParser.feed_item()], [String.t()]}
  def plan_publication(seen, items, max_items) do
    batch =
      items
      |> Enum.reject(&(identity(&1) in seen))
      |> Enum.reverse()
      |> Enum.take(max_items)

    {batch, Enum.map(batch, &identity/1)}
  end

  @doc """
  How many unseen items this poll is leaving behind.

  Drives the follow-up: a feed with a backlog comes back in seconds rather than
  waiting out its whole interval, so "publish everything" stays true without
  publishing everything at once.
  """
  @spec pending_count(Enumerable.t(String.t()), [FeedParser.feed_item()], non_neg_integer()) ::
          non_neg_integer()
  def pending_count(seen, items, published_count) do
    unseen = Enum.count(items, &(identity(&1) not in seen))
    max(unseen - published_count, 0)
  end

  @doc "How soon a feed with a backlog should be polled again."
  @spec drain_interval_ms() :: pos_integer()
  def drain_interval_ms, do: @drain_interval_ms

  @doc """
  How long a feed waits after its `failures`-th failure in a row: its interval
  the first time, then twice, four and at most eight times as long, capped at a
  day. A host that refuses or never answers is not asked every few minutes.
  """
  @spec retry_delay_ms(non_neg_integer(), non_neg_integer()) :: non_neg_integer()
  def retry_delay_ms(interval_ms, failures) when failures <= 1, do: interval_ms

  def retry_delay_ms(interval_ms, failures) do
    factor = min(Integer.pow(2, failures - 1), @max_failure_backoff)
    min(interval_ms * factor, max(@max_retry_delay_ms, interval_ms))
  end

  @doc """
  Spreads a delay by up to a tenth, so feeds sharing an interval drift apart.

  The interval is configured per bot, so a bot's feeds share a number and come
  due together, and provisioning gave 132 feeds the same twenty minutes. Worse,
  a restart reschedules every feed from the same instant, so each deploy
  realigns whatever had drifted apart — which is why this belongs on the boot
  path and not only on the follow-up.

  A cohort is what exhausted the file descriptors, and it is what puts several
  feeds of one bot on a reader's flood counter at the same moment. A tenth
  breaks the alignment within a poll or two and is small enough that no feed's
  cadence visibly changes.
  """
  @spec jitter(non_neg_integer()) :: non_neg_integer()
  def jitter(delay_ms) when delay_ms > 0 do
    spread = max(div(delay_ms, 10), 1)
    delay_ms - div(spread, 2) + :rand.uniform(spread + 1) - 1
  end

  def jitter(delay_ms), do: delay_ms

  # An item's identity: its guid when the feed publishes one, its link otherwise.
  # Comparing identities rather than walking down from the newest makes the check
  # immune to feeds that pin an item to the top or reorder on update.
  @spec identity(FeedParser.feed_item()) :: String.t()
  defp identity(item) do
    case Map.get(item, :guid) do
      guid when is_binary(guid) and guid != "" -> guid
      _ -> item.link || item.title
    end
  end

  @spec describe_error(term()) :: String.t()
  defp describe_error({:http_status, status}) when is_integer(status),
    do: dgettext("bots", "HTTP %{status}", status: status)

  defp describe_error({:blocked, reason}), do: reason
  defp describe_error(%{reason: reason}), do: inspect(reason)
  defp describe_error(reason) when is_binary(reason), do: reason
  defp describe_error(reason), do: inspect(reason)

  # A 304 is the feed answering; only an error counts towards backing off.
  @spec note_poll(map(), map(), String.t() | nil) :: map()
  defp note_poll(state, feed, error) do
    failures = if error, do: (feed["failures"] || 0) + 1, else: 0

    updated =
      feed
      |> Map.put("last_polled_at", DateTime.utc_now() |> DateTime.to_iso8601())
      |> Map.put("last_error", error)
      |> Map.put("failures", failures)

    update_feed(state, feed["id"], updated)
  end

  @preview_max_concurrency 8
  @preview_fetch_timeout_ms 20_000
  @feed_card_excerpt_length 360

  @spec format_items([FeedParser.feed_item()], String.t() | nil) :: [map()]
  defp format_items(items, feed_title) do
    items
    |> Enum.zip(fetch_preview_metadata(items))
    |> Enum.map(fn {item, metadata} ->
      %{
        delivery: "public",
        content: format_item(item, feed_title, metadata),
        content_format: "markdown",
        origin: "rss"
      }
    end)
  end

  # The bot does not read these pages itself: it asks the archive. A feed that
  # republishes a link, a second feed carrying the same article, and a link
  # somebody already pasted in a channel all resolve from the same store, so the
  # publisher is visited only for the ones nobody has read yet.
  @spec fetch_preview_metadata([FeedParser.feed_item()]) :: [Scraper.Client.metadata()]
  defp fetch_preview_metadata(items) do
    items
    |> Task.async_stream(
      fn item ->
        Scraper.fetch(item.link,
          metadata_hints: feed_item_metadata_hints(item),
          thumbnail: :sync,
          timeout: @preview_fetch_timeout_ms
        )
      end,
      max_concurrency: @preview_max_concurrency,
      ordered: true,
      on_timeout: :kill_task,
      timeout: @preview_fetch_timeout_ms
    )
    |> Enum.map(fn
      {:ok, {:ok, page}} -> Scraper.Client.to_metadata(page)
      {:ok, {:error, _reason}} -> %{}
      {:error, _reason} -> %{}
      {:exit, _reason} -> %{}
    end)
  end

  @spec feed_item_metadata_hints(FeedParser.feed_item()) :: Scraper.Client.metadata_hints()
  defp feed_item_metadata_hints(item) do
    published_at = feed_item_published_at(item)

    %{}
    |> maybe_put_hint(:title, Map.get(item, :title))
    |> maybe_put_hint(:description, Map.get(item, :description))
    |> maybe_put_hint(:content_text, Map.get(item, :content_text))
    |> maybe_put_hint(:author, Map.get(item, :author))
    |> maybe_put_hint(:published_at, published_at)
    |> maybe_put_hint(:tags, Map.get(item, :categories))
    |> maybe_put_hint(:feed_item, feed_item_raw_hints(item, published_at))
    |> maybe_put_hint(:image, Map.get(item, :image_url))
    |> maybe_put_hint(:image_alt, Map.get(item, :image_alt))
    |> maybe_put_hint(:image_source, Map.get(item, :image_source))
  end

  @spec maybe_put_hint(map(), atom(), term()) :: map()
  defp maybe_put_hint(map, _key, nil), do: map
  defp maybe_put_hint(map, _key, ""), do: map
  defp maybe_put_hint(map, _key, []), do: map
  defp maybe_put_hint(map, _key, value) when value == %{}, do: map
  defp maybe_put_hint(map, key, value), do: Map.put(map, key, value)

  @spec feed_item_raw_hints(FeedParser.feed_item(), DateTime.t() | nil) :: map()
  defp feed_item_raw_hints(item, published_at) do
    %{}
    |> maybe_put_raw_hint("title", Map.get(item, :title))
    |> maybe_put_raw_hint("link", Map.get(item, :link))
    |> maybe_put_raw_hint("guid", Map.get(item, :guid))
    |> maybe_put_raw_hint("published", Map.get(item, :published))
    |> maybe_put_raw_hint("published_at", iso8601(published_at))
    |> maybe_put_raw_hint("description", Map.get(item, :description))
    |> maybe_put_raw_hint("content_text", Map.get(item, :content_text))
    |> maybe_put_raw_hint("author", Map.get(item, :author))
    |> maybe_put_raw_hint("categories", Map.get(item, :categories))
    |> maybe_put_raw_hint("image_url", Map.get(item, :image_url))
    |> maybe_put_raw_hint("image_alt", Map.get(item, :image_alt))
    |> maybe_put_raw_hint("image_source", Map.get(item, :image_source))
  end

  @spec maybe_put_raw_hint(map(), String.t(), term()) :: map()
  defp maybe_put_raw_hint(map, _key, nil), do: map
  defp maybe_put_raw_hint(map, _key, ""), do: map
  defp maybe_put_raw_hint(map, _key, []), do: map
  defp maybe_put_raw_hint(map, key, value), do: Map.put(map, key, value)

  @spec iso8601(DateTime.t() | nil) :: String.t() | nil
  defp iso8601(%DateTime{} = datetime), do: DateTime.to_iso8601(datetime)
  defp iso8601(_datetime), do: nil

  @doc """
  A feed item as one Markdown card.

  Public so the shape can be asserted on directly: this is the house style for
  every RSS bot, not a per-bot decision, and it is the part a reader actually
  meets. The shape itself belongs to `Scraper.Card`, which renders the same card
  for a link pasted into a conversation.

  A feed item is a message on its own, so it always produces a card: where a
  pasted link with no title is left as a plain link, an item with no title is
  published under a placeholder rather than dropped.
  """
  @spec format_item(FeedParser.feed_item(), String.t() | nil, Scraper.Client.metadata() | nil) ::
          String.t()
  def format_item(item, feed_title, metadata \\ nil) do
    metadata = merge_card_metadata(metadata || %{}, feed_item_card_metadata(item))

    Card.markdown(metadata,
      fallback_title: item_title(item),
      fallback_source: source_label(feed_title),
      image_policy: :cached,
      url: item.link
    )
  end

  @spec item_title(FeedParser.feed_item()) :: String.t()
  defp item_title(%{title: title}) when is_binary(title) and title != "", do: title
  defp item_title(_item), do: dgettext("bots", "(no title)")

  @spec feed_item_card_metadata(FeedParser.feed_item()) :: Scraper.Client.metadata()
  defp feed_item_card_metadata(item) do
    content_text = Map.get(item, :content_text)

    %{}
    |> maybe_put_hint(:description, Map.get(item, :description) || excerpt(content_text))
    |> maybe_put_hint(:author, Scraper.Client.byline(Map.get(item, :author)))
    |> maybe_put_hint(:published_at, feed_item_published_at(item))
    |> maybe_put_hint(:tags, Map.get(item, :categories))
    |> maybe_put_hint(:word_count, Text.word_count(content_text))
  end

  @spec merge_card_metadata(Scraper.Client.metadata(), Scraper.Client.metadata()) ::
          Scraper.Client.metadata()
  defp merge_card_metadata(page_metadata, feed_metadata) do
    Map.merge(feed_metadata, page_metadata, fn _key, feed_value, page_value ->
      present_metadata_value(page_value) || feed_value
    end)
  end

  @spec present_metadata_value(term()) :: term() | nil
  defp present_metadata_value(value) when is_binary(value) do
    if String.trim(value) == "", do: nil, else: value
  end

  defp present_metadata_value(value) when is_list(value),
    do: if(value == [], do: nil, else: value)

  defp present_metadata_value(nil), do: nil
  defp present_metadata_value(value), do: value

  @spec excerpt(String.t() | nil) :: String.t() | nil
  defp excerpt(nil), do: nil

  defp excerpt(text) do
    text
    |> Text.truncate(@feed_card_excerpt_length)
    |> Text.blank_to_nil()
  end

  @spec feed_item_published_at(FeedParser.feed_item()) :: DateTime.t() | nil
  defp feed_item_published_at(item), do: item |> Map.get(:published) |> Markup.parse_datetime()

  @doc """
  The label a feed's items carry.

  A feed that names itself is reduced to the publication behind the tagline; one
  that names itself nothing at all is still an RSS feed, which is more than a
  reader could infer from the item's host. A link pasted in a channel has no feed
  and falls back to the host instead — see `Scraper.Card`.
  """
  @spec source_label(String.t() | nil) :: String.t()
  def source_label(nil), do: dgettext("bots", "RSS")
  def source_label(title), do: Card.source_label(title)

  @spec find_feed([map()], String.t()) :: map() | nil
  defp find_feed(feeds, id), do: Enum.find(feeds, &(&1["id"] == id))

  @spec update_feed(map(), String.t(), map()) :: map()
  defp update_feed(state, id, updated_feed) do
    new_feeds = Enum.map(state.feeds, fn f -> if f["id"] == id, do: updated_feed, else: f end)
    %{state | feeds: new_feeds}
  end
end
