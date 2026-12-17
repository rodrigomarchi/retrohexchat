defmodule RetroHexChatWeb.DashboardHistoryTest do
  @moduledoc """
  The LiveDashboard history handlers look up their buffer in a registry that
  belongs to another application. A node shutting down stops that application
  while Ecto and the VM poller still emit events, so every handler raised and
  was detached with an error. Detaching them first keeps the shutdown quiet.
  """
  use ExUnit.Case, async: false

  @moduletag :unit

  alias RetroHexChatWeb.DashboardHistory

  @event [:dashboard_history_test, :event]

  defp attach(id) do
    :ok = :telemetry.attach(id, @event, fn _e, _m, _md, _c -> :ok end, nil)
    on_exit(fn -> :telemetry.detach(id) end)
  end

  defp handler_ids, do: @event |> :telemetry.list_handlers() |> Enum.map(& &1.id)

  test "detaches the history handlers and leaves every other handler attached" do
    history = "[:dashboard_history_test, :event, :value]-history-0-#PID<0.1.0>"
    other = "dashboard-history-test-other"
    attach(history)
    attach(other)

    assert DashboardHistory.detach_handlers() >= 1
    assert handler_ids() == [other]
  end

  test "the web application detaches them before it stops" do
    history = "[:dashboard_history_test, :event, :value]-history-1-#PID<0.2.0>"
    attach(history)

    assert RetroHexChatWeb.Application.prep_stop(:state) == :state
    refute history in handler_ids()
  end
end
