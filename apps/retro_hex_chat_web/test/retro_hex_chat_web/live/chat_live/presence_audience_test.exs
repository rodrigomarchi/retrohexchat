defmodule RetroHexChatWeb.ChatLive.PresenceAudienceTest do
  @moduledoc """
  Who hears a person come and go.

  A person connecting, leaving or going away is told on their own topic
  (`Topics.person/1`), and a screen follows only the people it has a reason to:
  a private conversation in its list, its notify list, the nick under an open
  hover card. No screen listens to the server-wide presence topic, so one
  person arriving is not a message to everybody connected.
  """
  use RetroHexChatWeb.LiveViewCase, async: false

  @moduletag :liveview

  alias RetroHexChat.Channels.Server
  alias RetroHexChat.DataCase
  alias RetroHexChat.Presence.Activity
  alias RetroHexChat.Topics

  setup do
    DataCase.keep_lobby_open()
    :ok
  end

  defp open_chat(nickname) do
    {:ok, view, _html} = build_conn() |> chat_conn(nickname) |> live("/")
    _ = render(view)
    view
  end

  defp subscribed?(view, topic) do
    _ = render(view)

    RetroHexChat.PubSub
    |> Registry.lookup(topic)
    |> Enum.any?(fn {pid, _value} -> pid == view.pid end)
  end

  test "no screen listens to the server-wide presence topic" do
    view = open_chat("Plain#{uid()}")

    refute subscribed?(view, Topics.presence())
  end

  test "a screen does not follow a stranger" do
    stranger = "Far#{uid()}"
    view = open_chat("Near#{uid()}")

    refute subscribed?(view, Topics.person(stranger))
  end

  test "a screen follows the people of its private conversations" do
    partner = "Pal#{uid()}"
    view = open_chat("Me#{uid()}")

    view
    |> element(~s([data-testid="chat-input-form"]))
    |> render_submit(%{"input" => "/query #{partner}"})

    _ = :sys.get_state(view.pid)

    assert subscribed?(view, Topics.person(partner))
  end

  test "a screen follows the people on its notify list" do
    buddy = "Buddy#{uid()}"
    view = open_chat("Me#{uid()}")

    view
    |> element(~s([data-testid="chat-input-form"]))
    |> render_submit(%{"input" => "/notify add #{buddy}"})

    _ = :sys.get_state(view.pid)

    assert subscribed?(view, Topics.person(buddy))
  end

  test "a hover card follows its nick while it is up" do
    other = "Hover#{uid()}"
    view = open_chat("Me#{uid()}")

    render_hook(view, "nick_hover", %{"nick" => other, "x" => 1, "y" => 1})
    assert subscribed?(view, Topics.person(other))

    render_hook(view, "nick_hover_dismiss", %{})
    refute subscribed?(view, Topics.person(other))
  end

  # Every screen that opens says its language; a second screen in the same
  # language is no news to anybody.
  test "a second screen in the same language announces nothing" do
    nick = "Twice#{uid()}"
    _first = open_chat(nick)
    Phoenix.PubSub.subscribe(RetroHexChat.PubSub, Topics.profiles())

    _second = open_chat(nick)

    refute_receive {:locale_changed, %{nickname: ^nick}}, 200
  end

  # The time of somebody's last line is what idle shows; kept out of presence,
  # whose every update reaches every reader of every channel they are in.
  test "saying a line tells no channel reader anything but the line" do
    nick = "Talk#{uid()}"
    view = open_chat(nick)
    channel = Server.default_channel()
    Phoenix.PubSub.subscribe(RetroHexChat.PubSub, Topics.channel(channel))

    view
    |> element(~s([data-testid="chat-input-form"]))
    |> render_submit(%{"input" => "hello there"})

    _ = :sys.get_state(view.pid)

    refute_receive %Phoenix.Socket.Broadcast{event: "presence_diff"}, 200
    assert %DateTime{} = Activity.last(nick)
  end

  # Who plays what is worked out once for everybody and told with the answer;
  # a screen hearing it reads nothing itself.
  test "the games board is drawn without reading presence" do
    view = open_chat("Board#{uid()}")
    tracker = RetroHexChat.Presence.Tracker

    :erlang.trace_pattern({tracker, :list, 1}, true, [:local])
    :erlang.trace_pattern({tracker, :get_by_key, 2}, true, [:local])

    on_exit(fn ->
      :erlang.trace_pattern({tracker, :list, 1}, false, [:local])
      :erlang.trace_pattern({tracker, :get_by_key, 2}, false, [:local])
    end)

    :erlang.trace(view.pid, true, [:call])

    send(
      view.pid,
      {:games_board,
       %{
         now: %{"ana" => %{nickname: "Ana", game_id: "hex_pong"}},
         live_matches: [%{token: "t", game_id: "hex_pong", players: ["Ana", "Bob"], watchers: 2}],
         locales: %{"Ana" => "pt_BR"}
       }}
    )

    live_matches = :sys.get_state(view.pid).socket.assigns.live_matches
    :erlang.trace(view.pid, false, [:call])

    assert [%{token: "t"}] = live_matches
    refute_received {:trace, _, :call, {^tracker, _, _}}
  end
end
