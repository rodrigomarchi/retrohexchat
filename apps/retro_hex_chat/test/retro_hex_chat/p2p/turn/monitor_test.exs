defmodule RetroHexChat.P2P.Turn.MonitorTest do
  @moduledoc """
  The monitor closes a listener's socket once the listener is gone. On a node
  shutting down the socket is often closed already, and that is not an error.
  """
  use ExUnit.Case, async: true

  @moduletag :unit

  alias RetroHexChat.P2P.Turn.Monitor

  defp dead_pid do
    pid = spawn(fn -> :ok end)
    ref = Process.monitor(pid)
    assert_receive {:DOWN, ^ref, :process, ^pid, _reason}
    pid
  end

  test "closes the socket of a listener that is gone" do
    {:ok, socket} = :socket.open(:inet, :dgram, :udp)

    assert Monitor.start(dead_pid(), socket) == :ok
    assert :socket.close(socket) == {:error, :closed}
  end

  test "is fine when the socket was closed already" do
    {:ok, socket} = :socket.open(:inet, :dgram, :udp)
    :ok = :socket.close(socket)

    assert Monitor.start(dead_pid(), socket) == :ok
  end
end
