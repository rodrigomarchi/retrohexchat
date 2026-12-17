defmodule RetroHexChatWeb.DashboardHistory do
  @moduledoc """
  The telemetry handlers that keep LiveDashboard's metric history.

  `live_dashboard_history` attaches one handler per metric and never detaches
  them. Each handler finds its buffer through a registry owned by that library's
  application. A node shutting down stops that application while Ecto and the VM
  poller still emit events, so every handler raised `unknown registry` and
  telemetry detached it with an error line, on every deploy. Detaching them while
  the node is still whole keeps the shutdown quiet; nothing reads the history
  once the node is going away.
  """

  # The id the library gives each handler: "<metric name>-history-<index>-<pid>".
  @history_id ~r/-history-\d+-#PID<[\d.]+>$/

  @doc "Detaches every LiveDashboard history handler and returns how many there were."
  @spec detach_handlers() :: non_neg_integer()
  def detach_handlers do
    []
    |> :telemetry.list_handlers()
    |> Enum.filter(&history_handler?/1)
    |> Enum.count(&(:telemetry.detach(&1.id) == :ok))
  end

  @spec history_handler?(map()) :: boolean()
  defp history_handler?(%{id: id}) when is_binary(id), do: Regex.match?(@history_id, id)
  defp history_handler?(_handler), do: false
end
