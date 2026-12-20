defmodule RetroHexChat.Channels.MembershipsTest do
  @moduledoc """
  Who is where, kept by each channel as its membership changes, so naming
  somebody's channels asks no channel anything.
  """
  use RetroHexChat.DataCase, async: false

  @moduletag :integration

  alias RetroHexChat.Channels.{Memberships, Server, Supervisor, Visibility}

  defp unique_channel, do: "#where-#{System.unique_integer([:positive])}"

  defp start_channel(channel) do
    {:ok, pid} = Supervisor.start_child(channel)
    on_exit(fn -> if Process.alive?(pid), do: Supervisor.stop_child(pid) end)
    pid
  end

  test "joining and leaving move the person's rows" do
    channel = unique_channel()
    start_channel(channel)
    {:ok, _} = Server.join(channel, "Keeper")
    {:ok, _} = Server.join(channel, "Walker")

    assert channel in Memberships.of("walker")

    :ok = Server.part(channel, "Walker")
    refute channel in Memberships.of("Walker")
    assert channel in Memberships.of("Keeper")
  end

  test "a channel that stops leaves no rows behind" do
    channel = unique_channel()
    pid = start_channel(channel)
    {:ok, _} = Server.join(channel, "Lone")
    ref = Process.monitor(pid)

    :ok = Server.part(channel, "Lone")
    assert_receive {:DOWN, ^ref, :process, ^pid, _}

    refute channel in Memberships.of("Lone")
  end

  # Each channel's whole state — every member — read to answer about one
  # person was the cost of a hover; the index answers without any of it.
  test "naming somebody's channels reads no channel's state" do
    first = unique_channel()
    second = unique_channel()
    start_channel(first)
    start_channel(second)
    {:ok, _} = Server.join(first, "Roamer")
    {:ok, _} = Server.join(second, "Roamer")

    :erlang.trace_pattern({Server, :get_state, 1}, true, [:local])
    on_exit(fn -> :erlang.trace_pattern({Server, :get_state, 1}, false, [:local]) end)
    test = self()

    asker =
      spawn(fn ->
        receive do
          :go -> send(test, {:channels, Visibility.channels_of("Roamer", [])})
        end
      end)

    :erlang.trace(asker, true, [:call])
    send(asker, :go)
    assert_receive {:channels, channels}

    assert channels == Enum.sort([first, second])
    refute_received {:trace, ^asker, :call, {Server, :get_state, _}}
  end

  test "a secret channel is named only to somebody in it" do
    channel = unique_channel()
    start_channel(channel)
    {:ok, _} = Server.join(channel, "Owner")
    :ok = Server.set_mode(channel, "Owner", "+s")

    assert Visibility.channels_of("Owner", []) == []
    assert Visibility.channels_of("Owner", [channel]) == [channel]
  end
end
