defmodule RetroHexChat.P2P.Turn.Monitor do
  @moduledoc false
  require Logger

  @spec start(pid(), :socket.socket()) :: :ok
  def start(pid, socket) do
    ref = Process.monitor(pid)

    receive do
      {:DOWN, ^ref, :process, _object, _reason} ->
        Logger.debug("Closing TURN socket #{inspect(socket)}")
        close(socket)
    end
  end

  # On a node shutting down the socket is often closed already.
  @spec close(:socket.socket()) :: :ok
  defp close(socket) do
    case :socket.close(socket) do
      :ok -> :ok
      {:error, :closed} -> :ok
    end
  end
end
