defmodule RetroHexChatWeb.Load.VisitorBurstTest do
  @moduledoc """
  A burst of visitors arriving at once, then leaving at once — what the
  production outage looked like — measured process by process.

  Excluded from every suite; run it on its own, ideally with production's
  scheduler count:

      ELIXIR_ERL_OPTIONS="+S 3:3" LOAD_SIZES=25,50,100,200 \\
        mix test --only load test/load/visitor_burst_test.exs

  (from `apps/retro_hex_chat_web`; `--only "test:test <name>"` picks one scenario).

  `LOAD_PATH` picks the address the visitors open (default `/`).
  `LOAD_GATE=1` turns the report into a verdict: no visitor may fail, and the
  server's cost per visitor at the largest size may be at most twice what it
  is at the smallest — linear, not quadratic.

  Besides the visitor burst, members signing in together (`LOAD_MEMBERS`) and
  a line said to everybody watching (`LOAD_READERS`, `LOAD_LINES`) are
  measured the same way. Only the server is counted: the test's own clients,
  which production does not have, are reported apart.
  """
  use RetroHexChatWeb.LiveViewCase, async: false

  alias Ecto.Adapters.SQL.Sandbox
  alias RetroHexChat.Channels.Server
  alias RetroHexChat.Chat.Service
  alias RetroHexChat.Topics

  @moduletag :load
  @moduletag timeout: :infinity

  @mount_timeout 180_000

  # A run outlasts the sandbox's default ownership; the database stays this
  # test's for as long as the burst takes.
  setup do
    # The case's own owner is shared already; this one takes its place.
    Sandbox.mode(RetroHexChat.Repo, :manual)

    owner =
      Sandbox.start_owner!(RetroHexChat.Repo,
        shared: true,
        ownership_timeout: :infinity
      )

    on_exit(fn -> Sandbox.stop_owner(owner) end)

    # One database for the whole run, as in production: identical reads at
    # the same moment are shared, as they are there.
    flight = Application.get_env(:retro_hex_chat, :flight)
    Application.put_env(:retro_hex_chat, :flight, true)
    on_exit(fn -> Application.put_env(:retro_hex_chat, :flight, flight) end)
    :ok
  end

  @quiet_ms 300

  test "a burst of visitors, arriving and leaving" do
    Application.put_env(:phoenix_live_view, :test_warnings, missing_form_id: :ignore)
    on_exit(fn -> Application.delete_env(:phoenix_live_view, :test_warnings) end)

    sizes =
      "LOAD_SIZES"
      |> System.get_env("25,50,100,200")
      |> String.split(",", trim: true)
      |> Enum.map(&String.to_integer/1)

    path = System.get_env("LOAD_PATH", "/")

    # One visitor first, so the default channel and the caches exist before
    # anything is measured.
    {:ok, _warm, _html} = live(build_conn(), path)

    IO.puts("\n=== visitor burst on #{path}, #{System.schedulers_online()} schedulers ===")

    results = for n <- sizes, do: n |> burst(path) |> tap(&report/1)

    if System.get_env("LOAD_GATE") == "1", do: gate!(results)
  end

  test "members signing in together" do
    Application.put_env(:phoenix_live_view, :test_warnings, missing_form_id: :ignore)
    on_exit(fn -> Application.delete_env(:phoenix_live_view, :test_warnings) end)

    n = String.to_integer(System.get_env("LOAD_MEMBERS", "100"))
    extra = String.to_integer(System.get_env("LOAD_EXTRA", "20"))
    lobby = Server.default_channel()
    member = fn i -> chat_conn(build_conn(), "Member#{i}x#{uid()}") end
    {:ok, _warm, _html} = live(build_conn(), "/")

    result = burst(n, "/", member)
    report(Map.put(result, :title, "#{n} members signing in"))
    if System.get_env("LOAD_GATE") == "1", do: assert(result.failed == [])

    # What each further member costs the ones already there.
    {tasks, arrivals} = arrive(n, "/", member)
    settle(lobby)
    present = view_pids(arrivals)
    clients = client_pids(tasks, arrivals)
    before = reductions()
    profiling = profile_start(present)

    {extra_tasks, extra_arrivals} = arrive(extra, "/", fn i -> member.(n + i) end)
    settle_views(lobby, present ++ view_pids(extra_arrivals))

    spent =
      server_reductions(
        before,
        reductions(),
        MapSet.union(clients, client_pids(extra_tasks, extra_arrivals))
      )

    IO.puts("""

    === #{extra} members arriving while #{n} are there ===
    server reductions: #{div(spent, 1000)}k, #{div(spent, max(extra, 1))} per arrival, #{div(spent, max(extra * n, 1))} per arrival per member present
    #{profile_stop(profiling, "the #{n} members' LiveViews already there")}
    """)

    leave(tasks ++ extra_tasks, present ++ view_pids(extra_arrivals))
  end

  test "a line said to everybody watching" do
    Application.put_env(:phoenix_live_view, :test_warnings, missing_form_id: :ignore)
    on_exit(fn -> Application.delete_env(:phoenix_live_view, :test_warnings) end)

    readers = String.to_integer(System.get_env("LOAD_READERS", "200"))
    lines = String.to_integer(System.get_env("LOAD_LINES", "20"))
    lobby = Server.default_channel()

    {tasks, arrivals} = arrive(readers, "/")
    settle(lobby)
    views = view_pids(arrivals)
    clients = client_pids(tasks, arrivals)

    author = "Speaker#{uid()}"
    {:ok, _} = Server.join(lobby, author)
    before = reductions()
    profiling = profile_start(views)

    for i <- 1..lines,
        do:
          {:ok, _} =
            Service.send_message(
              lobby,
              author,
              "line #{i} **bold**",
              "message",
              content_format: "markdown"
            )

    settle_views(lobby, views)
    spent = server_reductions(before, reductions(), clients)

    IO.puts("""

    === #{lines} lines said to #{length(views)} visitors watching ===
    server reductions: #{div(spent, 1000)}k, #{div(spent, max(lines * length(views), 1))} per line per reader
    #{profile_stop(profiling, "the #{length(views)} readers' LiveViews")}
    """)

    leave(tasks, views)
  end

  # With LOAD_PROFILE=1, where the given processes spend their time between
  # `profile_start/1` and `profile_stop/2`, function by function.
  defp profile_start(pids) do
    if System.get_env("LOAD_PROFILE") == "1" do
      Mix.ensure_application!(:tools)
      {:ok, _} = :tprof.start(%{type: :call_time})
      :tprof.set_pattern(:_, :_, :_)
      :tprof.enable_trace(pids, %{set_on_spawn: false})
      pids
    end
  end

  defp profile_stop(nil, _title), do: ""

  defp profile_stop(pids, title) do
    :tprof.disable_trace(pids)
    {type, raw} = :tprof.collect()
    :tprof.stop()
    profile_section(title, type, raw, MapSet.new(pids))
  end

  # The verdict on a series of bursts: nobody failed, and the server's cost per
  # visitor grows at most twofold from the smallest burst to the largest.
  defp gate!(results) do
    for r <- results, do: assert(r.failed == [], "#{length(r.failed)} of #{r.n} visitors failed")

    [first | _] = results
    last = List.last(results)
    per = fn r -> r.server_arrival / max(r.ok, 1) end

    assert per.(last) <= 2 * per.(first),
           "the server's cost per visitor grew from #{trunc(per.(first))} at #{first.n} " <>
             "to #{trunc(per.(last))} at #{last.n}"
  end

  test "what an arrival costs the visitors already there" do
    Application.put_env(:phoenix_live_view, :test_warnings, missing_form_id: :ignore)
    on_exit(fn -> Application.delete_env(:phoenix_live_view, :test_warnings) end)

    base = String.to_integer(System.get_env("LOAD_BASE", "100"))
    extra = String.to_integer(System.get_env("LOAD_EXTRA", "20"))
    path = System.get_env("LOAD_PATH", "/")
    lobby = Server.default_channel()

    {base_tasks, base_arrivals} = arrive(base, path)
    settle(lobby)
    present = view_pids(base_arrivals)

    guest_names = Process.whereis(RetroHexChat.Accounts.GuestNames)
    traced = [lobby_pid(lobby), guest_names | present]

    # :tprof ships in OTP's tools, which Mix leaves off the code path.
    Mix.ensure_application!(:tools)
    {:ok, _} = :tprof.start(%{type: :call_time})
    :tprof.set_pattern(:_, :_, :_)
    :tprof.enable_trace(traced, %{set_on_spawn: false})

    {extra_tasks, extra_arrivals} = arrive(extra, path)
    settle(lobby)

    :tprof.disable_trace(traced)
    {type, raw} = :tprof.collect()
    :tprof.stop()

    IO.puts("""

    === #{extra} visitors arriving while #{base} are watching #{path} ===
    #{profile_section("the #{base} visitor LiveViews already there", type, raw, MapSet.new(present))}
    #{profile_section("channel #{lobby}", type, raw, MapSet.new([lobby_pid(lobby)]))}
    #{profile_section("GuestNames", type, raw, MapSet.new([guest_names]))}
    """)

    leave(base_tasks ++ extra_tasks, present ++ view_pids(extra_arrivals))
  end

  # Own time (microseconds) per function, summed over the given processes.
  defp profile_section(title, type, raw, pids) do
    rows =
      for {m, f, a, per_pid} <- raw,
          spent =
            for({pid, _count, us} <- per_pid, MapSet.member?(pids, pid), do: us) |> Enum.sum(),
          calls =
            for({pid, count, _us} <- per_pid, MapSet.member?(pids, pid), do: count) |> Enum.sum(),
          spent > 0,
          do: {"#{inspect(m)}.#{f}/#{a}", calls, spent}

    total = rows |> Enum.map(&elem(&1, 2)) |> Enum.sum()

    lines =
      rows
      |> Enum.sort_by(&elem(&1, 2), :desc)
      |> Enum.take(String.to_integer(System.get_env("LOAD_PROFILE_ROWS", "25")))
      |> Enum.map_join("\n", fn {mfa, calls, us} ->
        "  #{String.pad_leading(Integer.to_string(div(us, 1000)), 7)} ms #{String.pad_leading(Integer.to_string(div(us * 100, max(total, 1))), 3)}% #{String.pad_leading(Integer.to_string(calls), 9)} calls  #{mfa}"
      end)

    "--- #{title}: #{div(total, 1000)} ms #{type} ---\n" <> lines
  end

  defp burst(n, path, conn \\ fn _i -> build_conn() end) do
    lobby = Server.default_channel()
    probe = start_probe(lobby)
    sampler = start_sampler(lobby)
    before = reductions()
    t0 = now()

    {tasks, arrivals} = arrive(n, path, conn)
    mounted_at = now() - t0
    view_pids = view_pids(arrivals)
    settle_views(lobby, view_pids)
    server_settled_at = now() - t0
    settle(lobby)
    arrived_at = now() - t0 - @quiet_ms
    after_arrival = reductions()
    arrival_probe = probe_counts(probe)

    proxy_pids = for {:mounted, _t, _ms, _pid, proxy} <- arrivals, do: proxy
    clients = client_pids(tasks, arrivals)

    memory = %{
      views: memory_of(view_pids),
      clients: memory_of(MapSet.to_list(clients)),
      node: :erlang.memory(:total)
    }

    t1 = now()
    leave(tasks, view_pids)
    settle(lobby)
    left_at = now() - t1 - @quiet_ms
    after_leaving = reductions()

    %{
      n: n,
      ok: length(view_pids),
      failed: for({:failed, _t, ms, why} <- arrivals, do: {ms, why}),
      mount_ms: arrivals |> Enum.map(&elem(&1, 2)) |> Enum.sort(),
      mounted_at: mounted_at,
      server_settled_at: server_settled_at,
      server_arrival: server_reductions(before, after_arrival, clients),
      memory: memory,
      arrived_at: arrived_at,
      left_at: left_at,
      arrival: diff(before, after_arrival, lobby, view_pids, proxy_pids),
      leaving: diff(after_arrival, after_leaving, lobby, view_pids, proxy_pids),
      arrival_broadcasts: arrival_probe,
      leaving_broadcasts: subtract(probe_counts(probe), arrival_probe),
      lobby_queue_max: stop_sampler(sampler)
    }
    |> tap(fn _ -> Process.exit(probe, :kill) end)
  end

  # Each visitor opens the address from a process of its own and stays until
  # told to leave.
  defp arrive(n, path, conn \\ fn _i -> build_conn() end) do
    parent = self()
    {:ok, test_sup} = ExUnit.fetch_test_supervisor()

    tasks = for i <- 1..n, do: Task.async(fn -> visit(parent, test_sup, conn.(i), path) end)

    {tasks, collect(n, [])}
  end

  # One visitor: opens the address, says how it went, and stays until told to
  # leave. LiveViewTest drives a view only from a test process; each visitor
  # here is one, sharing the test's supervisor.
  defp visit(parent, test_sup, conn, path) do
    ExUnit.OnExitHandler.register(self())
    ExUnit.OnExitHandler.put_supervisor(self(), test_sup)
    started = now()

    result =
      try do
        live(conn, path)
      catch
        kind, reason -> {:error, {kind, reason}}
      end

    case result do
      {:ok, view, _html} ->
        send(parent, {:mounted, self(), now() - started, view.pid, elem(view.proxy, 2)})

      other ->
        send(parent, {:failed, self(), now() - started, other})
    end

    receive do
      :leave -> close(result)
    end
  end

  # The client goes, as a closed tab does; its LiveView follows.
  defp close({:ok, view, _html}), do: Process.exit(elem(view.proxy, 2), :shutdown)
  defp close(_not_mounted), do: :ok

  defp leave(tasks, view_pids) do
    refs = Enum.map(view_pids, &Process.monitor/1)
    Enum.each(tasks, &send(&1.pid, :leave))
    Enum.each(tasks, &Task.await(&1, 60_000))

    Enum.each(refs, fn ref ->
      receive do
        {:DOWN, ^ref, _, _, _} -> :ok
      after
        60_000 -> flunk("a visitor's LiveView outlived its client")
      end
    end)
  end

  defp view_pids(arrivals), do: for({:mounted, _t, _ms, pid, _proxy} <- arrivals, do: pid)

  defp collect(0, acc), do: acc

  defp collect(n, acc) do
    receive do
      {:mounted, _, _, _, _} = msg -> collect(n - 1, [msg | acc])
      {:failed, _, _, _} = msg -> collect(n - 1, [msg | acc])
    after
      @mount_timeout -> flunk("#{n} visitors never finished mounting")
    end
  end

  # The burst is over when the channel's mailbox is empty and nothing has been
  # broadcast on it for a while.
  defp settle(lobby) do
    pid = lobby_pid(lobby)
    Stream.repeatedly(fn -> Process.sleep(@quiet_ms) end) |> Enum.find(fn _ -> quiet?(pid) end)
  end

  defp quiet?(nil), do: true

  defp quiet?(pid) do
    {:message_queue_len, len} = Process.info(pid, :message_queue_len) || {:message_queue_len, 0}
    len == 0 and :erlang.statistics(:total_run_queue_lengths) == 0
  end

  defp lobby_pid(lobby) do
    case Registry.lookup(RetroHexChat.Channels.ChannelRegistry, lobby) do
      [{pid, _}] -> pid
      [] -> nil
    end
  end

  # The server has caught up when the channel and every LiveView of the burst
  # have empty mailboxes — whatever the test's own clients still have to do.
  defp settle_views(lobby, views) do
    pids = [lobby_pid(lobby) | views]

    Stream.repeatedly(fn -> Process.sleep(10) end)
    |> Enum.find(fn _ -> Enum.all?(pids, &empty_mailbox?/1) end)
  end

  defp empty_mailbox?(nil), do: true

  defp empty_mailbox?(pid) do
    case Process.info(pid, :message_queue_len) do
      {:message_queue_len, len} -> len == 0
      nil -> true
    end
  end

  # The test's side of each visitor: its task and its LiveViewTest client.
  defp client_pids(tasks, arrivals) do
    MapSet.new(
      [self() | Enum.map(tasks, & &1.pid)] ++
        for({:mounted, _t, _ms, _pid, proxy} <- arrivals, do: proxy)
    )
  end

  defp memory_of(pids) do
    pids
    |> Enum.map(fn pid ->
      case Process.info(pid, :memory) do
        {:memory, bytes} -> bytes
        nil -> 0
      end
    end)
    |> Enum.sum()
  end

  # Everything the node did between the two readings, the test's clients left
  # out: the cost production would pay.
  defp server_reductions(before, later, clients) do
    later
    |> Enum.reject(fn {pid, _r} -> MapSet.member?(clients, pid) end)
    |> Enum.map(fn {pid, r} -> r - Map.get(before, pid, 0) end)
    |> Enum.filter(&(&1 > 0))
    |> Enum.sum()
  end

  # ── what the channel broadcast ───────────────────────────────

  defp start_probe(lobby) do
    spawn(fn ->
      Phoenix.PubSub.subscribe(RetroHexChat.PubSub, Topics.channel(lobby))
      probe_loop(%{})
    end)
  end

  defp probe_loop(counts) do
    receive do
      {:counts, from} ->
        send(from, {:counts, counts})
        probe_loop(counts)

      msg ->
        probe_loop(Map.update(counts, tag(msg), 1, &(&1 + 1)))
    end
  end

  defp tag(msg) when is_tuple(msg), do: elem(msg, 0)
  defp tag(msg), do: msg

  defp probe_counts(probe) do
    send(probe, {:counts, self()})
    receive do: ({:counts, counts} -> counts)
  end

  defp subtract(a, b), do: Map.new(a, fn {k, v} -> {k, v - Map.get(b, k, 0)} end)

  # ── the channel's mailbox, sampled ───────────────────────────

  defp start_sampler(lobby) do
    spawn(fn -> sample(lobby, 0) end)
  end

  defp sample(lobby, max) do
    receive do
      {:stop, from} -> send(from, {:max, max})
    after
      5 ->
        len =
          with pid when is_pid(pid) <- lobby_pid(lobby),
               {:message_queue_len, len} <- Process.info(pid, :message_queue_len) do
            len
          else
            _ -> 0
          end

        sample(lobby, max(max, len))
    end
  end

  defp stop_sampler(pid) do
    send(pid, {:stop, self()})
    receive do: ({:max, max} -> max)
  end

  # ── CPU, as reductions, by kind of process ───────────────────

  defp reductions do
    for pid <- Process.list(),
        {:reductions, r} <- [Process.info(pid, :reductions)],
        into: %{},
        do: {pid, r}
  end

  defp diff(before, later, lobby, view_pids, proxy_pids) do
    lobby_pid = lobby_pid(lobby)
    views = MapSet.new(view_pids)
    proxies = MapSet.new(proxy_pids)
    pids = Enum.uniq(Map.keys(before) ++ Map.keys(later))

    by_kind =
      Enum.reduce(pids, %{}, fn pid, acc ->
        spent = Map.get(later, pid, Map.get(before, pid, 0)) - Map.get(before, pid, 0)

        kind =
          cond do
            pid == lobby_pid -> "channel #{lobby}"
            MapSet.member?(views, pid) -> "visitor LiveViews"
            MapSet.member?(proxies, pid) -> "test clients (not in prod)"
            true -> name_of(pid)
          end

        Map.update(acc, kind, spent, &(&1 + spent))
      end)

    by_kind |> Enum.filter(fn {_k, v} -> v > 0 end) |> Enum.sort_by(&elem(&1, 1), :desc)
  end

  defp name_of(pid) do
    case Process.info(pid, [:registered_name, :dictionary]) do
      [registered_name: name, dictionary: _] when is_atom(name) and name != [] ->
        inspect(name)

      [registered_name: _, dictionary: dict] ->
        case Keyword.get(dict, :"$initial_call") do
          {m, f, a} -> "#{inspect(m)}.#{f}/#{a}"
          _ -> "other (dead or anonymous)"
        end

      nil ->
        "other (dead or anonymous)"
    end
  end

  # ── the report ───────────────────────────────────────────────

  defp report(r) do
    pct = fn p ->
      Enum.at(r.mount_ms, min(length(r.mount_ms) - 1, trunc(length(r.mount_ms) * p)))
    end

    IO.puts("""

    --- #{Map.get(r, :title, "#{r.n} visitors")}: #{r.ok} mounted, #{length(r.failed)} failed ---
    mount ms  p50=#{pct.(0.5)}  p95=#{pct.(0.95)}  max=#{List.last(r.mount_ms)}
    all mounted after #{r.mounted_at} ms; the server caught up after #{r.server_settled_at} ms
    (the test's clients after #{r.arrived_at} ms); left in #{r.left_at} ms
    server reductions on arrival: #{div(r.server_arrival, 1000)}k, #{div(r.server_arrival, max(r.ok, 1))} per visitor
    memory: visitor LiveViews #{mb(r.memory.views)} MB (#{div(r.memory.views, max(r.ok, 1) * 1024)} KB each), test clients #{mb(r.memory.clients)} MB, node #{mb(r.memory.node)} MB
    channel mailbox max: #{r.lobby_queue_max}
    broadcasts on arrival: #{inspect(r.arrival_broadcasts)}
    broadcasts on leaving: #{inspect(r.leaving_broadcasts)}
    reductions on arrival (top):
    #{top(r.arrival)}
    reductions on leaving (top):
    #{top(r.leaving)}
    """)

    Enum.take(r.failed, 3)
    |> Enum.each(fn {ms, why} ->
      IO.puts("  failed after #{ms} ms: #{inspect(why, limit: 8)}")
    end)
  end

  defp top(rows) do
    total = rows |> Enum.map(&elem(&1, 1)) |> Enum.sum()

    rows
    |> Enum.take(8)
    |> Enum.map_join("\n", fn {k, v} ->
      "  #{String.pad_leading(Integer.to_string(div(v, 1000)), 9)}k  #{String.pad_leading(Integer.to_string(div(v * 100, max(total, 1))), 3)}%  #{k}"
    end)
    |> Kernel.<>("\n  #{String.pad_leading(Integer.to_string(div(total, 1000)), 9)}k  total")
  end

  defp mb(bytes), do: div(bytes, 1024 * 1024)

  defp now, do: System.monotonic_time(:millisecond)
end
