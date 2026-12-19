defmodule RetroHexChatWeb.PromExTest do
  use RetroHexChatWeb.ConnCase, async: false

  alias PromEx.MetricTypes.Event
  alias PromEx.MetricTypes.Polling
  alias RetroHexChat.Net.ClientTelemetry
  alias RetroHexChat.PromEx.Plugins.Domain
  alias RetroHexChat.PromEx.Plugins.Oban, as: ObanPlugin

  describe "RetroHexChat.PromEx.plugins/0" do
    test "includes domain metrics and Ecto before the Repo starts" do
      assert [
               Domain,
               {RetroHexChat.PromEx.Plugins.Instance, poll_rate: 15_000},
               {PromEx.Plugins.Ecto,
                repos: [RetroHexChat.Repo], metric_prefix: [:retro_hex_chat_web, :prom_ex, :ecto]},
               {RetroHexChat.PromEx.Plugins.Oban,
                oban_supervisors: [Oban],
                poll_rate: 5_000,
                metric_prefix: [:retro_hex_chat, :prom_ex, :oban]}
             ] = RetroHexChat.PromEx.plugins()
    end
  end

  describe "Domain.event_metrics/1" do
    test "exports P2P game session metrics to Prometheus" do
      # The LiveDashboard metric list is a separate surface; only what this
      # plugin declares reaches /metrics and therefore Grafana.
      names =
        [metric_prefix: [:retro_hex_chat, :domain]]
        |> Domain.event_metrics()
        |> List.wrap()
        |> Enum.flat_map(& &1.metrics)
        |> Enum.map(& &1.name)

      assert [:retro_hex_chat, :domain, :games, :session, :samples, :total] in names
      assert [:retro_hex_chat, :domain, :games, :session, :render_fps] in names
      assert [:retro_hex_chat, :domain, :games, :session, :state_gap, :milliseconds] in names
      assert [:retro_hex_chat, :domain, :games, :session, :rtt, :milliseconds] in names
      assert [:retro_hex_chat, :domain, :games, :session, :state_drops, :total] in names
      assert [:retro_hex_chat, :domain, :games, :session, :stalls, :total] in names
    end

    test "tags game metrics by the role that reported them" do
      metric =
        [metric_prefix: [:retro_hex_chat, :domain]]
        |> Domain.event_metrics()
        |> List.wrap()
        |> Enum.flat_map(& &1.metrics)
        |> Enum.find(&(&1.name == [:retro_hex_chat, :domain, :games, :session, :render_fps]))

      # Host versus guest is the comparison the whole thing exists to make.
      assert :role in metric.tags
      assert :game_id in metric.tags

      assert metric.tag_values.(%{game_id: "hex_pong", role: "guest"}) == %{
               game_id: "hex_pong",
               role: "guest"
             }
    end
  end

  describe "Domain outbound HTTP metrics" do
    test "label requests by client and outcome only, never by address" do
      %Event{metrics: metrics} = Domain.event_metrics([])
      event = ClientTelemetry.event()

      counter =
        Enum.find(
          metrics,
          &(&1.name == [:retro_hex_chat, :domain, :http_client, :requests, :total])
        )

      duration =
        Enum.find(
          metrics,
          &(&1.name == [:retro_hex_chat, :domain, :http_client, :request, :duration, :seconds])
        )

      assert counter.event_name == event
      assert counter.tags == [:client, :outcome]
      assert duration.event_name == event
      assert duration.tags == [:client]
      assert duration.unit == :second
    end
  end

  describe "Domain bot output metrics" do
    # Every room a bot speaks in would be a series of its own, and the rooms
    # grow with the server; the dashboards read bots, never rooms.
    test "label a bot's output by bot, never by channel" do
      %Event{metrics: metrics} = Domain.event_metrics([])

      bot_metrics =
        Enum.filter(metrics, &match?([:retro_hex_chat, :domain, :bots, :output | _], &1.name))

      assert length(bot_metrics) == 3
      refute Enum.any?(bot_metrics, &(:channel in &1.tags))

      sent = Enum.find(bot_metrics, &(&1.name |> List.last() == :total and :type in &1.tags))
      assert sent.tags == [:bot, :type]
    end
  end

  describe "RetroHexChat.PromEx.Plugins.Instance" do
    alias RetroHexChat.PromEx.Plugins.Instance, as: InstancePlugin
    alias RetroHexChat.SystemInfo.Instance

    test "declares one unlabelled gauge per count, each fed by the poll" do
      %Polling{metrics: metrics} = InstancePlugin.polling_metrics([])
      measured = Map.keys(InstancePlugin.measurements(%Instance{}))

      assert Enum.map(metrics, &List.last(&1.name)) |> Enum.sort() == Enum.sort(measured)

      for metric <- metrics do
        assert %Telemetry.Metrics.LastValue{tags: []} = metric
        assert metric.event_name == [:retro_hex_chat, :instance, :poll]
        assert [:retro_hex_chat, :instance | _rest] = metric.name
      end
    end

    test "emits the current reading under the poll event" do
      ref = :telemetry_test.attach_event_handlers(self(), [[:retro_hex_chat, :instance, :poll]])
      on_exit(fn -> :telemetry.detach(ref) end)

      assert :ok = InstancePlugin.execute_instance_metrics()

      assert_receive {[:retro_hex_chat, :instance, :poll], ^ref, measurements, %{}}
      assert Enum.all?(Map.values(measurements), &(is_integer(&1) and &1 >= 0))
    end

    test "takes no reading, and says nothing, while what it reads is not running" do
      ref = :telemetry_test.attach_event_handlers(self(), [[:retro_hex_chat, :instance, :poll]])
      on_exit(fn -> :telemetry.detach(ref) end)

      log =
        ExUnit.CaptureLog.capture_log(fn ->
          assert :ok =
                   InstancePlugin.execute_instance_metrics([
                     RetroHexChat.Presence.Tracker,
                     :"Elixir.RetroHexChat.NotStartedYet"
                   ])
        end)

      refute_received {[:retro_hex_chat, :instance, :poll], ^ref, _measurements, _metadata}
      assert log == ""
    end
  end

  describe "plugins/0" do
    test "includes the expected runtime instrumentation plugins" do
      plugins = RetroHexChatWeb.PromEx.plugins()

      assert {PromEx.Plugins.Application, deps: [:phoenix, :phoenix_live_view, :bandit, :prom_ex]} in plugins

      assert PromEx.Plugins.Beam in plugins

      assert {PromEx.Plugins.Phoenix,
              endpoint: RetroHexChatWeb.Endpoint,
              router: RetroHexChatWeb.Router,
              event_prefix: [:phoenix, :endpoint]} in plugins

      assert PromEx.Plugins.PhoenixLiveView in plugins
      refute {PromEx.Plugins.Ecto, repos: [RetroHexChat.Repo]} in plugins
    end
  end

  describe "dashboards/0" do
    test "declares the built-in dashboards provisioned by infra" do
      assert {:prom_ex, "ecto.json"} in RetroHexChat.PromEx.dashboards()
      assert {:prom_ex, "oban.json"} in RetroHexChat.PromEx.dashboards()

      assert {:prom_ex, "application.json"} in RetroHexChatWeb.PromEx.dashboards()
      assert {:prom_ex, "beam.json"} in RetroHexChatWeb.PromEx.dashboards()
      assert {:prom_ex, "phoenix.json"} in RetroHexChatWeb.PromEx.dashboards()
      assert {:prom_ex, "phoenix_live_view.json"} in RetroHexChatWeb.PromEx.dashboards()
    end
  end

  describe "RetroHexChat.PromEx.Plugins.Domain.event_metrics/1" do
    test "declares low-cardinality operation measurement metrics" do
      %Event{metrics: metrics} = Domain.event_metrics([])

      counter =
        Enum.find(
          metrics,
          &(&1.event_name == [:retro_hex_chat, :observability, :operation, :counter])
        )

      value =
        Enum.find(
          metrics,
          &(&1.event_name == [:retro_hex_chat, :observability, :operation, :value])
        )

      assert counter.measurement == :value
      assert counter.tags == [:context, :operation, :result, :measurement]
      assert value.measurement == :value
      assert value.tags == [:context, :operation, :result, :measurement]
    end
  end

  describe "RetroHexChat.PromEx.Plugins.Oban.event_metrics/1" do
    test "buckets arbitrary binary exception reasons" do
      %Event{metrics: metrics} = ObanPlugin.event_metrics(oban_supervisors: [Oban])

      exception_metric =
        Enum.find(
          metrics,
          &(&1.event_name == [:oban, :job, :exception] and :error in &1.tags)
        )

      job = %Oban.Job{queue: "rss", state: "executing", worker: "RetroHexChat.Jobs.RSSPollWorker"}

      assert exception_metric.tag_values.(%{
               conf: %{name: Oban},
               job: job,
               kind: :error,
               reason: "database timeout for https://example.com/private/path"
             }).error == "binary_error"

      assert exception_metric.tag_values.(%{
               conf: %{name: Oban},
               job: job,
               kind: :error,
               reason: "http_503"
             }).error == "http_503"
    end
  end

  describe "RetroHexChatWeb.Telemetry.metrics/0" do
    test "declares live Oban metrics for the system metrics window" do
      oban_metrics =
        RetroHexChatWeb.Telemetry.metrics()
        |> Enum.filter(&(&1.reporter_options[:nav] == "Oban"))

      assert Enum.any?(oban_metrics, &(&1.event_name == [:oban, :job, :stop]))
      assert Enum.any?(oban_metrics, &(&1.event_name == [:oban, :job, :exception]))

      assert Enum.any?(
               oban_metrics,
               &(&1.event_name == [:prom_ex, :plugin, :oban, :queue, :length, :count])
             )
    end

    test "declares domain operation measurement metrics" do
      domain_metrics =
        RetroHexChatWeb.Telemetry.metrics()
        |> Enum.filter(&(&1.reporter_options[:nav] == "Domain"))

      assert Enum.any?(
               domain_metrics,
               &(&1.event_name == [:retro_hex_chat, :observability, :operation, :counter])
             )

      assert Enum.any?(
               domain_metrics,
               &(&1.event_name == [:retro_hex_chat, :observability, :operation, :value])
             )
    end
  end

  describe "GET /metrics" do
    test "returns Prometheus text format", %{conn: conn} do
      conn = get(conn, "/metrics")

      assert response_content_type(conn, :text) =~ "text/plain"
      assert response(conn, 200) =~ "retro_hex_chat_web_prom_ex"
      assert response(conn, 200) =~ "retro_hex_chat_web_prom_ex_ecto_repo_init_status_info"
      assert response(conn, 200) =~ ~s(repo="RetroHexChat.Repo")
    end
  end
end
