defmodule RetroHexChat.Bots.RSSPublishingTest do
  @moduledoc """
  The whole chain, once: a poll fires, a feed is read, the current page appears
  in the channel, and later a new headline appears once.

  Everything else about RSS is tested a layer at a time. This is the only test
  that runs the layers together, which is where the interesting failures were:
  a feed nobody polled, a greeting that ate the reply, a parser that rejected
  every real document. The fetcher is injected because the guard, correctly,
  refuses to fetch from loopback, so there is no serving a fixture locally.
  """
  use RetroHexChat.DataCase, async: false

  @moduletag :integration

  alias RetroHexChat.Bots.Capabilities.RSS.SeenItems
  alias RetroHexChat.Bots.{Queries, Supervisor}
  alias RetroHexChat.Channels
  alias RetroHexChat.Scraper.Store

  @channel "#wire"
  @url "https://93.184.216.34/feed.xml"

  defmodule ScriptedFetcher do
    @moduledoc false
    @behaviour RetroHexChat.Bots.Capabilities.RSS.Fetcher

    @impl true
    def fetch(_url, _etag, _last_modified) do
      case Agent.get_and_update(__MODULE__, fn [head | rest] ->
             {head, rest_or_repeat(rest, head)}
           end) do
        {:error, _} = err -> err
        body -> {:ok, body, %{etag: nil, last_modified: nil}}
      end
    end

    defp rest_or_repeat([], last), do: [last]
    defp rest_or_repeat(rest, _last), do: rest

    def script(pages) do
      case Process.whereis(__MODULE__) do
        nil -> Agent.start_link(fn -> pages end, name: __MODULE__)
        _pid -> Agent.update(__MODULE__, fn _ -> pages end)
      end
    end
  end

  defmodule NoopPreview do
    @moduledoc false
    @behaviour RetroHexChat.Scraper.Client

    @impl true
    def scrape(_url, _opts), do: {:error, :fetch_failed}
  end

  defmodule RichPreview do
    @moduledoc false
    @behaviour RetroHexChat.Scraper.Client

    @impl true
    def scrape("https://example.com/2" = url, _opts) do
      {:ok,
       %{
         metadata: %{
           title: "Parsed story",
           description: "A summary from Open Graph.",
           image: "https://example.com/card.png",
           url: "https://example.com/2",
           site_name: "Example News"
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

  defp feed_page(titles) do
    items =
      Enum.map(titles, fn {id, title} ->
        """
        <item>
          <title>#{title}</title>
          <link>https://example.com/#{id}</link>
          <guid>urn:wire:#{id}</guid>
        </item>
        """
      end)

    """
    <?xml version="1.0" encoding="UTF-8"?>
    <rss version="2.0">
      <channel>
        <title>The Wire</title>
        #{Enum.join(items)}
      </channel>
    </rss>
    """
  end

  # A feed's "seen" here is what it has already shown, newest first; it is
  # recorded where the bot reads it, not stored in the config.
  defp start_bot(feeds) do
    {:ok, bot} =
      Queries.create_bot(%{
        name: "WireBot",
        nickname: "WireBot",
        created_by: "admin",
        capabilities: %{
          "rss" => %{
            "enabled" => true,
            "feeds" => Enum.map(feeds, &Map.delete(&1, "seen")),
            "max_items_per_poll" => 1000
          }
        }
      })

    Enum.each(feeds, fn feed ->
      :ok = SeenItems.remember(bot.id, feed["id"], Enum.reverse(feed["seen"] || []))
    end)

    {:ok, _} = Queries.add_channel_config(bot.id, @channel)

    {:ok, pid} =
      Supervisor.start_bot(%{
        id: bot.id,
        name: bot.name,
        nickname: bot.nickname,
        command_prefix: "!",
        created_by: "admin",
        enabled: true,
        cooldown_ms: 0,
        capabilities: bot.capabilities,
        channel_configs: [
          %{channel_name: @channel, enabled: true, capability_overrides: %{}}
        ],
        custom_commands: []
      })

    {bot, pid}
  end

  # The bot polls inside its own handle_info — fetch, parse and every send —
  # and the channel broadcasts each message before its send_message call
  # returns. A call to the bot queues behind the poll, so once it returns
  # everything the poll posted is already in this mailbox.
  defp poll(pid) do
    send(pid, {:capability_timer, :rss, %{type: :poll, feed_id: "f1", channel: @channel}})
    settle(pid)
  end

  defp settle(pid), do: _ = :sys.get_state(pid)

  defp bot_messages do
    receive do
      %{event: "new_message", payload: %{author: "WireBot"} = payload} ->
        [payload | bot_messages()]
    after
      0 -> []
    end
  end

  defp headlines, do: Enum.map(bot_messages(), & &1.content)

  defp no_headlines, do: headlines()

  defp start_channel(channel_name) do
    case Channels.Supervisor.start_child(channel_name) do
      {:ok, pid} -> pid
      {:error, {:already_started, pid}} -> pid
    end
  end

  setup do
    Application.put_env(:retro_hex_chat, :rss_fetcher, ScriptedFetcher)
    Application.put_env(:retro_hex_chat, :page_scraper, NoopPreview)
    Application.put_env(:retro_hex_chat, :base_url, "https://chat.example.test")

    Application.put_env(:retro_hex_chat, :scraped_image_cache,
      storage: RetroHexChat.Chat.Attachments.TestStorage,
      fetcher: StaticImageFetcher,
      thumbnailer: StaticImageThumbnailer,
      bucket: "retrohexchat-uploads"
    )

    chan = start_channel(@channel)
    Phoenix.PubSub.subscribe(RetroHexChat.PubSub, "channel:#{@channel}")

    on_exit(fn ->
      Application.delete_env(:retro_hex_chat, :rss_fetcher)
      Application.delete_env(:retro_hex_chat, :page_scraper)
      Application.delete_env(:retro_hex_chat, :scraped_image_cache)
      Application.delete_env(:retro_hex_chat, :base_url)
      Supervisor.stop_bot("WireBot")
      if Process.alive?(chan), do: Channels.Supervisor.stop_child(chan)
    end)

    :ok
  end

  @unseen [%{"id" => "f1", "url" => @url, "channel" => @channel, "seen" => []}]

  test "the first poll publishes the current page and learns it" do
    # Listed newest first, so item 3 is the newest.
    ScriptedFetcher.script([feed_page([{3, "Newest story"}, {2, "Middle"}, {1, "Oldest"}])])
    {bot, pid} = start_bot(@unseen)

    poll(pid)
    lines = headlines()

    assert length(lines) == 3
    assert Enum.at(lines, 0) =~ "Oldest"
    assert Enum.at(lines, 1) =~ "Middle"
    assert Enum.at(lines, 2) =~ "Newest story"

    %{feeds: [feed]} = :sys.get_state(pid).capability_states[:rss]

    assert SeenItems.known(bot.id, "f1", ["urn:wire:1", "urn:wire:2", "urn:wire:3"]) ==
             MapSet.new(["urn:wire:1", "urn:wire:2", "urn:wire:3"])

    refute Map.has_key?(feed, "seen")
    assert feed["title"] == "The Wire"
    assert feed["last_polled_at"]
    refute feed["last_error"]
  end

  test "the next poll announces only what arrived since" do
    page1 = feed_page([{2, "Newer story"}, {1, "Older story"}])
    page2 = feed_page([{3, "Breaking news"}, {2, "Newer story"}, {1, "Older story"}])

    ScriptedFetcher.script([page1, page2])
    {_bot, pid} = start_bot(@unseen)

    poll(pid)
    assert length(headlines()) == 2

    poll(pid)
    lines = headlines()

    assert length(lines) == 1
    assert hd(lines) =~ "Breaking news"
    assert hd(lines) =~ "The Wire"
    assert hd(lines) =~ "https://example.com/3"
  end

  test "a parsed page preview becomes a rich Markdown message" do
    Application.put_env(:retro_hex_chat, :page_scraper, RichPreview)
    ScriptedFetcher.script([feed_page([{2, "Feed fallback"}, {1, "Older story"}])])

    {_bot, pid} =
      start_bot([%{"id" => "f1", "url" => @url, "channel" => @channel, "seen" => ["urn:wire:1"]}])

    poll(pid)
    assert [payload] = bot_messages()

    assert payload.content_format == "markdown"
    assert payload.content =~ "**Example News**"
    assert payload.content =~ "**Example News** | Parsed story"
    refute payload.content =~ "[Parsed story](<https://example.com/2>)"

    assert payload.content =~
             "![Example News preview image](<https://chat.example.test/chat/scraped-pages/#{url_hash!("https://example.com/2")}/thumbnail>)"

    refute payload.content =~ "https://example.com/card.png"
    assert payload.content =~ "> A summary from Open Graph\\."
    assert payload.content =~ "[Read full story](<https://example.com/2>)"
  end

  test "the same page twice is not news twice" do
    page = feed_page([{2, "Newer story"}, {1, "Older story"}])
    ScriptedFetcher.script([page, page, page])
    {_bot, pid} = start_bot(@unseen)

    poll(pid)
    assert length(headlines()) == 2

    poll(pid)
    poll(pid)

    assert no_headlines() == [], "nothing changed, so there is nothing to say"
  end

  test "what it has published outlives the process" do
    page1 = feed_page([{1, "Older story"}])
    page2 = feed_page([{2, "Newer story"}, {1, "Older story"}])

    ScriptedFetcher.script([page1, page2])
    {bot, pid} = start_bot(@unseen)

    poll(pid)
    assert [line] = headlines()
    assert line =~ "Older story"

    poll(pid)
    assert [line] = headlines()
    assert line =~ "Newer story"

    # The bot dies and comes back, as it does on every deploy.
    Supervisor.stop_bot("WireBot")
    stored = Queries.get_bot(bot.id)

    ScriptedFetcher.script([page2])

    {:ok, pid2} =
      Supervisor.start_bot(%{
        id: stored.id,
        name: stored.name,
        nickname: stored.nickname,
        command_prefix: "!",
        created_by: "admin",
        enabled: true,
        cooldown_ms: 0,
        capabilities: stored.capabilities,
        channel_configs: [%{channel_name: @channel, enabled: true, capability_overrides: %{}}],
        custom_commands: []
      })

    poll(pid2)

    assert no_headlines() == [],
           "a restart must not replay the day's news into the channel"
  end

  test "a failure is recorded on the feed rather than swallowed" do
    ScriptedFetcher.script([{:error, "HTTP 503"}])
    {_bot, pid} = start_bot(@unseen)

    poll(pid)

    assert no_headlines() == []

    %{feeds: [feed]} = :sys.get_state(pid).capability_states[:rss]
    assert feed["last_error"] =~ "503"
    assert feed["last_polled_at"], "an operator needs to see that it tried"
  end

  describe "a forced check" do
    defp check(pid, author \\ "TestAdmin") do
      send(pid, %{
        event: "new_message",
        payload: %{
          id: 99,
          channel: @channel,
          author: author,
          content: "!WireBot rss check f1",
          type: :message,
          timestamp: DateTime.utc_now(),
          reply_to_id: nil,
          reply_to_author: nil,
          reply_to_preview: nil
        }
      })

      settle(pid)
    end

    setup do
      # A forced check is bot administration, so the asker has to be a server
      # administrator — being in the room is not standing.
      {:ok, _} = Channels.Server.join(@channel, "TestAdmin")
      :ok
    end

    test "publishes what it finds instead of eating it" do
      page1 = feed_page([{1, "Older story"}])
      page2 = feed_page([{2, "Breaking news"}, {1, "Older story"}])

      ScriptedFetcher.script([page1, page2])
      {_bot, pid} = start_bot(@unseen)

      poll(pid)
      assert [_line] = headlines()

      check(pid)
      lines = headlines()

      assert Enum.any?(lines, &(&1 =~ "Breaking news")),
             "a forced check that reports new items and prints none has consumed them: " <>
               "they are marked seen and can never arrive"
    end

    test "what a check published is not published again by the next poll" do
      page1 = feed_page([{1, "Older story"}])
      page2 = feed_page([{2, "Breaking news"}, {1, "Older story"}])

      ScriptedFetcher.script([page1, page2])
      {_bot, pid} = start_bot(@unseen)

      poll(pid)
      assert [_line] = headlines()

      check(pid)
      assert Enum.any?(headlines(), &(&1 =~ "Breaking news"))

      poll(pid)
      assert no_headlines() == []
    end

    test "a check with nothing new keeps the record of having run" do
      page = feed_page([{1, "Older story"}])
      ScriptedFetcher.script([page, page])
      {_bot, pid} = start_bot(@unseen)

      poll(pid)
      assert [_line] = headlines()

      check(pid)

      %{feeds: [feed]} = :sys.get_state(pid).capability_states[:rss]

      assert feed["last_polled_at"],
             "the check ran; dropping its state loses when it ran and why it failed"
    end
  end

  defp url_hash!(url) do
    assert {:ok, %{url_hash: url_hash}} = Store.prepare_url(url)
    url_hash
  end
end
