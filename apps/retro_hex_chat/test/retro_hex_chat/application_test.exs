defmodule RetroHexChat.ApplicationTest do
  use ExUnit.Case, async: true

  @moduletag :unit

  # A supervisor stops its children in the reverse of the order it started
  # them. A job still running while the node shuts down must find what it calls
  # alive, so Oban starts after every process the jobs reach for.
  @used_by_jobs [
    RetroHexChat.Repo,
    RetroHexChat.PubSub,
    RetroHexChat.Channels.Supervisor,
    RetroHexChat.Scraper.Cache,
    RetroHexChat.Radio.Cache,
    RetroHexChat.Bots.Supervisor
  ]

  test "Oban starts after what its jobs use, so it stops before them" do
    order = start_order()
    oban = Enum.find_index(order, &(&1 == Oban))

    for dependency <- @used_by_jobs do
      index = Enum.find_index(order, &(&1 == dependency))
      assert index, "#{inspect(dependency)} is not a child of RetroHexChat.Supervisor"
      assert index < oban, "#{inspect(dependency)} starts after Oban"
    end
  end

  test "Oban starts before the loader that starts the bots, which schedule jobs" do
    order = start_order()

    assert Enum.find_index(order, &(&1 == Oban)) <
             Enum.find_index(order, &(&1 == RetroHexChat.Bots.Loader))
  end

  defp start_order do
    Enum.map(RetroHexChat.Application.children(), fn spec ->
      case Supervisor.child_spec(spec, []) do
        %{id: Phoenix.PubSub.Supervisor} -> RetroHexChat.PubSub
        %{id: id} -> id
      end
    end)
  end
end
