defmodule RetroHexChat.Bots.Server do
  @moduledoc """
  GenServer managing a single bot instance.
  Subscribes to channel PubSub topics and dispatches messages/events
  to the bot's active capabilities.

  Supports stateful capabilities via `capability_states` and timer-driven
  capabilities via `capability_timers`.
  """
  use Gettext, backend: RetroHexChat.Gettext
  use GenServer, restart: :transient

  require Logger

  alias RetroHexChat.Bots.{Capabilities, Output, Queries, Registry}
  alias RetroHexChat.Channels
  alias RetroHexChat.Jobs
  alias RetroHexChat.Jobs.BotEventLogWorker
  alias RetroHexChat.Topics

  @pubsub RetroHexChat.PubSub

  # Most bots sit idle between a room's messages and a feed's polls, and an idle
  # process keeps whatever heap its last burst grew. Hibernating after a quiet
  # spell gives that memory back; a bot in a busy room never goes quiet long
  # enough to pay the wake-up. `:bot_hibernate_after_ms` overrides it.
  @hibernate_after_ms 15_000

  # Dispatch halts at the first capability that answers, so the order decides who
  # wins — and a map has no order worth relying on. Two bots with the same
  # capabilities but different key sets iterated differently, which is why a bot
  # could answer `!Bot roll` correctly while an identically configured sibling
  # answered `!Bot trivia start` with its mention response.
  #
  # Operator-defined commands come first: naming one is an explicit choice.
  # `mention` comes last — it is the fallback for being talked about, not to.
  @capability_priority [
    :custom_commands,
    :trivia,
    :dice,
    :rss,
    :scheduler,
    :llm,
    :script,
    :help,
    :greeter,
    :game,
    :moderation,
    :mention
  ]

  @type state :: %{
          bot_id: integer(),
          name: String.t(),
          nickname: String.t(),
          command_prefix: String.t(),
          created_by: String.t(),
          enabled: boolean(),
          cooldown_ms: non_neg_integer(),
          capabilities: [{atom(), module(), map()}],
          channels: %{String.t() => map()},
          custom_commands: %{String.t() => map()},
          last_response_at: %{String.t() => DateTime.t()},
          capability_states: %{atom() => map()},
          capability_timers: %{reference() => {atom(), term()}},
          stats: %{
            messages_handled: integer(),
            commands_processed: integer(),
            started_at: DateTime.t()
          }
        }

  # ── Public API ──────────────────────────────────────────────

  @spec start_link(map()) :: GenServer.on_start()
  def start_link(bot_data) do
    GenServer.start_link(__MODULE__, bot_data,
      name: Registry.via_tuple(bot_data.nickname),
      hibernate_after:
        Application.get_env(:retro_hex_chat, :bot_hibernate_after_ms, @hibernate_after_ms)
    )
  end

  @spec get_state(String.t()) :: {:ok, map()} | {:error, :not_found}
  def get_state(bot_nickname) do
    case Registry.lookup(bot_nickname) do
      {:ok, _pid} -> {:ok, GenServer.call(via(bot_nickname), :get_state)}
      {:error, :not_found} -> {:error, :not_found}
    end
  end

  @spec join_channel(String.t(), String.t()) :: :ok | {:error, term()}
  def join_channel(bot_nickname, channel_name) do
    GenServer.call(via(bot_nickname), {:join_channel, channel_name})
  end

  @spec part_channel(String.t(), String.t()) :: :ok | {:error, term()}
  def part_channel(bot_nickname, channel_name) do
    GenServer.call(via(bot_nickname), {:part_channel, channel_name})
  end

  @spec update_config(String.t(), map()) :: :ok
  def update_config(bot_nickname, updates) do
    GenServer.call(via(bot_nickname), {:update_config, updates})
  end

  @spec reload_capabilities(String.t(), map()) :: :ok
  def reload_capabilities(bot_nickname, capabilities) do
    GenServer.call(via(bot_nickname), {:reload_capabilities, capabilities})
  end

  @spec sync_capabilities(String.t(), map()) :: :ok
  def sync_capabilities(bot_nickname, capabilities) do
    GenServer.call(via(bot_nickname), {:sync_capabilities, capabilities})
  end

  @spec reload_commands(String.t(), map()) :: :ok
  def reload_commands(bot_nickname, commands) do
    GenServer.cast(via(bot_nickname), {:reload_commands, commands})
  end

  @doc """
  Hands the running bot what its capabilities read differently in one room,
  read from the database. A room it does not stand in is left alone.
  """
  @spec put_channel_overrides(String.t(), String.t(), map()) :: :ok
  def put_channel_overrides(bot_nickname, channel_name, overrides) do
    GenServer.cast(via(bot_nickname), {:put_channel_overrides, channel_name, overrides})
  end

  @spec set_enabled(String.t(), boolean()) :: :ok
  def set_enabled(bot_nickname, enabled) do
    GenServer.call(via(bot_nickname), {:set_enabled, enabled})
  end

  @spec get_capability_state(String.t(), atom()) :: {:ok, map()} | {:error, :not_found}
  def get_capability_state(bot_nickname, cap_name) do
    case Registry.lookup(bot_nickname) do
      {:ok, _pid} ->
        GenServer.call(via(bot_nickname), {:get_capability_state, cap_name})

      {:error, :not_found} ->
        {:error, :not_found}
    end
  end

  # ── Callbacks ───────────────────────────────────────────────

  @impl true
  def init(bot_data) do
    state = build_initial_state(bot_data)

    # Subscribe to channels and join channel processes
    Enum.each(state.channels, fn {channel_name, _} ->
      Phoenix.PubSub.subscribe(@pubsub, Topics.channel(channel_name))
      join_channel_process(channel_name, state.nickname)
    end)

    # Initialize capability timers (scheduler, rss, etc.)
    state = init_capability_timers(state)

    Logger.debug("Bot #{state.nickname} started with #{map_size(state.channels)} channels")
    {:ok, state}
  end

  @impl true
  def handle_call(:get_state, _from, state) do
    {:reply, state_to_map(state), state}
  end

  def handle_call({:get_capability_state, cap_name}, _from, state) do
    cap_state = Map.get(state.capability_states, cap_name, %{})
    {:reply, {:ok, cap_state}, state}
  end

  def handle_call({:join_channel, channel_name}, _from, state) do
    if Map.has_key?(state.channels, channel_name) do
      {:reply, {:error, dgettext("bots", "Already in channel")}, state}
    else
      Phoenix.PubSub.subscribe(@pubsub, Topics.channel(channel_name))

      new_channels =
        Map.put(state.channels, channel_name, %{enabled: true, capability_overrides: %{}})

      join_channel_process(channel_name, state.nickname)
      state = init_channel_timers(%{state | channels: new_channels}, channel_name)
      {:reply, :ok, state}
    end
  end

  def handle_call({:part_channel, channel_name}, _from, state) do
    if Map.has_key?(state.channels, channel_name) do
      Phoenix.PubSub.unsubscribe(@pubsub, Topics.channel(channel_name))
      part_channel_process(channel_name, state.nickname)
      new_channels = Map.delete(state.channels, channel_name)
      {:reply, :ok, %{state | channels: new_channels}}
    else
      {:reply, {:error, dgettext("bots", "Not in channel")}, state}
    end
  end

  def handle_call({:update_config, updates}, _from, state) do
    new_state =
      state
      |> maybe_update(:command_prefix, updates)
      |> maybe_update(:cooldown_ms, updates)
      |> maybe_update(:enabled, updates)

    {:reply, :ok, new_state}
  end

  def handle_call({:set_enabled, enabled}, _from, state) do
    {:reply, :ok, %{state | enabled: enabled}}
  end

  def handle_call({:reload_capabilities, capabilities}, _from, state) do
    {new_capabilities, merged_states} = refresh_capability_config(state, capabilities)

    state = %{state | capabilities: new_capabilities, capability_states: merged_states}

    # A reload can add or remove what there is to poll.
    state = Enum.reduce(Map.keys(merged_states), state, &reconcile_timers(&2, &1))

    {:reply, :ok, state}
  end

  def handle_call({:sync_capabilities, capabilities}, _from, state) do
    {new_capabilities, merged_states} = refresh_capability_config(state, capabilities)
    state = %{state | capabilities: new_capabilities, capability_states: merged_states}

    {:reply, :ok, state}
  end

  @spec durable?([{atom(), module(), map()}], atom()) :: boolean()
  defp durable?(capabilities, cap_name) do
    case Enum.find(capabilities, fn {name, _mod, _cfg} -> name == cap_name end) do
      {_name, module, _cfg} ->
        Code.ensure_loaded!(module)
        function_exported?(module, :durable_keys, 0) and module.durable_keys() != []

      nil ->
        false
    end
  end

  @spec refresh_capability_config(state(), map()) ::
          {[{atom(), module(), map()}], %{atom() => map()}}
  defp refresh_capability_config(state, capabilities) do
    new_capabilities = build_capabilities(capabilities)
    new_states = init_capability_states(new_capabilities)

    # Keep live state — a trivia round in progress, a flood counter — except
    # where the capability's truth lives in the config it was just handed. A
    # feed added from the admin dialog arrives that way, and preserving the old
    # in-memory list would quietly discard it.
    merged_states =
      Map.merge(new_states, state.capability_states, fn name, fresh, existing ->
        if durable?(new_capabilities, name), do: fresh, else: existing
      end)

    {new_capabilities, merged_states}
  end

  @impl true
  def handle_cast({:reload_commands, commands}, state) do
    {:noreply, %{state | custom_commands: commands}}
  end

  def handle_cast({:put_channel_overrides, channel_name, overrides}, state) do
    case Map.fetch(state.channels, channel_name) do
      {:ok, channel} ->
        channels =
          Map.put(state.channels, channel_name, %{channel | capability_overrides: overrides})

        {:noreply, %{state | channels: channels}}

      :error ->
        {:noreply, state}
    end
  end

  @impl true
  # PubSub map format (actual broadcast from channel server)
  def handle_info(%{event: "new_message", payload: payload}, state) do
    # Channel broadcasts :author, bot code expects :nickname
    normalized = Map.put(payload, :nickname, payload.author)
    state = handle_channel_message(normalized, state)
    {:noreply, state}
  end

  # Legacy tuple format (used by direct sends / tests)
  def handle_info({:new_message, payload}, state) do
    state = handle_channel_message(payload, state)
    {:noreply, state}
  end

  def handle_info({:user_joined, payload}, state) do
    state = handle_channel_event(:user_joined, payload, state)
    {:noreply, state}
  end

  # A visitor without an account began watching a room: `Channels.Server`
  # says so on the channel topic, since a watcher never joins.
  def handle_info({:visitor_arrived, payload}, state) do
    state = handle_channel_event(:visitor_arrived, payload, state)
    {:noreply, state}
  end

  def handle_info({:user_left, payload}, state) do
    state = handle_channel_event(:user_left, payload, state)
    {:noreply, state}
  end

  def handle_info({:user_kicked, payload}, state) do
    if payload.nickname == state.nickname do
      # Bot was kicked — remove channel
      channel = payload.channel
      Phoenix.PubSub.unsubscribe(@pubsub, Topics.channel(channel))
      {:noreply, %{state | channels: Map.delete(state.channels, channel)}}
    else
      {:noreply, state}
    end
  end

  def handle_info({:topic_changed, payload}, state) do
    state = handle_channel_event(:topic_changed, payload, state)
    {:noreply, state}
  end

  def handle_info({:capability_timer, cap_name, payload}, state) do
    state = handle_capability_timer(cap_name, payload, state)
    {:noreply, state}
  end

  def handle_info(_msg, state), do: {:noreply, state}

  # ── Timer Infrastructure ──────────────────────────────────

  @spec schedule_capability_timer(state(), atom(), term(), non_neg_integer()) :: state()
  def schedule_capability_timer(state, cap_name, payload, delay_ms) do
    ref = Process.send_after(self(), {:capability_timer, cap_name, payload}, delay_ms)
    timers = Map.put(state.capability_timers, ref, {cap_name, payload})
    %{state | capability_timers: timers}
  end

  @spec cancel_capability_timers(state(), atom()) :: state()
  def cancel_capability_timers(state, cap_name) do
    {to_cancel, to_keep} =
      Enum.split_with(state.capability_timers, fn {_ref, {name, _}} -> name == cap_name end)

    Enum.each(to_cancel, fn {ref, _} -> Process.cancel_timer(ref) end)
    %{state | capability_timers: Map.new(to_keep)}
  end

  # ── Internal ────────────────────────────────────────────────

  @spec handle_channel_message(map(), state()) :: state()
  defp handle_channel_message(payload, state) do
    channel = payload.channel

    if payload.nickname == state.nickname or not state.enabled or
         not channel_enabled?(state, channel) or bot_nickname?(payload.nickname) do
      state
    else
      context = state |> build_context(channel) |> with_author(payload.nickname)

      # 1. Run passive capabilities (moderation) — always run, no cooldown
      state = dispatch_passive_capabilities(payload.content, payload.nickname, context, state)

      # 2. Run active capabilities (first-match-wins) — subject to cooldown
      if not in_cooldown?(state, channel) do
        {result, state} =
          dispatch_active_capabilities(
            :message,
            payload.content,
            payload.nickname,
            context,
            state
          )

        maybe_respond(state, channel, result)
      else
        state
      end
    end
  end

  @spec handle_channel_event(atom(), map(), state()) :: state()
  defp handle_channel_event(event, payload, state) do
    channel = Map.get(payload, :channel)
    nickname = Map.get(payload, :nickname)

    if state.enabled and
         nickname != state.nickname and
         not bot_nickname?(nickname) and
         channel != nil and
         channel_enabled?(state, channel) do
      context = build_context(state, channel)

      {results, state} = dispatch_event(event, payload, context, state)

      maybe_log_event(state.bot_id, event, channel, nickname)
      Enum.reduce(results, state, &respond_without_cooldown(&2, channel, &1))
    else
      state
    end
  end

  # Nothing about a visitor is kept, and a busy lobby would fill the event log
  # with guest names that mean nothing the next day.
  defp maybe_log_event(_bot_id, :visitor_arrived, _channel, _nickname), do: :ok

  defp maybe_log_event(bot_id, event, channel, nickname),
    do: log_event_async(bot_id, "channel_#{event}", channel, %{nickname: nickname})

  @spec dispatch_passive_capabilities(String.t(), String.t(), map(), state()) :: state()
  defp dispatch_passive_capabilities(content, author, context, state) do
    state.capabilities
    |> Enum.filter(fn {_name, cap_mod, _config} -> capability_passive?(cap_mod) end)
    |> Enum.reduce(state, fn {name, cap_mod, config}, acc ->
      cap_state = Map.get(acc.capability_states, name, %{})
      merged_config = apply_channel_overrides(config, name, context)
      ctx = %{context | config: merged_config, capability_state: cap_state}

      case cap_mod.handle_message(content, author, ctx) do
        {:side_effect, %{state_update: new_cap_state}} ->
          update_capability_state(acc, name, new_cap_state)

        {:side_effect, action} ->
          handle_side_effect(acc, context.channel, action)

        {:reply, text, new_cap_state} ->
          acc = update_capability_state(acc, name, new_cap_state)
          send_bot_message(context.channel, acc.nickname, text)
          acc

        {:reply, text} ->
          send_bot_message(context.channel, acc.nickname, text)
          acc

        :ignore ->
          acc
      end
    end)
  end

  @spec dispatch_active_capabilities(:message | :event, term(), term(), map(), state()) ::
          {RetroHexChat.Bots.Capability.capability_result(), state()}
  defp dispatch_active_capabilities(:message, content, author, context, state) do
    Enum.reduce_while(state.capabilities, {:ignore, state}, fn {name, cap_mod, config},
                                                               {_, acc} ->
      if capability_passive?(cap_mod),
        do: {:cont, {:ignore, acc}},
        else: dispatch_message_to_cap(name, cap_mod, config, content, author, context, acc)
    end)
  end

  defp dispatch_active_capabilities(:event, event, payload, context, state) do
    Enum.reduce_while(state.capabilities, {:ignore, state}, fn {name, cap_mod, config},
                                                               {_, acc} ->
      if capability_passive?(cap_mod),
        do: {:cont, {:ignore, acc}},
        else: dispatch_event_to_cap(name, cap_mod, config, event, payload, context, acc)
    end)
  end

  # An arrival is answered by every capability that has something to say about
  # it, in priority order — the greeter's welcome, then what the game rooms
  # tell about their game. Any other event stops at the first answer.
  @arrivals [:user_joined, :visitor_arrived]

  @spec dispatch_event(atom(), map(), map(), state()) ::
          {[RetroHexChat.Bots.Capability.capability_result()], state()}
  defp dispatch_event(event, payload, context, state) when event in @arrivals do
    {results, state} =
      state.capabilities
      |> Enum.reject(fn {_name, cap_mod, _config} -> capability_passive?(cap_mod) end)
      |> Enum.reduce({[], state}, fn {name, cap_mod, config}, {results, acc} ->
        {_halt_or_cont, {result, acc}} =
          dispatch_event_to_cap(name, cap_mod, config, event, payload, context, acc)

        {[result | results], acc}
      end)

    {Enum.reverse(results), state}
  end

  defp dispatch_event(event, payload, context, state) do
    {result, state} = dispatch_active_capabilities(:event, event, payload, context, state)
    {[result], state}
  end

  defp dispatch_message_to_cap(name, cap_mod, config, content, author, context, acc) do
    cap_state = Map.get(acc.capability_states, name, %{})
    merged_config = apply_channel_overrides(config, name, context)

    ctx = %{
      context
      | config: merge_command_config(merged_config, acc),
        capability_state: cap_state
    }

    case cap_mod.handle_message(content, author, ctx) do
      :ignore ->
        {:cont, {:ignore, acc}}

      {:reply, text, new_cap_state} ->
        acc = acc |> update_capability_state(name, new_cap_state) |> reconcile_timers(name)
        {:halt, {{:reply, text}, acc}}

      {:bot_output, output, new_cap_state} ->
        acc = acc |> update_capability_state(name, new_cap_state) |> reconcile_timers(name)
        {:halt, {{:bot_output, output}, acc}}

      {:multi_output, outputs, new_cap_state} ->
        acc = acc |> update_capability_state(name, new_cap_state) |> reconcile_timers(name)
        {:halt, {{:multi_output, outputs}, acc}}

      {:multi_reply, lines, new_cap_state} ->
        acc = acc |> update_capability_state(name, new_cap_state) |> reconcile_timers(name)
        {:halt, {{:multi_reply, lines}, acc}}

      result ->
        {:halt, {result, acc}}
    end
  end

  # A command can change what there is to poll: `rss add` names a feed that no
  # boot-time timer knows about, and a feed nothing polls is never fetched. So a
  # command that changes the capability's state rebuilds that capability's
  # timers from it, which is idempotent and cheap at these sizes.
  @spec reconcile_timers(state(), atom()) :: state()
  defp reconcile_timers(state, cap_name) do
    with {^cap_name, module, config} <- find_capability(state, cap_name),
         true <- function_exported?(module, :init_timers, 4) do
      cap_state = Map.get(state.capability_states, cap_name, %{})

      state
      |> cancel_capability_timers(cap_name)
      |> module.init_timers(cap_name, config, cap_state)
    else
      _ -> state
    end
  end

  defp dispatch_event_to_cap(name, cap_mod, config, event, payload, context, acc) do
    cap_state = Map.get(acc.capability_states, name, %{})
    merged_config = apply_channel_overrides(config, name, context)
    ctx = %{context | config: merged_config, capability_state: cap_state}

    case cap_mod.handle_event(event, payload, ctx) do
      :ignore ->
        {:cont, {:ignore, acc}}

      {:reply, text, new_cap_state} ->
        {:halt, {{:reply, text}, update_capability_state(acc, name, new_cap_state)}}

      {:bot_output, output, new_cap_state} ->
        {:halt, {{:bot_output, output}, update_capability_state(acc, name, new_cap_state)}}

      {:multi_output, outputs, new_cap_state} ->
        {:halt, {{:multi_output, outputs}, update_capability_state(acc, name, new_cap_state)}}

      {:multi_reply, lines, new_cap_state} ->
        {:halt, {{:multi_reply, lines}, update_capability_state(acc, name, new_cap_state)}}

      result ->
        {:halt, {result, acc}}
    end
  end

  @spec handle_capability_timer(atom(), term(), state()) :: state()
  defp handle_capability_timer(cap_name, payload, state) do
    case find_capability(state, cap_name) do
      {_name, cap_mod, config} ->
        cap_state = Map.get(state.capability_states, cap_name, %{})
        channel = Map.get(payload, :channel)
        ctx = build_context(state, channel || "")
        ctx = %{ctx | config: config, capability_state: cap_state}

        if function_exported?(cap_mod, :handle_timer, 3) do
          {result, new_cap_state} = cap_mod.handle_timer(payload, cap_state, ctx)
          state = update_capability_state(state, cap_name, new_cap_state)
          state = maybe_reschedule_timer(state, cap_name, cap_mod, payload, new_cap_state)
          respond_without_cooldown(state, channel, result)
        else
          state
        end

      nil ->
        state
    end
  end

  @spec maybe_reschedule_timer(state(), atom(), module(), term(), map()) :: state()
  defp maybe_reschedule_timer(state, cap_name, cap_mod, payload, cap_state) do
    if function_exported?(cap_mod, :reschedule_delay, 2) do
      case cap_mod.reschedule_delay(payload, cap_state) do
        {:reschedule, delay_ms, new_payload} ->
          schedule_capability_timer(state, cap_name, new_payload, delay_ms)

        :no_reschedule ->
          state
      end
    else
      state
    end
  end

  @spec handle_side_effect(state(), String.t(), map()) :: state()
  defp handle_side_effect(state, channel, %{action: :warn, message: msg}) do
    send_bot_message(channel, state.nickname, msg)
    state
  end

  defp handle_side_effect(state, _channel, _action), do: state

  @spec capability_passive?(module()) :: boolean()
  defp capability_passive?(cap_mod) do
    function_exported?(cap_mod, :passive?, 0) and cap_mod.passive?()
  end

  @spec find_capability(state(), atom()) :: {atom(), module(), map()} | nil
  defp find_capability(state, cap_name) do
    Enum.find(state.capabilities, fn {name, _mod, _config} -> name == cap_name end)
  end

  @spec update_capability_state(state(), atom(), map()) :: state()
  defp update_capability_state(state, cap_name, new_state) do
    state = %{state | capability_states: Map.put(state.capability_states, cap_name, new_state)}
    persist_durable_state(state, cap_name, new_state)
  end

  # Everything a capability keeps in memory dies with the process, which is right
  # for a trivia round and wrong for the list of feeds an operator typed and the
  # memory of which items were already announced. A capability names the keys it
  # cannot afford to lose; those ride back into its stored config.
  @spec persist_durable_state(state(), atom(), map()) :: state()
  defp persist_durable_state(state, cap_name, new_state) do
    with {_name, module, config} <- find_capability(state, cap_name),
         true <- function_exported?(module, :durable_keys, 0),
         slice when slice != %{} <- durable_slice(module, new_state),
         false <- slice_matches_config?(slice, config) do
      write_durable_slice(state, cap_name, slice)
    else
      _ -> state
    end
  end

  @spec durable_slice(module(), map()) :: map()
  defp durable_slice(module, cap_state) do
    Code.ensure_loaded!(module)

    for key <- module.durable_keys(),
        Map.has_key?(cap_state, key),
        into: %{},
        do: {to_string(key), Map.get(cap_state, key)}
  end

  @spec slice_matches_config?(map(), map()) :: boolean()
  defp slice_matches_config?(slice, config) do
    Enum.all?(slice, fn {key, value} -> Map.get(config, key) == value end)
  end

  # Re-read rather than rebuild the whole capability map from memory: a
  # concurrent `/bot set` must not be clobbered by a poll finishing late.
  @spec write_durable_slice(state(), atom(), map()) :: state()
  defp write_durable_slice(state, cap_name, slice) do
    key = to_string(cap_name)

    case Queries.get_bot(state.bot_id) do
      nil ->
        state

      bot ->
        merged = Map.merge(Map.get(bot.capabilities, key, %{}), slice)
        Queries.update_bot(bot, %{capabilities: Map.put(bot.capabilities, key, merged)})

        capabilities =
          Enum.map(state.capabilities, fn
            {^cap_name, mod, config} -> {cap_name, mod, Map.merge(config, slice)}
            other -> other
          end)

        %{state | capabilities: capabilities}
    end
  end

  @spec apply_channel_overrides(map(), atom(), map()) :: map()
  defp apply_channel_overrides(config, cap_name, context) do
    overrides = Map.get(context.channel_overrides, to_string(cap_name), %{}) || %{}
    Map.merge(config, overrides)
  end

  @spec merge_command_config(map(), state()) :: map()
  defp merge_command_config(config, state) do
    Map.put(config, "commands", state.custom_commands)
  end

  @spec maybe_respond(state(), String.t(), RetroHexChat.Bots.Capability.capability_result()) ::
          state()
  defp maybe_respond(state, _channel, :ignore), do: state

  defp maybe_respond(state, channel, {:reply, text}) do
    send_bot_message(channel, state.nickname, text)
    update_cooldown(state, channel)
  end

  defp maybe_respond(state, channel, {:bot_output, output}) do
    send_bot_output(channel, state.nickname, output)
    update_cooldown(state, channel)
  end

  defp maybe_respond(state, channel, {:multi_output, outputs}) do
    Enum.each(outputs, &send_bot_output(channel, state.nickname, &1))
    update_cooldown(state, channel)
  end

  defp maybe_respond(state, channel, {:reply_action, text}) do
    send_bot_message(channel, state.nickname, text)
    update_cooldown(state, channel)
  end

  defp maybe_respond(state, channel, {:multi_reply, lines}) do
    Enum.each(lines, fn line ->
      send_bot_message(channel, state.nickname, line)
    end)

    update_cooldown(state, channel)
  end

  defp maybe_respond(state, _channel, {:side_effect, _action}), do: state

  # Speech the bot was not asked for — a greeting, a farewell, a scheduled post.
  # It is never gated by the cooldown, so it must not start it either: a bot that
  # welcomes someone and then ignores their first question reads as broken, and
  # the warmer the welcome the longer the silence that follows it.
  @spec respond_without_cooldown(
          state(),
          String.t() | nil,
          RetroHexChat.Bots.Capability.capability_result()
        ) ::
          state()
  defp respond_without_cooldown(state, nil, _result), do: state
  defp respond_without_cooldown(state, _channel, :ignore), do: state

  defp respond_without_cooldown(state, channel, {:reply, text}) do
    send_bot_message(channel, state.nickname, text)
    state
  end

  defp respond_without_cooldown(state, channel, {:bot_output, output}) do
    send_bot_output(channel, state.nickname, output)
    state
  end

  defp respond_without_cooldown(state, channel, {:multi_output, outputs}) do
    Enum.each(outputs, &send_bot_output(channel, state.nickname, &1))
    state
  end

  defp respond_without_cooldown(state, channel, {:reply_action, text}) do
    send_bot_message(channel, state.nickname, text)
    state
  end

  defp respond_without_cooldown(state, channel, {:multi_reply, lines}) do
    Enum.each(lines, &send_bot_message(channel, state.nickname, &1))
    state
  end

  defp respond_without_cooldown(state, _channel, _other), do: state

  @spec send_bot_output(String.t(), String.t(), map()) :: :ok | {:error, term()}
  defp send_bot_output(channel, nickname, output), do: Output.send(channel, nickname, output)

  @spec send_bot_message(String.t(), String.t(), String.t(), atom(), keyword()) ::
          :ok | {:error, term()}
  defp send_bot_message(channel, nickname, content, type \\ :message, opts \\ []) do
    case Channels.Server.send_message(channel, nickname, content, type, opts) do
      {:ok, _id} -> :ok
      {:error, reason} -> Logger.warning("Bot #{nickname} failed to send: #{inspect(reason)}")
    end
  catch
    :exit, reason ->
      Logger.warning("Bot #{nickname} failed to send (channel unavailable): #{inspect(reason)}")
  end

  @spec update_cooldown(state(), String.t()) :: state()
  defp update_cooldown(state, channel) do
    now = DateTime.utc_now()
    stats = %{state.stats | messages_handled: state.stats.messages_handled + 1}
    log_event_async(state.bot_id, "message_response", channel)
    %{state | last_response_at: Map.put(state.last_response_at, channel, now), stats: stats}
  end

  @spec in_cooldown?(state(), String.t()) :: boolean()
  defp in_cooldown?(state, channel) do
    case Map.get(state.last_response_at, channel) do
      nil ->
        false

      last_at ->
        diff = DateTime.diff(DateTime.utc_now(), last_at, :millisecond)
        diff < state.cooldown_ms
    end
  end

  @spec bot_nickname?(String.t() | nil) :: boolean()
  defp bot_nickname?(nil), do: false

  defp bot_nickname?(nickname) do
    nickname in Registry.registered_bots()
  end

  @spec channel_enabled?(state(), String.t()) :: boolean()
  defp channel_enabled?(state, channel) do
    case Map.get(state.channels, channel) do
      %{enabled: enabled} -> enabled
      nil -> false
    end
  end

  @spec build_context(state(), String.t()) :: map()
  defp build_context(state, channel) do
    channel_data = Map.get(state.channels, channel, %{capability_overrides: %{}})

    %{
      bot_nickname: state.nickname,
      bot_name: state.name,
      bot_id: state.bot_id,
      channel: channel,
      joined_channels: Map.keys(state.channels),
      command_prefix: state.command_prefix,
      config: %{},
      capability_state: %{},
      channel_overrides: Map.get(channel_data, :capability_overrides, %{}),
      # Who is asking. Without it a capability cannot tell an administrator from
      # a passer-by, which is how `rss add` became a way for anyone to aim the
      # server at a URL of their choosing.
      #
      # The name, not a verdict on it: resolving standing costs a call into
      # NickServ, and the overwhelming majority of messages a bot sees never ask
      # — they are people talking. The capability that needs to know asks
      # `Bots.Policy`; everyone else pays nothing.
      author: nil
    }
  end

  # Carried per message rather than in state: the author changes with every line,
  # and their roles can change while the bot is sitting in the channel.
  @spec with_author(map(), String.t()) :: map()
  defp with_author(context, author), do: %{context | author: author}

  @spec build_initial_state(map()) :: state()
  defp build_initial_state(bot_data) do
    # Always read from the database: the start data names the bot and nothing
    # more, and a restart must come back with what was changed since.
    {capabilities, channels, custom_commands} = reload_from_db(bot_data)
    capability_states = init_capability_states(capabilities)

    %{
      bot_id: bot_data.id,
      name: bot_data.name,
      nickname: bot_data.nickname,
      command_prefix: bot_data.command_prefix || "!",
      created_by: bot_data.created_by,
      enabled: bot_data.enabled,
      cooldown_ms: bot_data.cooldown_ms || 2000,
      capabilities: capabilities,
      channels: channels,
      custom_commands: custom_commands,
      last_response_at: %{},
      capability_states: capability_states,
      capability_timers: %{},
      stats: %{messages_handled: 0, commands_processed: 0, started_at: DateTime.utc_now()}
    }
  end

  @spec reload_from_db(map()) :: {[{atom(), module(), map()}], map(), map()}
  defp reload_from_db(bot_data) do
    case Queries.get_bot(bot_data.id) do
      nil ->
        # Bot not in DB (e.g., test scenarios) — use provided data
        {
          build_capabilities(bot_data[:capabilities] || %{}),
          build_channels(bot_data[:channel_configs] || []),
          build_custom_commands(bot_data[:custom_commands] || [])
        }

      db_bot ->
        db_bot = Queries.preload_associations(db_bot)

        {
          build_capabilities(db_bot.capabilities || %{}),
          build_channels(db_bot.channel_configs || []),
          build_custom_commands(db_bot.custom_commands || [])
        }
    end
  end

  @spec init_capability_states([{atom(), module(), map()}]) :: %{atom() => map()}
  defp init_capability_states(capabilities) do
    Map.new(capabilities, fn {name, cap_mod, config} ->
      cap_state =
        if function_exported?(cap_mod, :init_state, 1) do
          cap_mod.init_state(config)
        else
          %{}
        end

      {name, cap_state}
    end)
  end

  @spec init_channel_timers(state(), String.t()) :: state()
  defp init_channel_timers(state, channel) do
    Enum.reduce(state.capabilities, state, fn {name, cap_mod, config}, acc ->
      cap_state = Map.get(acc.capability_states, name, %{})

      if function_exported?(cap_mod, :init_channel_timers, 5),
        do: cap_mod.init_channel_timers(acc, name, config, cap_state, channel),
        else: acc
    end)
  end

  @spec init_capability_timers(state()) :: state()
  defp init_capability_timers(state) do
    Enum.reduce(state.capabilities, state, fn {name, cap_mod, config}, acc ->
      cap_state = Map.get(acc.capability_states, name, %{})

      if function_exported?(cap_mod, :init_timers, 4) do
        cap_mod.init_timers(acc, name, config, cap_state)
      else
        acc
      end
    end)
  end

  @spec build_capabilities(map()) :: [{atom(), module(), map()}]
  defp build_capabilities(cap_config) do
    cap_config
    |> Enum.filter(fn {_name, config} -> Map.get(config, "enabled", true) end)
    |> Enum.map(fn {name, config} ->
      atom_name = if is_binary(name), do: String.to_existing_atom(name), else: name
      module = Capabilities.module_for(atom_name)

      if module do
        Code.ensure_loaded!(module)
        {atom_name, module, config}
      else
        nil
      end
    end)
    |> Enum.reject(&is_nil/1)
    |> Enum.sort_by(fn {name, _mod, _config} ->
      Enum.find_index(@capability_priority, &(&1 == name)) || length(@capability_priority)
    end)
  end

  @spec build_channels([map()]) :: %{String.t() => map()}
  defp build_channels(channel_configs) do
    Map.new(channel_configs, fn config ->
      channel_name =
        if is_struct(config), do: config.channel_name, else: Map.get(config, :channel_name)

      enabled = if is_struct(config), do: config.enabled, else: Map.get(config, :enabled, true)

      overrides =
        if is_struct(config),
          do: config.capability_overrides,
          else: Map.get(config, :capability_overrides, %{})

      {channel_name, %{enabled: enabled, capability_overrides: overrides}}
    end)
  end

  @spec build_custom_commands([map()]) :: %{String.t() => map()}
  defp build_custom_commands(commands) do
    Map.new(commands, fn cmd ->
      trigger = if is_struct(cmd), do: cmd.trigger, else: Map.get(cmd, :trigger)
      response = if is_struct(cmd), do: cmd.response, else: Map.get(cmd, :response)
      description = if is_struct(cmd), do: cmd.description, else: Map.get(cmd, :description, "")
      enabled = if is_struct(cmd), do: cmd.enabled, else: Map.get(cmd, :enabled, true)

      {trigger,
       %{"response" => response, "description" => description || "", "enabled" => enabled}}
    end)
  end

  @spec state_to_map(state()) :: map()
  defp state_to_map(state) do
    %{
      bot_id: state.bot_id,
      name: state.name,
      nickname: state.nickname,
      command_prefix: state.command_prefix,
      created_by: state.created_by,
      enabled: state.enabled,
      cooldown_ms: state.cooldown_ms,
      channels: Map.keys(state.channels),
      custom_commands: state.custom_commands,
      stats: state.stats
    }
  end

  @spec join_channel_process(String.t(), String.t()) :: :ok
  defp join_channel_process(channel_name, nickname) do
    # Ensure channel process exists, then join as bot
    case Channels.Registry.lookup(channel_name) do
      {:ok, _pid} ->
        :ok

      {:error, :not_found} ->
        Channels.Supervisor.start_child(channel_name)
    end

    case Channels.Server.join(channel_name, nickname, nil, bot: true) do
      {:ok, _} ->
        Logger.debug("Bot #{nickname} joined #{channel_name}")
        :ok

      {:error, reason} ->
        Logger.warning("Bot #{nickname} failed to join #{channel_name}: #{inspect(reason)}")
        :ok
    end
  rescue
    e ->
      Logger.warning("Bot #{nickname} join #{channel_name} crashed: #{inspect(e)}")
      :ok
  end

  @spec part_channel_process(String.t(), String.t()) :: :ok
  defp part_channel_process(channel_name, nickname) do
    Channels.Server.part(channel_name, nickname, dgettext("bots", "Bot leaving"))
    :ok
  rescue
    _ -> :ok
  end

  @spec maybe_update(state(), atom(), map()) :: state()
  defp maybe_update(state, key, updates) do
    case Map.get(updates, key) do
      nil -> state
      value -> Map.put(state, key, value)
    end
  end

  @spec log_event_async(integer(), String.t(), String.t() | nil, map()) :: :ok
  defp log_event_async(bot_id, event_type, channel, metadata \\ %{}) do
    args = %{
      bot_id: bot_id,
      event_type: event_type,
      channel: channel,
      metadata: normalize_event_metadata(metadata)
    }

    case Jobs.insert(BotEventLogWorker.new(args)) do
      {:ok, _job} ->
        :ok

      {:error, changeset} ->
        Logger.warning("bot_event_log_enqueue_error bot_id=#{bot_id} reason=changeset_error")
        Logger.debug("bot_event_log_enqueue_changeset=#{inspect(changeset)}")
    end

    :ok
  end

  defp normalize_event_metadata(metadata) when is_map(metadata) do
    Map.new(metadata, fn {key, value} -> {to_string(key), normalize_event_value(value)} end)
  end

  defp normalize_event_value(%DateTime{} = value), do: DateTime.to_iso8601(value)
  defp normalize_event_value(value) when is_map(value), do: normalize_event_metadata(value)

  defp normalize_event_value(value) when is_list(value) do
    Enum.map(value, &normalize_event_value/1)
  end

  defp normalize_event_value(value)
       when is_binary(value) or is_number(value) or is_boolean(value) or is_nil(value),
       do: value

  defp normalize_event_value(value) when is_atom(value), do: Atom.to_string(value)
  defp normalize_event_value(value), do: inspect(value)

  @spec via(String.t()) :: {:via, Elixir.Registry, {atom(), String.t()}}
  defp via(bot_nickname), do: Registry.via_tuple(bot_nickname)
end
