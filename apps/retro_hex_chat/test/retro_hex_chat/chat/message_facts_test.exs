defmodule RetroHexChat.Chat.MessageFactsTest do
  @moduledoc """
  A line carries what every reader would look up for it: looked up once, where
  it is broadcast.
  """
  use RetroHexChat.DataCase, async: false

  @moduletag :integration

  alias RetroHexChat.Accounts.NickLocales
  alias RetroHexChat.Channels.{Server, Supervisor}
  alias RetroHexChat.Chat.Highlight
  alias RetroHexChat.Chat.Service
  alias RetroHexChat.Services.NickServ
  alias RetroHexChat.Topics

  defp unique_channel, do: "#facts-#{System.unique_integer([:positive])}"

  defp start_channel(channel) do
    {:ok, pid} = Supervisor.start_child(channel)
    on_exit(fn -> if Process.alive?(pid), do: Supervisor.stop_child(pid) end)
  end

  defp nick(prefix), do: "#{prefix}#{rem(System.unique_integer([:positive]), 100_000)}"

  test "a line said in a channel carries its author's flag and says it has no card" do
    channel = unique_channel()
    start_channel(channel)
    author = nick("Fact")
    {:ok, _} = NickServ.register(author, "password123")
    :ok = NickLocales.remember(author, "de", store: true)
    {:ok, _} = Server.join(channel, author)
    Phoenix.PubSub.subscribe(RetroHexChat.PubSub, Topics.channel(channel))

    {:ok, _id} = Server.send_message(channel, author, "hello")

    assert_receive %{event: "new_message", payload: %{facts: facts}}
    assert facts.locales == %{author => "de"}
    assert facts.cards? == false
  end

  # Every member checks the line for their nick and words: what they read is
  # rendered from the line once, before it is sent to any of them.
  test "a line carries the text highlighting reads, formatting gone and links blanked" do
    channel = unique_channel()
    start_channel(channel)
    author = nick("Lit")
    {:ok, _} = Server.join(channel, author)
    Phoenix.PubSub.subscribe(RetroHexChat.PubSub, Topics.channel(channel))

    {:ok, _id} =
      Server.send_message(channel, author, "\x02hey\x02 bob see https://bob.example/x")

    assert_receive %{event: "new_message", payload: %{content: content, facts: facts}}
    assert facts.highlight_text == Highlight.visible(content, "irc")
    assert facts.highlight_text =~ "hey bob see"
    refute facts.highlight_text =~ "bob.example"
  end

  test "a line sent with a card hook says it may carry a card" do
    channel = unique_channel()
    test = self()

    {:ok, _} =
      Service.send_message(channel, nick("Card"), "result", "message",
        before_broadcast: fn id -> send(test, {:attached, id}) end
      )

    assert_received {:attached, _id}
  end

  test "the line through the service carries facts too, card hook included" do
    channel = unique_channel()
    Phoenix.PubSub.subscribe(RetroHexChat.PubSub, Topics.channel(channel))

    {:ok, _} = Service.send_message(channel, nick("Svc"), "plain")
    assert_receive %{event: "new_message", payload: %{facts: %{cards?: false}}}

    {:ok, _} =
      Service.send_message(channel, nick("Svc"), "carded", "message",
        before_broadcast: fn _ -> :ok end
      )

    assert_receive %{event: "new_message", payload: %{content: "carded", facts: %{cards?: true}}}
  end

  test "a private line carries facts to both people" do
    sender = nick("From")
    recipient = nick("To")
    Phoenix.PubSub.subscribe(RetroHexChat.PubSub, Topics.inbox(recipient))

    {:ok, _} = Service.send_private_message(sender, recipient, "psst")

    assert_receive %{event: "new_pm", payload: %{facts: %{cards?: false, locales: %{}}}}
  end
end
