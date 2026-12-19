defmodule RetroHexChat.PromEx.Plugins.Instance do
  @moduledoc """
  What the application is carrying right now, as Prometheus gauges: people
  signed in, visitors watching, rooms with somebody in them, calls, spaces,
  matches, TURN relays.

  Each is one number with no labels — a count of the whole node — read from
  `RetroHexChat.SystemInfo.Instance` on a timer. These are values that go up
  and down, so they are gauges (`last_value`): graph them as they are, never
  through `rate/1`.
  """

  use PromEx.Plugin

  alias RetroHexChat.SystemInfo.Instance

  require Logger

  @poll_event [:retro_hex_chat, :instance, :poll]
  @default_poll_rate 15_000

  # What `Instance.current/0` reads. PromEx starts ahead of all of them and
  # stops after them, so at each end of a node's life there are a few seconds
  # with the poller running and these gone: no reading is taken then.
  @sources [
    RetroHexChat.Channels.ChannelRegistry,
    RetroHexChat.Presence.Tracker,
    RetroHexChat.Accounts.GuestNames,
    RetroHexChat.Lobby.SessionRegistry,
    RetroHexChat.Arcade.SessionRegistry,
    RetroHexChat.P2P.Turn.AllocationRegistry,
    RetroHexChat.GroupCall.RoomSupervisor,
    RetroHexChat.GroupCall.PeerRegistry,
    RetroHexChat.VirtualSpace.Supervisor
  ]

  # field of `Instance` => what the gauge says
  @gauges [
    people_online: "People signed in to the chat.",
    visitors: "Visitors watching without an account, one per browser.",
    channels_occupied: "Channels with at least one person in them.",
    channels_running: "Channel processes running.",
    group_call_rooms: "Group call rooms open.",
    group_call_peers: "People connected to a group call.",
    virtual_spaces: "Virtual spaces running.",
    people_playing: "People playing a Retro Game.",
    game_sessions: "Two-player game sessions open.",
    arcade_sessions: "Solo arcade sessions open.",
    turn_allocations: "TURN relay allocations in use."
  ]

  @impl true
  def polling_metrics(opts) do
    metric_prefix = Keyword.get(opts, :metric_prefix, [:retro_hex_chat, :instance])

    Polling.build(
      :retro_hex_chat_instance_poll_metrics,
      Keyword.get(opts, :poll_rate, @default_poll_rate),
      {__MODULE__, :execute_instance_metrics, []},
      for {name, description} <- @gauges do
        last_value(metric_prefix ++ [name],
          event_name: @poll_event,
          measurement: name,
          description: description
        )
      end
    )
  end

  # telemetry_poller drops a measurement that raises and never calls it again,
  # so one bad reading — a presence shard restarting — would freeze every gauge
  # here for the life of the node. A failed reading is logged and skipped; the
  # next one runs.
  @doc false
  @spec execute_instance_metrics([atom()]) :: :ok
  def execute_instance_metrics(sources \\ @sources) do
    if Enum.all?(sources, &Process.whereis/1) do
      :telemetry.execute(@poll_event, measurements(Instance.current()), %{})
    end

    :ok
  rescue
    error ->
      Logger.warning("instance gauges skipped a reading: #{Exception.message(error)}")
      :ok
  catch
    :exit, reason ->
      Logger.warning("instance gauges skipped a reading: #{inspect(reason)}")
      :ok
  end

  @doc "The gauge values for one reading of the instance."
  @spec measurements(Instance.t()) :: %{atom() => non_neg_integer()}
  def measurements(%Instance{} = instance) do
    %{
      people_online: instance.people_online,
      visitors: instance.visitors,
      channels_occupied: instance.occupied_channels,
      channels_running: instance.channel_count,
      group_call_rooms: instance.group_call_rooms,
      group_call_peers: instance.group_call_peers,
      virtual_spaces: instance.virtual_spaces,
      people_playing: instance.people_playing,
      game_sessions: instance.game_sessions,
      arcade_sessions: instance.arcade_sessions,
      turn_allocations: instance.turn_allocations
    }
  end
end
