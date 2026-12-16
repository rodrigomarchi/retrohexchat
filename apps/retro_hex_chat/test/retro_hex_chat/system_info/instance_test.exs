defmodule RetroHexChat.SystemInfo.InstanceTest do
  # Presence and the guest registry are node-wide: other tests may hold entries,
  # so every assertion is about the change this test makes, never an absolute.
  use ExUnit.Case, async: false

  @moduletag :unit

  alias RetroHexChat.Accounts.GuestNames
  alias RetroHexChat.Games.Activity
  alias RetroHexChat.Presence.Tracker
  alias RetroHexChat.SystemInfo.Instance
  alias RetroHexChat.Topics

  # A process standing in for an open screen: it does what it is told and stays
  # alive until told to stop, so whatever it tracked stays tracked.
  defp screen(fun) do
    test = self()

    pid =
      spawn_link(fn ->
        send(test, {:done, self(), fun.()})

        receive do
          :stop -> :ok
        end
      end)

    assert_receive {:done, ^pid, _result}, 2_000
    pid
  end

  defp nick, do: "inst#{System.unique_integer([:positive])}"

  test "counts each signed-in person once on the global topic" do
    before = Instance.current().people_online
    nickname = nick()

    screen(fn -> Tracker.track_user(Topics.presence(), nickname) end)
    screen(fn -> Tracker.track_user(Topics.presence(), nickname) end)
    screen(fn -> Tracker.track_user(Topics.presence(), nick()) end)

    assert Instance.current().people_online == before + 2
  end

  test "counts people playing a Retro Game" do
    before = Instance.current().people_playing

    screen(fn -> Activity.playing(nick(), "hex_pong") end)

    assert Instance.current().people_playing == before + 1
  end

  test "counts visitors by browser" do
    before = Instance.current().visitors
    browser_id = "instance-test-#{System.unique_integer([:positive])}"

    screen(fn -> GuestNames.claim(browser_id) end)
    screen(fn -> GuestNames.claim(browser_id) end)

    assert Instance.current().visitors == before + 1
  end

  test "reads every count as a non-negative integer" do
    instance = Instance.current()

    for field <- [
          :channel_count,
          :occupied_channels,
          :user_count,
          :people_online,
          :visitors,
          :people_playing,
          :game_sessions,
          :arcade_sessions,
          :turn_allocations,
          :group_call_rooms,
          :group_call_peers,
          :virtual_spaces
        ] do
      value = Map.fetch!(instance, field)
      assert is_integer(value) and value >= 0, "#{field} was #{inspect(value)}"
    end

    assert instance.occupied_channels <= instance.channel_count
  end
end
