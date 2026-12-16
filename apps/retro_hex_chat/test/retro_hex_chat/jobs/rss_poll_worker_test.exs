defmodule RetroHexChat.Jobs.RSSPollWorkerTest do
  use RetroHexChat.DataCase, async: false

  @moduletag :integration

  alias RetroHexChat.Bots.Capabilities.RSS
  alias RetroHexChat.Bots.Capabilities.RSS.SeenItem
  alias RetroHexChat.Bots.Capabilities.RSS.SeenItems
  alias RetroHexChat.Bots.Queries, as: BotQueries
  alias RetroHexChat.Bots.Supervisor, as: BotSupervisor
  alias RetroHexChat.Channels
  alias RetroHexChat.Chat.Queries, as: ChatQueries
  alias RetroHexChat.Jobs.RSSPollWorker
  alias RetroHexChat.Scraper.Store

  @channel "#rss-worker"
  @url "https://93.184.216.34/feed.xml"

  defmodule ScriptedFetcher do
    @moduledoc false
    @behaviour RetroHexChat.Bots.Capabilities.RSS.Fetcher

    @impl true
    def fetch(_url, etag, last_modified) do
      # The worker runs in the test process, so the test can see what was asked.
      send(self(), {:fetched, etag, last_modified})

      Agent.get_and_update(__MODULE__, fn [head | rest] ->
        {head, rest_or_repeat(rest, head)}
      end)
    end

    @spec script([RetroHexChat.Bots.Capabilities.RSS.Fetcher.result()]) ::
            {:ok, pid()} | :ok
    def script(pages) do
      case Process.whereis(__MODULE__) do
        nil -> Agent.start_link(fn -> pages end, name: __MODULE__)
        _pid -> Agent.update(__MODULE__, fn _ -> pages end)
      end
    end

    defp rest_or_repeat([], last), do: [last]
    defp rest_or_repeat(rest, _last), do: rest
  end

  defmodule RichPreview do
    @moduledoc false
    @behaviour RetroHexChat.Scraper.Client

    @impl true
    def scrape("https://example.com/3" = url, _opts) do
      {:ok,
       %{
         metadata: %{
           title: "Parsed worker story",
           description: "Worker extracted this from standards metadata.",
           image: "https://example.com/worker-card.png",
           url: "https://example.com/3",
           site_name: "Worker News"
         },
         final_url: url,
         http_status: 200
       }}
    end

    def scrape(_url, _opts), do: {:error, :fetch_failed}
  end

  defmodule StaticImageFetcher do
    @moduledoc false
    @behaviour RetroHexChat.Scraper.ImageFetcher

    @impl true
    def fetch(url, _opts) do
      {:ok, %{body: "original", content_type: "image/jpeg", final_url: url, byte_size: 8}}
    end
  end

  defmodule StaticImageThumbnailer do
    @moduledoc false
    @behaviour RetroHexChat.Scraper.ImageThumbnailer

    @impl true
    def thumbnail("original", _opts) do
      {:ok,
       %{
         body: "thumb",
         content_type: "image/jpeg",
         extension: "jpg",
         width: 640,
         height: 360,
         byte_size: 5
       }}
    end
  end

  setup do
    Application.put_env(:retro_hex_chat, :rss_fetcher, ScriptedFetcher)
    Application.put_env(:retro_hex_chat, :page_scraper, RichPreview)
    Application.put_env(:retro_hex_chat, :base_url, "https://chat.example.test")

    Application.put_env(:retro_hex_chat, :scraped_image_cache,
      storage: RetroHexChat.Chat.Attachments.TestStorage,
      fetcher: StaticImageFetcher,
      thumbnailer: StaticImageThumbnailer,
      bucket: "retrohexchat-uploads"
    )

    {:ok, chan} = Channels.Supervisor.start_child(@channel)
    Phoenix.PubSub.subscribe(RetroHexChat.PubSub, "channel:#{@channel}")

    on_exit(fn ->
      Application.delete_env(:retro_hex_chat, :rss_fetcher)
      Application.delete_env(:retro_hex_chat, :page_scraper)
      Application.delete_env(:retro_hex_chat, :scraped_image_cache)
      Application.delete_env(:retro_hex_chat, :base_url)
      BotSupervisor.stop_bot("RSSWorkerBot")
      if Process.alive?(chan), do: Channels.Supervisor.stop_child(chan)
    end)

    :ok
  end

  test "polls through Oban, posts a current batch, posts later changes, and schedules the next run" do
    feed = %{"id" => "f1", "url" => @url, "channel" => @channel, "seen" => []}
    page1 = feed_page([{2, "Second"}, {1, "First"}])
    page2 = feed_page([{3, "Third"}, {2, "Second"}, {1, "First"}])

    ScriptedFetcher.script([
      {:ok, page1, %{etag: "\"one\"", last_modified: nil}},
      {:ok, page2, %{etag: "\"two\"", last_modified: nil}}
    ])

    bot = create_and_start_bot(feed)

    assert :ok = perform("f1")
    initial = bot_messages()

    assert length(initial) == 2
    assert Enum.at(initial, 0).content =~ "First"
    assert Enum.at(initial, 1).content =~ "Second"

    stored = BotQueries.get_bot(bot.id)

    [%{"etag" => "\"one\"", "last_error" => nil} = stored_feed] =
      get_in(stored.capabilities, ["rss", "feeds"])

    refute Map.has_key?(stored_feed, "seen"), "what was seen lives in its own table"

    assert SeenItems.known(bot.id, "f1", ["urn:worker:1", "urn:worker:2"]) ==
             MapSet.new(["urn:worker:1", "urn:worker:2"])

    assert :ok = perform("f1")
    assert [payload] = bot_messages()

    assert payload.content_format == "markdown"
    assert payload.content =~ "**Worker News** | Parsed worker story"

    assert payload.content =~
             "![Worker News preview image](<https://chat.example.test/chat/scraped-pages/#{url_hash!("https://example.com/3")}/thumbnail>)"

    refute payload.content =~ "https://example.com/worker-card.png"

    assert payload.content =~ "> Worker extracted this from standards metadata\\."
    assert payload.content =~ "[Read full story](<https://example.com/3>)"

    assert %{type: "message", content_format: "markdown", origin: "rss"} =
             ChatQueries.get_message(payload.id)

    assert_enqueued(
      worker: RSSPollWorker,
      queue: :rss,
      args: %{bot_id: bot.id, feed_id: "f1"}
    )
  end

  defp url_hash!(url) do
    assert {:ok, %{url_hash: url_hash}} = Store.prepare_url(url)
    url_hash
  end

  test "emits observable RSS poll telemetry" do
    feed = %{"id" => "f1", "url" => @url, "channel" => @channel, "seen" => []}

    ScriptedFetcher.script([
      {:ok, feed_page([{2, "Second"}, {1, "First"}]), %{etag: "\"one\"", last_modified: nil}}
    ])

    bot = create_and_start_bot(feed)
    attach_telemetry()

    assert :ok = perform("f1")

    assert_receive {:telemetry_event, [:retro_hex_chat, :bots, :rss, :poll, :stop],
                    %{duration: duration}, metadata}

    assert is_integer(duration)
    assert metadata.context == "bots"
    assert metadata.operation == "rss_poll"
    assert metadata.result == "ok"
    assert metadata.bot_id == bot.id
    assert metadata.feed_id == "f1"
    assert metadata.published_count == 2
    assert metadata.source_item_count == 2

    assert_receive {:telemetry_event, [:retro_hex_chat, :observability, :operation, :stop],
                    %{duration: _}, %{context: "bots", operation: "rss_poll"}}

    assert_receive {:telemetry_event, [:retro_hex_chat, :observability, :operation, :counter],
                    %{value: 2},
                    %{
                      context: "bots",
                      operation: "rss_poll",
                      measurement: "published_count"
                    }}

    assert_receive {:telemetry_event, [:retro_hex_chat, :observability, :operation, :counter],
                    %{value: 2}, %{operation: "rss_poll", measurement: "source_item_count"}}
  end

  test "real Oban execution leaves a successor poll after the current job completes" do
    feed = %{"id" => "f1", "url" => @url, "channel" => @channel, "seen" => []}
    page = feed_page([{2, "Second"}, {1, "First"}])

    ScriptedFetcher.script([
      {:ok, page, %{etag: "\"one\"", last_modified: nil}}
    ])

    bot = create_and_start_bot(feed)

    assert_enqueued(
      worker: RSSPollWorker,
      queue: :rss,
      args: %{bot_id: bot.id, feed_id: "f1"}
    )

    assert %{success: 1, failure: 0} =
             Oban.drain_queue(queue: :rss, with_scheduled: true, with_limit: 1)

    assert length(bot_messages()) == 2

    assert [
             %Oban.Job{
               state: "scheduled",
               args: %{"bot_id" => bot_id, "feed_id" => "f1"}
             }
           ] =
             all_enqueued(
               worker: RSSPollWorker,
               queue: :rss,
               args: %{bot_id: bot.id, feed_id: "f1"}
             )

    assert bot_id == bot.id
  end

  test "retries transient HTTP feed errors before the third attempt" do
    feed = %{"id" => "f1", "url" => @url, "channel" => @channel, "seen" => []}

    ScriptedFetcher.script([
      {:error, {:http_status, 503}}
    ])

    bot = create_and_start_bot(feed)
    Repo.delete_all(Oban.Job)

    assert {:error, {:http_status, 503}} = perform("f1", attempt: 1, max_attempts: 3)

    stored = BotQueries.get_bot(bot.id)

    [%{"last_error" => last_error, "last_polled_at" => last_polled_at}] =
      get_in(stored.capabilities, ["rss", "feeds"])

    assert last_error =~ "503"
    assert last_polled_at
    assert all_enqueued(worker: RSSPollWorker, queue: :rss) == []
  end

  test "records the final transient HTTP feed error on the third attempt" do
    feed = %{"id" => "f1", "url" => @url, "channel" => @channel, "seen" => []}

    ScriptedFetcher.script([
      {:error, {:http_status, 503}}
    ])

    bot = create_and_start_bot(feed)
    Repo.delete_all(Oban.Job)

    assert :ok = perform("f1", attempt: 3, max_attempts: 3)

    stored = BotQueries.get_bot(bot.id)

    [%{"last_error" => last_error, "last_polled_at" => last_polled_at}] =
      get_in(stored.capabilities, ["rss", "feeds"])

    assert last_error =~ "503"
    assert last_polled_at

    assert_enqueued(
      worker: RSSPollWorker,
      queue: :rss,
      args: %{bot_id: bot.id, feed_id: "f1"}
    )
  end

  test "does not retry deterministic HTTP feed errors" do
    feed = %{"id" => "f1", "url" => @url, "channel" => @channel, "seen" => []}

    ScriptedFetcher.script([
      {:error, {:http_status, 404}}
    ])

    bot = create_and_start_bot(feed)
    Repo.delete_all(Oban.Job)

    assert :ok = perform("f1", attempt: 1, max_attempts: 3)

    stored = BotQueries.get_bot(bot.id)

    [%{"last_error" => last_error, "last_polled_at" => last_polled_at}] =
      get_in(stored.capabilities, ["rss", "feeds"])

    assert last_error =~ "404"
    assert last_polled_at

    assert_enqueued(
      worker: RSSPollWorker,
      queue: :rss,
      args: %{bot_id: bot.id, feed_id: "f1"}
    )
  end

  describe "what a poll writes to the log" do
    # Every feed is read many times an hour; a poll that writes a line for each
    # of its steps buries everything else in the log. One line at the end says
    # it all: which bot, which feed, what was published and when it comes back.
    setup do
      level = Logger.level()
      Logger.configure(level: :info)
      on_exit(fn -> Logger.configure(level: level) end)
    end

    test "a poll that publishes writes one line" do
      feed = %{"id" => "f1", "url" => @url, "channel" => @channel}
      ScriptedFetcher.script([{:ok, feed_page([{1, "First"}]), %{etag: nil, last_modified: nil}}])
      create_and_start_bot(feed)
      Repo.delete_all(Oban.Job)

      lines =
        ExUnit.CaptureLog.capture_log([level: :info], fn -> assert :ok = perform("f1") end)
        |> String.split("\n")
        |> Enum.filter(&String.contains?(&1, "rss_poll_"))

      assert [line] = lines
      assert line =~ "rss_poll_stop"
      assert line =~ "bot=RSSWorkerBot"
      assert line =~ "url=#{@url}"
      assert line =~ "published=1"
      assert line =~ "next_poll_ms="
    end
  end

  describe "when the next poll comes" do
    # A feed with a backlog comes back in seconds to drain it. A feed that
    # could not be read has nothing to drain: coming back in seconds only
    # hammers a host that is refusing or not answering, all day long.
    test "a feed that fails with items pending waits its interval, not the drain" do
      feed = %{"id" => "f1", "url" => @url, "channel" => @channel, "pending" => 5}
      ScriptedFetcher.script([{:error, {:http_status, 403}}])

      bot = create_and_start_bot(feed)
      Repo.delete_all(Oban.Job)

      assert :ok = perform("f1", attempt: 1, max_attempts: 3)
      assert next_poll_in_minutes(bot) >= 27
    end

    test "a feed that keeps failing waits longer each time, up to a ceiling" do
      feed = %{"id" => "f1", "url" => @url, "channel" => @channel, "failures" => 2}
      ScriptedFetcher.script([{:error, {:http_status, 403}}])

      bot = create_and_start_bot(feed)
      Repo.delete_all(Oban.Job)

      assert :ok = perform("f1", attempt: 1, max_attempts: 3)
      assert [%{"failures" => 3}] = stored_feeds(bot)
      # Third failure in a row: four times the 30-minute interval.
      assert next_poll_in_minutes(bot) >= 108

      assert RSS.retry_delay_ms(:timer.minutes(30), 1) == :timer.minutes(30)
      assert RSS.retry_delay_ms(:timer.minutes(30), 9) == :timer.minutes(240)
      assert RSS.retry_delay_ms(:timer.hours(6), 9) == :timer.hours(24)
    end

    test "a feed read again forgets its failures" do
      feed = %{"id" => "f1", "url" => @url, "channel" => @channel, "failures" => 3}

      ScriptedFetcher.script([
        {:ok, feed_page([{1, "First"}]), %{etag: nil, last_modified: nil}}
      ])

      bot = create_and_start_bot(feed)
      assert :ok = perform("f1")
      assert [%{"failures" => 0}] = stored_feeds(bot)
    end

    # The items left behind are on the page the feed last sent, which is not
    # kept. A conditional request answers "unchanged" and sends nothing, so a
    # backlog could never drain — and the drain kept asking every 45 seconds.
    test "a feed with items pending asks for the whole page, not just for changes" do
      feed = %{
        "id" => "f1",
        "url" => @url,
        "channel" => @channel,
        "etag" => "\"same\"",
        "pending" => 3
      }

      ScriptedFetcher.script([{:not_modified}])
      create_and_start_bot(feed)

      assert :ok = perform("f1")
      assert_received {:fetched, nil, nil}
    end

    test "a feed with nothing pending still asks only for changes" do
      feed = %{"id" => "f1", "url" => @url, "channel" => @channel, "etag" => "\"same\""}
      ScriptedFetcher.script([{:not_modified}])
      create_and_start_bot(feed)

      assert :ok = perform("f1")
      assert_received {:fetched, "\"same\"", nil}
    end
  end

  defp stored_feeds(bot),
    do: get_in(BotQueries.get_bot(bot.id).capabilities, ["rss", "feeds"])

  defp next_poll_in_minutes(bot) do
    [%Oban.Job{scheduled_at: at}] =
      all_enqueued(worker: RSSPollWorker, queue: :rss, args: %{bot_id: bot.id, feed_id: "f1"})

    DateTime.diff(at, DateTime.utc_now(), :second) / 60
  end

  defp attach_telemetry do
    test_pid = self()
    handler_id = {__MODULE__, make_ref()}

    :telemetry.attach_many(
      handler_id,
      [
        [:retro_hex_chat, :bots, :rss, :poll, :stop],
        [:retro_hex_chat, :observability, :operation, :stop],
        [:retro_hex_chat, :observability, :operation, :counter]
      ],
      fn event, measurements, metadata, _config ->
        send(test_pid, {:telemetry_event, event, measurements, metadata})
      end,
      nil
    )

    on_exit(fn -> :telemetry.detach(handler_id) end)
  end

  test "poll completion does not push sibling feed jobs into the future" do
    feed_a = %{"id" => "f1", "url" => @url, "channel" => @channel, "seen" => []}

    feed_b = %{
      "id" => "f2",
      "url" => @url,
      "channel" => @channel,
      "seen" => ["urn:worker:99"],
      "last_polled_at" => DateTime.utc_now() |> DateTime.to_iso8601()
    }

    ScriptedFetcher.script([
      {:ok, feed_page([{2, "Second"}, {1, "First"}]), %{etag: "\"one\"", last_modified: nil}}
    ])

    bot = create_and_start_bot([feed_a, feed_b])

    [%Oban.Job{scheduled_at: sibling_before}] =
      all_enqueued(
        worker: RSSPollWorker,
        queue: :rss,
        args: %{bot_id: bot.id, feed_id: "f2"}
      )

    assert %{success: 1, failure: 0} =
             Oban.drain_queue(queue: :rss, with_scheduled: true, with_limit: 1)

    [%Oban.Job{scheduled_at: sibling_after}] =
      all_enqueued(
        worker: RSSPollWorker,
        queue: :rss,
        args: %{bot_id: bot.id, feed_id: "f2"}
      )

    assert sibling_after == sibling_before
  end

  # A release before the table kept each feed's list inside the config. The
  # first poll of the new code moves it, under the bot's lock, and announces
  # nothing that list already held.
  test "a list kept in the config by a previous release is moved, not replayed" do
    feed = %{
      "id" => "f1",
      "url" => @url,
      "channel" => @channel,
      "seen" => ["urn:worker:2", "urn:worker:1"]
    }

    ScriptedFetcher.script([
      {:ok, feed_page([{3, "Third"}, {2, "Second"}, {1, "First"}]),
       %{etag: nil, last_modified: nil}}
    ])

    bot = create_and_start_bot(feed)

    assert :ok = perform("f1")
    assert [payload] = bot_messages()
    assert payload.content =~ "example.com/3"

    [stored_feed] = get_in(BotQueries.get_bot(bot.id).capabilities, ["rss", "feeds"])
    refute Map.has_key?(stored_feed, "seen")
    assert SeenItems.count(bot.id, "f1") == 3
  end

  # What keeps the daily sweep safe: an item still on the page is renewed by
  # every poll, and a feed that sends no page keeps everything it knows.
  test "a poll renews what is still on the page, a 304 renews the whole feed" do
    feed = %{"id" => "f1", "url" => @url, "channel" => @channel}
    page = feed_page([{2, "Second"}, {1, "First"}])

    ScriptedFetcher.script([
      {:ok, page, %{etag: nil, last_modified: nil}},
      {:ok, page, %{etag: nil, last_modified: nil}},
      {:not_modified}
    ])

    bot = create_and_start_bot(feed)
    assert :ok = perform("f1")
    _ = bot_messages()

    age_seen(bot.id, 31)
    assert :ok = perform("f1")
    assert bot_messages() == []
    assert %{expired: 0} = SeenItems.prune()

    age_seen(bot.id, 31)
    assert :ok = perform("f1")
    assert %{expired: 0, remaining: 2} = SeenItems.prune()
  end

  defp age_seen(bot_id, days) do
    then = DateTime.add(DateTime.utc_now(), -days * 86_400, :second)
    Repo.update_all(from(s in SeenItem, where: s.bot_id == ^bot_id), set: [seen_at: then])
  end

  @spec create_and_start_bot(map() | [map()]) :: RetroHexChat.Bots.Bot.t()
  defp create_and_start_bot(feed_or_feeds) do
    feeds = List.wrap(feed_or_feeds)

    {:ok, bot} =
      BotQueries.create_bot(%{
        name: "RSSWorkerBot",
        nickname: "RSSWorkerBot",
        created_by: "admin",
        capabilities: %{
          "rss" => %{
            "enabled" => true,
            "feeds" => feeds,
            "poll_interval_min" => 30,
            "max_items_per_poll" => 1000
          }
        }
      })

    {:ok, _} = BotQueries.add_channel_config(bot.id, @channel)

    {:ok, _pid} =
      BotSupervisor.start_bot(%{
        id: bot.id,
        name: bot.name,
        nickname: bot.nickname,
        command_prefix: "!",
        created_by: "admin",
        enabled: true,
        cooldown_ms: 0,
        capabilities: bot.capabilities,
        channel_configs: [%{channel_name: @channel, enabled: true, capability_overrides: %{}}],
        custom_commands: []
      })

    bot
  end

  @spec perform(String.t(), keyword()) :: :ok | {:cancel, String.t()} | {:error, term()}
  defp perform(feed_id, opts \\ []) do
    %Oban.Job{
      args: %{"bot_id" => BotQueries.get_bot_by_nickname("RSSWorkerBot").id, "feed_id" => feed_id},
      attempt: Keyword.get(opts, :attempt, 1),
      max_attempts: Keyword.get(opts, :max_attempts, 3)
    }
    |> RSSPollWorker.perform()
  end

  # The worker runs in this process (perform/2 and Oban.drain_queue/1 alike),
  # and the channel broadcasts each message before its send_message call
  # returns, so everything the poll posted is already in the mailbox.
  @spec bot_messages() :: [map()]
  defp bot_messages do
    receive do
      %{event: "new_message", payload: %{author: "RSSWorkerBot"} = payload} ->
        [payload | bot_messages()]
    after
      0 -> []
    end
  end

  @spec feed_page([{integer(), String.t()}]) :: String.t()
  defp feed_page(items) do
    items =
      Enum.map(items, fn {id, title} ->
        """
        <item>
          <title>#{title}</title>
          <link>https://example.com/#{id}</link>
          <guid>urn:worker:#{id}</guid>
        </item>
        """
      end)

    """
    <?xml version="1.0" encoding="UTF-8"?>
    <rss version="2.0">
      <channel>
        <title>Worker Feed</title>
        #{Enum.join(items)}
      </channel>
    </rss>
    """
  end
end
