defmodule RetroHexChat.FlightTest do
  @moduledoc """
  Identical reads at the same moment are done once; nothing outlives the read.
  """
  use ExUnit.Case, async: false

  @moduletag :unit

  alias RetroHexChat.Flight

  setup do
    previous = Application.get_env(:retro_hex_chat, :flight)
    Application.put_env(:retro_hex_chat, :flight, true)
    on_exit(fn -> Application.put_env(:retro_hex_chat, :flight, previous) end)
    :ok
  end

  # A read that reports itself, then waits to be let go, so callers can pile
  # up behind it.
  defp held_read(test, value) do
    fn ->
      send(test, {:reading, self()})

      receive do
        :go -> value
      end
    end
  end

  defp key, do: {__MODULE__, make_ref()}

  # Returns once `n` callers are waiting on `key`'s read.
  defp waiting(key, n) do
    case :sys.get_state(Flight).flights do
      %{^key => %{waiters: waiters}} when length(waiters) >= n ->
        :ok

      _ ->
        :erlang.yield()
        waiting(key, n)
    end
  end

  test "callers asking while a read is in flight share it" do
    test = self()
    key = key()

    leader = Task.async(fn -> Flight.run(key, held_read(test, :page)) end)
    assert_receive {:reading, reader}

    waiters =
      for _ <- 1..20 do
        Task.async(fn -> Flight.run(key, fn -> send(test, :read_again) && :other end) end)
      end

    waiting(key, 20)
    send(reader, :go)

    assert Task.await(leader) == :page
    assert Enum.map(waiters, &Task.await/1) == List.duplicate(:page, 20)
    refute_received :read_again
  end

  test "nothing is kept once the read lands" do
    key = key()
    assert Flight.run(key, fn -> :first end) == :first
    assert Flight.run(key, fn -> :second end) == :second
  end

  test "different keys are different reads" do
    assert Flight.run(key(), fn -> :a end) == :a
    assert Flight.run(key(), fn -> :b end) == :b
  end

  test "when the reader fails, each waiter reads for itself" do
    test = self()
    key = key()

    leader =
      Task.async(fn ->
        try do
          Flight.run(key, fn ->
            send(test, {:reading, self()})

            receive do
              :fail -> raise "the page could not be read"
            end
          end)
        rescue
          RuntimeError -> :raised
        end
      end)

    assert_receive {:reading, reader}
    waiter = Task.async(fn -> Flight.run(key, fn -> :own_read end) end)
    waiting(key, 1)
    send(reader, :fail)

    assert Task.await(leader) == :raised
    assert Task.await(waiter) == :own_read
  end

  test "when the reader dies, each waiter reads for itself" do
    test = self()
    key = key()

    reader =
      spawn(fn ->
        Flight.run(key, fn ->
          send(test, :reading)
          Process.sleep(:infinity)
        end)
      end)

    assert_receive :reading
    waiter = Task.async(fn -> Flight.run(key, fn -> :own_read end) end)
    waiting(key, 1)
    Process.exit(reader, :kill)

    assert Task.await(waiter) == :own_read
  end

  test "switched off, every caller reads" do
    Application.put_env(:retro_hex_chat, :flight, false)
    test = self()
    key = key()

    leader = Task.async(fn -> Flight.run(key, held_read(test, :one)) end)
    assert_receive {:reading, reader}
    assert Flight.run(key, fn -> :mine end) == :mine
    send(reader, :go)
    assert Task.await(leader) == :one
  end
end
