defmodule RetroHexChatWeb.RenderedContentTest do
  @moduledoc """
  A line is drawn once for the node and read by every screen it reaches; a
  new emoji on the server draws it again.
  """
  use RetroHexChatWeb.ConnCase, async: false

  @moduletag :integration

  alias RetroHexChat.Chat.CustomEmojis
  alias RetroHexChat.Chat.Queries
  alias RetroHexChatWeb.App.ChatHelpers
  alias RetroHexChatWeb.RenderedContent

  setup do
    CustomEmojis.reset_cache()
    on_exit(&CustomEmojis.reset_cache/0)
    :ok
  end

  test "a key is drawn by its first reader and read by the rest" do
    key = {__MODULE__, make_ref()}
    test = self()
    draw = fn -> send(test, :drawn) && "<b>hi</b>" end

    assert RenderedContent.fetch(key, draw) == "<b>hi</b>"
    assert RenderedContent.fetch(key, draw) == "<b>hi</b>"

    assert_received :drawn
    refute_received :drawn
  end

  # How many times `fun`, run in a process of its own, draws a line.
  defp draws(fun) do
    test = self()

    {pid, ref} =
      spawn_monitor(fn ->
        receive do
          :go -> fun.()
        end
      end)

    :erlang.trace_pattern({ChatHelpers, :format_as, 3}, true, [:local])
    :erlang.trace(pid, true, [:call, {:tracer, test}])
    send(pid, :go)
    assert_receive {:DOWN, ^ref, :process, ^pid, :normal}
    delivered = :erlang.trace_delivered(pid)
    assert_receive {:trace_delivered, ^pid, ^delivered}
    :erlang.trace_pattern({ChatHelpers, :format_as, 3}, false, [:local])

    Stream.repeatedly(fn ->
      receive do
        {:trace, ^pid, :call, {ChatHelpers, :format_as, _}} -> 1
      after
        0 -> nil
      end
    end)
    |> Enum.take_while(&(&1 != nil))
    |> length()
  end

  defp uploaded_file do
    unique = System.unique_integer([:positive])

    {:ok, file} =
      Queries.insert_uploaded_file(%{
        owner_nickname: "Admin",
        original_filename: "parrot.png",
        content_type: "image/png",
        byte_size: 2048,
        storage_bucket: "test",
        storage_key: "emoji/#{unique}/parrot.png",
        directory_path: "/emoji/#{unique}",
        logical_path: "/emoji/#{unique}/parrot.png",
        status: "uploaded"
      })

    file
  end

  test "a line reaching many screens is drawn once, per way of drawing it" do
    line = "hey **bob** see https://example.com/#{System.unique_integer()} and #lobby"

    assert draws(fn ->
             for _screen <- 1..5, do: ChatHelpers.format_content(line, "markdown", false)
           end) == 1

    assert ChatHelpers.format_content(line, "markdown", false) =~ "<strong>bob</strong>"
    assert draws(fn -> ChatHelpers.format_content(line, "markdown", true) end) == 1
  end

  test "an emoji added to the server is drawn in a line drawn before it existed" do
    line = "look :partyparrot#{rem(System.unique_integer([:positive]), 1000)}:"
    [_, name] = Regex.run(~r/:([a-z0-9]+):/, line)

    refute ChatHelpers.format_content(line, "irc", false) =~ "chat-emoji"

    {:ok, _emoji} = CustomEmojis.add(name, uploaded_file().id, "Admin")

    assert ChatHelpers.format_content(line, "irc", false) =~ "chat-emoji"
  end

  # The URL catcher and the link cards both ask for a line's links on every
  # screen; in Markdown, finding them draws the whole line.
  test "a line's links are found once for every screen" do
    alias RetroHexChatWeb.ChatLive.Helpers.Session, as: SessionHelpers

    line = "see **https://example.com/#{System.unique_integer([:positive])}**"
    test = self()

    {pid, ref} =
      spawn_monitor(fn ->
        receive do
          :go -> for _ <- 1..5, do: SessionHelpers.extract_content_urls(line, "markdown")
        end
      end)

    :erlang.trace_pattern({RetroHexChat.Chat.Content, :extract_urls, 2}, true, [:local])
    :erlang.trace(pid, true, [:call, {:tracer, test}])
    send(pid, :go)
    assert_receive {:DOWN, ^ref, :process, ^pid, :normal}
    delivered = :erlang.trace_delivered(pid)
    assert_receive {:trace_delivered, ^pid, ^delivered}
    :erlang.trace_pattern({RetroHexChat.Chat.Content, :extract_urls, 2}, false, [:local])

    assert_received {:trace, ^pid, :call, {RetroHexChat.Chat.Content, :extract_urls, _}}
    refute_received {:trace, ^pid, :call, {RetroHexChat.Chat.Content, :extract_urls, _}}
    assert [url] = SessionHelpers.extract_content_urls(line, "markdown")
    assert url =~ "https://example.com/"
  end
end
