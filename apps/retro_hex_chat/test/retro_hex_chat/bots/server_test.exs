defmodule RetroHexChat.Bots.ServerTest do
  use RetroHexChat.DataCase, async: false

  @moduletag :integration

  alias RetroHexChat.Bots.{GreetingLedgerStub, Registry, Server, Supervisor}
  alias RetroHexChat.Jobs.BotEventLogWorker
  alias RetroHexChat.Jobs.BotScheduledMessageWorker
  alias RetroHexChat.Jobs.RSSPollWorker

  @bot_data %{
    id: 999,
    name: "ServerTestBot",
    nickname: "ServerTestBot",
    command_prefix: "!",
    created_by: "admin",
    enabled: true,
    cooldown_ms: 100,
    capabilities: %{
      "mention" => %{"response" => "Hi {nickname}!", "enabled" => true},
      "greeter" => %{"greeting" => "Welcome {nickname}!", "enabled" => true},
      "help" => %{"enabled" => true},
      "custom_commands" => %{"enabled" => true}
    },
    channel_configs: [],
    custom_commands: []
  }

  setup do
    on_exit(fn ->
      # Clean up any running bot
      Supervisor.stop_bot("ServerTestBot")
    end)

    :ok
  end

  describe "start_link/1" do
    test "starts a bot process" do
      {:ok, pid} = Supervisor.start_bot(@bot_data)
      assert Process.alive?(pid)
      assert {:ok, ^pid} = Registry.lookup("ServerTestBot")
    end

    test "registered in BotRegistry" do
      {:ok, _pid} = Supervisor.start_bot(@bot_data)
      assert "ServerTestBot" in Registry.registered_bots()
    end
  end

  describe "get_state/1" do
    test "returns bot state" do
      {:ok, _} = Supervisor.start_bot(@bot_data)
      {:ok, state} = Server.get_state("ServerTestBot")
      assert state.name == "ServerTestBot"
      assert state.nickname == "ServerTestBot"
      assert state.command_prefix == "!"
      assert state.enabled == true
    end

    test "returns error when not found" do
      assert {:error, :not_found} = Server.get_state("NonExistent")
    end
  end

  describe "set_enabled/2" do
    test "toggles enabled state" do
      {:ok, _} = Supervisor.start_bot(@bot_data)
      :ok = Server.set_enabled("ServerTestBot", false)
      {:ok, state} = Server.get_state("ServerTestBot")
      refute state.enabled
    end
  end

  describe "update_config/2" do
    test "updates config values" do
      {:ok, _} = Supervisor.start_bot(@bot_data)
      :ok = Server.update_config("ServerTestBot", %{cooldown_ms: 5000})
      {:ok, state} = Server.get_state("ServerTestBot")
      assert state.cooldown_ms == 5000
    end
  end

  describe "reload_commands/2" do
    test "updates custom commands" do
      {:ok, _} = Supervisor.start_bot(@bot_data)

      commands = %{
        "rules" => %{"response" => "Read #rules", "description" => "Rules", "enabled" => true}
      }

      Server.reload_commands("ServerTestBot", commands)
      {:ok, state} = Server.get_state("ServerTestBot")
      assert Map.has_key?(state.custom_commands, "rules")
    end
  end

  describe "bot-to-bot message isolation" do
    @isolation_bot_a %{
      id: 993,
      name: "BotAlpha",
      nickname: "BotAlpha",
      command_prefix: "!",
      created_by: "admin",
      enabled: true,
      cooldown_ms: 100,
      capabilities: %{
        "mention" => %{"response" => "Hi {nickname}!", "enabled" => true}
      },
      channel_configs: [
        %{channel_name: "#isotest", enabled: true, capability_overrides: %{}}
      ],
      custom_commands: []
    }

    @isolation_bot_b %{
      id: 994,
      name: "BotBeta",
      nickname: "BotBeta",
      command_prefix: "!",
      created_by: "admin",
      enabled: true,
      cooldown_ms: 100,
      capabilities: %{
        "mention" => %{"response" => "Hi {nickname}!", "enabled" => true}
      },
      channel_configs: [
        %{channel_name: "#isotest", enabled: true, capability_overrides: %{}}
      ],
      custom_commands: []
    }

    setup do
      on_exit(fn ->
        Supervisor.stop_bot("BotAlpha")
        Supervisor.stop_bot("BotBeta")
      end)

      :ok
    end

    test "bot ignores messages from other bots" do
      {:ok, _} = Supervisor.start_bot(@isolation_bot_a)
      {:ok, pid_b} = Supervisor.start_bot(@isolation_bot_b)

      # BotAlpha sends a message — BotBeta should ignore it
      send(pid_b, %{
        event: "new_message",
        payload: %{
          id: 1,
          channel: "#isotest",
          author: "BotAlpha",
          content: "BotBeta hi",
          type: :message,
          timestamp: DateTime.utc_now(),
          reply_to_id: nil,
          reply_to_author: nil,
          reply_to_preview: nil
        }
      })

      Process.sleep(50)

      assert Process.alive?(pid_b)
      state = :sys.get_state(pid_b)
      # Should NOT have responded (no cooldown recorded)
      refute Map.has_key?(state.last_response_at, "#isotest")
    end

    test "bot still responds to human messages" do
      {:ok, _} = Supervisor.start_bot(@isolation_bot_a)
      {:ok, pid_b} = Supervisor.start_bot(@isolation_bot_b)

      # Human sends a message — BotBeta should respond
      send(pid_b, %{
        event: "new_message",
        payload: %{
          id: 2,
          channel: "#isotest",
          author: "HumanUser",
          content: "BotBeta hi",
          type: :message,
          timestamp: DateTime.utc_now(),
          reply_to_id: nil,
          reply_to_author: nil,
          reply_to_preview: nil
        }
      })

      Process.sleep(50)

      assert Process.alive?(pid_b)
      state = :sys.get_state(pid_b)
      assert Map.has_key?(state.last_response_at, "#isotest")
    end
  end

  describe "event log jobs" do
    @event_log_bot %{
      id: 990,
      name: "EventLogBot",
      nickname: "EventLogBot",
      command_prefix: "!",
      created_by: "admin",
      enabled: true,
      cooldown_ms: 0,
      capabilities: %{
        "mention" => %{"response" => "Hi!", "enabled" => true}
      },
      channel_configs: [
        %{channel_name: "#eventlog", enabled: true, capability_overrides: %{}}
      ],
      custom_commands: []
    }

    setup do
      Supervisor.stop_bot("EventLogBot")
      on_exit(fn -> Supervisor.stop_bot("EventLogBot") end)
      :ok
    end

    test "message responses enqueue bot event log jobs" do
      {:ok, pid} = Supervisor.start_bot(@event_log_bot)

      send(pid, %{
        event: "new_message",
        payload: %{
          id: 1,
          channel: "#eventlog",
          author: "HumanUser",
          content: "EventLogBot hi",
          type: :message,
          timestamp: DateTime.utc_now(),
          reply_to_id: nil,
          reply_to_author: nil,
          reply_to_preview: nil
        }
      })

      Process.sleep(50)

      assert_enqueued(
        worker: BotEventLogWorker,
        queue: :bots,
        args: %{bot_id: @event_log_bot.id, event_type: "message_response", channel: "#eventlog"}
      )
    end
  end

  describe "reload_capabilities/2" do
    test "initializes state for newly added capabilities" do
      {:ok, _} = Supervisor.start_bot(@bot_data)

      # Initially no moderation
      {:ok, cap_state} = Server.get_capability_state("ServerTestBot", :moderation)
      assert cap_state == %{}

      # Add moderation via reload
      new_caps =
        Map.put(@bot_data.capabilities, "moderation", %{
          "enabled" => true,
          "spam_threshold" => 5,
          "flood_threshold" => 8,
          "warn_message" => "Behave!"
        })

      :ok = Server.reload_capabilities("ServerTestBot", new_caps)

      # Moderation state should now be properly initialized
      {:ok, cap_state} = Server.get_capability_state("ServerTestBot", :moderation)
      assert Map.has_key?(cap_state, :message_history)
      assert Map.has_key?(cap_state, :warnings)
    end

    test "preserves existing capability states on reload" do
      {:ok, pid} = Supervisor.start_bot(@bot_data)

      # Inject some state into greeter capability
      :sys.replace_state(pid, fn s ->
        %{s | capability_states: Map.put(s.capability_states, :greeter, %{some: :data})}
      end)

      # Reload capabilities (same set)
      :ok = Server.reload_capabilities("ServerTestBot", @bot_data.capabilities)

      # Greeter state should be preserved
      {:ok, cap_state} = Server.get_capability_state("ServerTestBot", :greeter)
      assert cap_state == %{some: :data}
    end

    test "bot survives message after moderation added via reload" do
      bot_data = %{
        @bot_data
        | id: 995,
          name: "ReloadModBot",
          nickname: "ReloadModBot",
          channel_configs: [
            %{channel_name: "#reloadtest", enabled: true, capability_overrides: %{}}
          ]
      }

      {:ok, pid} = Supervisor.start_bot(bot_data)
      on_exit(fn -> Supervisor.stop_bot("ReloadModBot") end)

      # Add moderation
      new_caps =
        Map.put(bot_data.capabilities, "moderation", %{
          "enabled" => true,
          "spam_threshold" => 5,
          "flood_threshold" => 8,
          "warn_message" => "Behave, {nickname}!"
        })

      :ok = Server.reload_capabilities("ReloadModBot", new_caps)

      # Send a message — should NOT crash
      send(pid, %{
        event: "new_message",
        payload: %{
          id: 1,
          channel: "#reloadtest",
          author: "user",
          content: "hello world",
          type: :message,
          timestamp: DateTime.utc_now(),
          reply_to_id: nil,
          reply_to_author: nil,
          reply_to_preview: nil
        }
      })

      Process.sleep(50)
      assert Process.alive?(pid)
    end
  end

  describe "capability_overrides" do
    @overrides_bot %{
      id: 996,
      name: "OverridesBot",
      nickname: "OverridesBot",
      command_prefix: "!",
      created_by: "admin",
      enabled: true,
      cooldown_ms: 100,
      capabilities: %{
        "dice" => %{
          "enabled" => true,
          "max_dice" => 100,
          "max_sides" => 1000,
          "default_notation" => "d20"
        },
        "mention" => %{"response" => "Hi {nickname}!", "enabled" => true}
      },
      channel_configs: [
        %{
          channel_name: "#overtest",
          enabled: true,
          capability_overrides: %{"dice" => %{"max_dice" => 2}}
        }
      ],
      custom_commands: []
    }

    setup do
      on_exit(fn -> Supervisor.stop_bot("OverridesBot") end)
      :ok
    end

    test "channel overrides are stored in state" do
      {:ok, pid} = Supervisor.start_bot(@overrides_bot)
      state = :sys.get_state(pid)
      channel_config = state.channels["#overtest"]
      assert channel_config.capability_overrides == %{"dice" => %{"max_dice" => 2}}
    end

    test "empty overrides map works" do
      bot = %{
        @overrides_bot
        | channel_configs: [
            %{channel_name: "#overtest", enabled: true, capability_overrides: %{}}
          ]
      }

      {:ok, pid} = Supervisor.start_bot(bot)
      state = :sys.get_state(pid)
      assert state.channels["#overtest"].capability_overrides == %{}
    end

    test "overrides for non-existent capability are ignored gracefully" do
      bot = %{
        @overrides_bot
        | channel_configs: [
            %{
              channel_name: "#overtest",
              enabled: true,
              capability_overrides: %{"nonexistent" => %{"foo" => "bar"}}
            }
          ]
      }

      {:ok, pid} = Supervisor.start_bot(bot)
      assert Process.alive?(pid)
    end
  end

  describe "timer rescheduling" do
    @timer_bot %{
      id: 998,
      name: "TimerTestBot",
      nickname: "TimerTestBot",
      command_prefix: "!",
      created_by: "admin",
      enabled: true,
      cooldown_ms: 100,
      capabilities: %{
        "scheduler" => %{
          "enabled" => true,
          "max_schedules" => 10,
          "min_interval_min" => 1,
          "schedules" => [
            %{
              "id" => "s1",
              "type" => "interval",
              "interval_min" => 1,
              "channel" => "#timertest",
              "message" => "Tick!"
            }
          ]
        }
      },
      channel_configs: [%{channel_name: "#timertest", enabled: true, capability_overrides: %{}}],
      custom_commands: []
    }

    setup do
      Supervisor.stop_bot("TimerTestBot")
      on_exit(fn -> Supervisor.stop_bot("TimerTestBot") end)
      :ok
    end

    test "scheduler job is enqueued during init" do
      {:ok, pid} = Supervisor.start_bot(@timer_bot)
      state = :sys.get_state(pid)

      assert state.capability_timers == %{}

      assert_enqueued(
        worker: BotScheduledMessageWorker,
        queue: :bots,
        args: %{bot_id: @timer_bot.id, schedule_id: "s1"}
      )
    end

    test "reload replaces stale scheduler jobs with current schedules" do
      {:ok, pid} = Supervisor.start_bot(@timer_bot)

      assert_enqueued(
        worker: BotScheduledMessageWorker,
        queue: :bots,
        args: %{bot_id: @timer_bot.id, schedule_id: "s1"}
      )

      new_capabilities =
        put_in(@timer_bot.capabilities, ["scheduler", "schedules"], [
          %{
            "id" => "s2",
            "type" => "interval",
            "interval_min" => 1,
            "channel" => "#timertest",
            "message" => "Tock!"
          }
        ])

      :ok = Server.reload_capabilities("TimerTestBot", new_capabilities)

      Process.sleep(50)

      refute_enqueued(
        worker: BotScheduledMessageWorker,
        queue: :bots,
        args: %{bot_id: @timer_bot.id, schedule_id: "s1"}
      )

      assert_enqueued(
        worker: BotScheduledMessageWorker,
        queue: :bots,
        args: %{bot_id: @timer_bot.id, schedule_id: "s2"}
      )

      assert :sys.get_state(pid).capability_timers == %{}
    end

    test "reload cancels scheduler jobs when schedule was removed" do
      {:ok, pid} = Supervisor.start_bot(@timer_bot)

      assert_enqueued(
        worker: BotScheduledMessageWorker,
        queue: :bots,
        args: %{bot_id: @timer_bot.id, schedule_id: "s1"}
      )

      new_capabilities = put_in(@timer_bot.capabilities, ["scheduler", "schedules"], [])
      :ok = Server.reload_capabilities("TimerTestBot", new_capabilities)
      Process.sleep(50)

      refute_enqueued(
        worker: BotScheduledMessageWorker,
        queue: :bots,
        args: %{bot_id: @timer_bot.id, schedule_id: "s1"}
      )

      assert :sys.get_state(pid).capability_timers == %{}
    end

    test "capability without reschedule_delay does not crash" do
      # Help capability has no reschedule_delay
      bot = %{
        @bot_data
        | id: 997,
          name: "NoTimerBot",
          nickname: "NoTimerBot"
      }

      on_exit(fn -> Supervisor.stop_bot("NoTimerBot") end)

      {:ok, pid} = Supervisor.start_bot(bot)

      # Send a timer for help (which doesn't implement handle_timer or reschedule_delay)
      send(pid, {:capability_timer, :help, %{some: :payload}})
      Process.sleep(50)

      # Bot should still be alive
      assert Process.alive?(pid)
    end
  end

  describe "greeting and the newcomer's first command" do
    @greeter_bot %{
      id: 993,
      name: "GreetCooldownBot",
      nickname: "GreetCooldownBot",
      command_prefix: "!",
      created_by: "admin",
      enabled: true,
      # The provisioned bots use seconds-long cooldowns, which is where this bites.
      cooldown_ms: 3000,
      capabilities: %{
        "greeter" => %{"greeting" => "Welcome {nickname}!", "enabled" => true},
        "custom_commands" => %{"enabled" => true}
      },
      channel_configs: [%{channel_name: "#greettest", enabled: true, capability_overrides: %{}}],
      custom_commands: [%{trigger: "tour", response: "Seven rooms, no filler.", enabled: true}]
    }

    setup do
      {:ok, pid} = RetroHexChat.Channels.Supervisor.start_child("#greettest")
      Phoenix.PubSub.subscribe(RetroHexChat.PubSub, "channel:#greettest")

      on_exit(fn ->
        Supervisor.stop_bot("GreetCooldownBot")
        if Process.alive?(pid), do: RetroHexChat.Channels.Supervisor.stop_child(pid)
      end)

      :ok
    end

    defp await_bot_line(text) do
      assert_receive %{event: "new_message", payload: %{author: "GreetCooldownBot", content: c}},
                     2000

      if String.contains?(c, text), do: :ok, else: await_bot_line(text)
    end

    test "answers the command that follows its own greeting" do
      {:ok, _pid} = Supervisor.start_bot(@greeter_bot)

      # The newcomer arrives and is greeted.
      {:ok, _} = RetroHexChat.Channels.Server.join("#greettest", "newcomer")
      await_bot_line("Welcome newcomer!")

      # ...and immediately asks the bot something, as people do. A greeting is
      # not a reply to anything, so it must not have started the cooldown.
      {:ok, _} = RetroHexChat.Channels.Server.send_message("#greettest", "newcomer", "!tour")
      await_bot_line("Seven rooms, no filler.")
    end
  end

  describe "greeter delivery policy" do
    @private_greeter_bot %{
      id: 991,
      name: "PrivateGreetBot",
      nickname: "PrivateGreetBot",
      command_prefix: "!",
      created_by: "admin",
      enabled: true,
      cooldown_ms: 3000,
      capabilities: %{
        "greeter" => %{
          "greeting" => "Welcome {nickname}!",
          "greeting_delivery" => "private_notice",
          "repeat_window_sec" => 3600,
          "enabled" => true
        }
      },
      channel_configs: [
        %{channel_name: "#privategreet", enabled: true, capability_overrides: %{}}
      ],
      custom_commands: []
    }

    setup do
      {:ok, pid} = RetroHexChat.Channels.Supervisor.start_child("#privategreet")
      Phoenix.PubSub.subscribe(RetroHexChat.PubSub, "channel:#privategreet")
      Phoenix.PubSub.subscribe(RetroHexChat.PubSub, RetroHexChat.Topics.inbox("newcomer"))

      on_exit(fn ->
        Supervisor.stop_bot("PrivateGreetBot")
        if Process.alive?(pid), do: RetroHexChat.Channels.Supervisor.stop_child(pid)
      end)

      :ok
    end

    test "can deliver a greeting as a private notice scoped to the channel" do
      {:ok, _pid} = Supervisor.start_bot(@private_greeter_bot)

      {:ok, _} = RetroHexChat.Channels.Server.join("#privategreet", "newcomer")

      assert_receive %{
                       event: "new_notice",
                       payload: %{
                         author: "PrivateGreetBot",
                         channel: "#privategreet",
                         content: "Welcome newcomer!"
                       }
                     },
                     2000

      refute_receive %{event: "new_message", payload: %{author: "PrivateGreetBot"}}, 100
    end

    @onboarding_bot %{
      id: 992,
      name: "TourBot",
      nickname: "TourBot",
      command_prefix: "!",
      created_by: "admin",
      enabled: true,
      cooldown_ms: 3000,
      capabilities: %{
        "greeter" => %{
          "public_greeting" => "{nickname} just walked in.",
          "greeting" => "Welcome {nickname}!",
          "onboarding_1" => "/join enters a room.",
          "onboarding_2" => "Every room is a tab.",
          "greeting_delivery" => "private_notice",
          "repeat_window_sec" => 3600,
          "enabled" => true
        }
      },
      channel_configs: [
        %{channel_name: "#privategreet", enabled: true, capability_overrides: %{}}
      ],
      custom_commands: []
    }

    test "announces a newcomer once and tours them privately" do
      on_exit(fn -> Supervisor.stop_bot("TourBot") end)
      {:ok, _pid} = Supervisor.start_bot(@onboarding_bot)

      {:ok, _} = RetroHexChat.Channels.Server.join("#privategreet", "newcomer")

      # The room hears one line.
      assert_receive %{
                       event: "new_message",
                       payload: %{author: "TourBot", content: "newcomer just walked in."}
                     },
                     2000

      # The newcomer hears the rest, and only the newcomer.
      for content <- ["Welcome newcomer!", "/join enters a room.", "Every room is a tab."] do
        assert_receive %{
                         event: "new_notice",
                         payload: %{author: "TourBot", content: ^content}
                       },
                       2000
      end

      refute_receive %{event: "new_message", payload: %{author: "TourBot"}}, 200
    end

    test "only the announcement is written down" do
      # The tour is delivered by broadcast alone and never reaches
      # `Channels.Server.send_message`, so nobody scrolling back into the room
      # tomorrow reads somebody else's onboarding.
      on_exit(fn -> Supervisor.stop_bot("TourBot") end)
      {:ok, _pid} = Supervisor.start_bot(@onboarding_bot)

      {:ok, _} = RetroHexChat.Channels.Server.join("#privategreet", "newcomer")

      assert_receive %{event: "new_message", payload: %{author: "TourBot"}}, 2000
      refute_receive %{event: "new_message", payload: %{author: "TourBot"}}, 200

      persisted =
        RetroHexChat.Chat.Message
        |> Ecto.Query.where(author_nickname: "TourBot")
        |> RetroHexChat.Repo.all()

      assert [%{content: "newcomer just walked in."}] = persisted
    end

    test "says nothing when the ledger reports somebody already greeted" do
      # Which rejoin is a repeat is `Queries.record_greeting/4`'s arithmetic, and
      # `queries_test.exs` proves it against a real table. What belongs here is
      # the wiring: a verdict of `:within_window` reaches the bot and silences it.
      GreetingLedgerStub.set_answer(:within_window)
      on_exit(&GreetingLedgerStub.reset/0)

      {:ok, _pid} = Supervisor.start_bot(@private_greeter_bot)

      {:ok, _} = RetroHexChat.Channels.Server.join("#privategreet", "newcomer")

      refute_receive %{
                       event: "new_notice",
                       payload: %{author: "PrivateGreetBot", content: "Welcome newcomer!"}
                     },
                     300
    end
  end

  describe "a game room's bot" do
    @game_bot %{
      id: 993,
      name: "Scoreboard",
      nickname: "Scoreboard",
      command_prefix: "!",
      created_by: "admin",
      enabled: true,
      cooldown_ms: 0,
      capabilities: %{
        "greeter" => %{
          "greeting" => "Welcome to {channel}, {nickname}.",
          "greeting_delivery" => "private_notice",
          "repeat_window_sec" => 3600,
          "enabled" => true
        },
        "game" => %{"enabled" => true}
      },
      channel_configs: [
        %{channel_name: "#hex-pong", enabled: true, capability_overrides: %{}}
      ],
      custom_commands: []
    }

    setup do
      {:ok, pid} = RetroHexChat.Channels.Supervisor.start_child("#hex-pong")
      Phoenix.PubSub.subscribe(RetroHexChat.PubSub, "channel:#hex-pong")
      Phoenix.PubSub.subscribe(RetroHexChat.PubSub, RetroHexChat.Topics.inbox("newcomer"))

      on_exit(fn ->
        Supervisor.stop_bot("Scoreboard")
        if Process.alive?(pid), do: RetroHexChat.Channels.Supervisor.stop_child(pid)
      end)

      :ok
    end

    test "says what the room is for when nothing has been said in it yet" do
      {:ok, _pid} = Supervisor.start_bot(@game_bot)

      assert_receive %{event: "new_message", payload: %{author: "Scoreboard", content: intro}},
                     2000

      assert intro =~ "Hex Pong: "
      assert intro =~ "!ranking"
    end

    test "a room with history gets no introduction" do
      {:ok, _} =
        RetroHexChat.Channels.Server.join("#hex-pong", "regular")

      {:ok, _} = RetroHexChat.Channels.Server.send_message("#hex-pong", "regular", "hi")
      {:ok, _pid} = Supervisor.start_bot(@game_bot)

      refute_receive %{event: "new_message", payload: %{author: "Scoreboard"}}, 300
    end

    test "a newcomer is welcomed, then told about the game, once an hour" do
      {:ok, _pid} = Supervisor.start_bot(@game_bot)
      assert_receive %{event: "new_message", payload: %{author: "Scoreboard"}}, 2000
      {:ok, _} = RetroHexChat.Channels.Server.join("#hex-pong", "regular")
      {:ok, _} = RetroHexChat.Channels.Server.send_message("#hex-pong", "regular", "gg all")

      {:ok, _} = RetroHexChat.Channels.Server.join("#hex-pong", "newcomer")

      # In this order: the greeter's welcome, then what the game is, then its week.
      assert [welcome, about, week] = notices_within(1000)
      assert welcome == "Welcome to #hex-pong, newcomer."
      assert about =~ "Hex Pong: "
      assert week =~ "This week's challenge is"

      _ = RetroHexChat.Channels.Server.part("#hex-pong", "newcomer")
      {:ok, _} = RetroHexChat.Channels.Server.join("#hex-pong", "newcomer")

      # The greeter keeps its own window (the ledger, stubbed here); the game's
      # lines are not told twice within the hour.
      assert_receive %{event: "new_notice", payload: %{author: "Scoreboard"}}, 2000
      refute Enum.any?(notices_within(300), &(&1 =~ "Hex Pong: "))
    end

    test "a newcomer arriving under the introduction is not told the game again" do
      {:ok, _pid} = Supervisor.start_bot(@game_bot)

      assert_receive %{event: "new_message", payload: %{author: "Scoreboard", content: intro}},
                     2000

      {:ok, _} = RetroHexChat.Channels.Server.join("#hex-pong", "newcomer")

      # The introduction is the room's latest line and already says what the
      # game is; only the greeter's welcome and the week come privately.
      assert [welcome, week] = notices_within(1000)
      assert welcome == "Welcome to #hex-pong, newcomer."
      assert week =~ "This week's challenge is"
      assert intro =~ "Hex Pong: "
    end

    defp notices_within(ms) do
      receive do
        %{event: "new_notice", payload: %{author: "Scoreboard", content: content}} ->
          [content | notices_within(ms)]
      after
        ms -> []
      end
    end

    test "answers the game's questions in the room" do
      {:ok, _pid} = Supervisor.start_bot(@game_bot)
      assert_receive %{event: "new_message", payload: %{author: "Scoreboard"}}, 2000

      {:ok, _} = RetroHexChat.Channels.Server.join("#hex-pong", "asker")
      {:ok, _} = RetroHexChat.Channels.Server.send_message("#hex-pong", "asker", "!ranking")

      assert_receive %{event: "new_message", payload: %{author: "Scoreboard", content: answer}},
                     2000

      assert answer =~ "Hex Pong has no ranking yet."
    end
  end

  describe "a command addressed to the bot beats its mention response" do
    @command_bot %{
      id: 992,
      name: "OrderBot",
      nickname: "OrderBot",
      command_prefix: "!",
      created_by: "admin",
      enabled: true,
      cooldown_ms: 0,
      capabilities: %{
        "mention" => %{"response" => "Try !help for my commands.", "enabled" => true},
        "trivia" => %{"category" => "general", "enabled" => true},
        "dice" => %{"default_notation" => "1d20", "enabled" => true},
        "custom_commands" => %{"enabled" => true}
      },
      channel_configs: [%{channel_name: "#ordertest", enabled: true, capability_overrides: %{}}],
      custom_commands: []
    }

    setup do
      {:ok, pid} = RetroHexChat.Channels.Supervisor.start_child("#ordertest")
      Phoenix.PubSub.subscribe(RetroHexChat.PubSub, "channel:#ordertest")

      on_exit(fn ->
        Supervisor.stop_bot("OrderBot")
        if Process.alive?(pid), do: RetroHexChat.Channels.Supervisor.stop_child(pid)
      end)

      :ok
    end

    defp await_order_bot_line(match) do
      assert_receive %{event: "new_message", payload: %{author: "OrderBot", content: c}}, 2000
      if String.contains?(c, match), do: :ok, else: await_order_bot_line(match)
    end

    test "dice answers !OrderBot roll, not the mention fallback" do
      {:ok, _} = Supervisor.start_bot(@command_bot)
      {:ok, _} = RetroHexChat.Channels.Server.join("#ordertest", "player")

      {:ok, _} =
        RetroHexChat.Channels.Server.send_message("#ordertest", "player", "!OrderBot roll 1d20")

      await_order_bot_line("Rolling 1d20")
    end

    test "trivia answers !OrderBot trivia start, not the mention fallback" do
      {:ok, _} = Supervisor.start_bot(@command_bot)
      {:ok, _} = RetroHexChat.Channels.Server.join("#ordertest", "player")

      {:ok, _} =
        RetroHexChat.Channels.Server.send_message(
          "#ordertest",
          "player",
          "!OrderBot trivia start"
        )

      await_order_bot_line("Trivia started!")
    end

    test "the mention response still answers plain talk about the bot" do
      {:ok, _} = Supervisor.start_bot(@command_bot)
      {:ok, _} = RetroHexChat.Channels.Server.join("#ordertest", "player")

      {:ok, _} =
        RetroHexChat.Channels.Server.send_message("#ordertest", "player", "does OrderBot work?")

      await_order_bot_line("Try !help for my commands.")
    end
  end

  describe "durable capability state" do
    alias RetroHexChat.Bots.Queries

    setup do
      {:ok, bot} =
        Queries.create_bot(%{
          name: "DurableBot",
          nickname: "DurableBot",
          created_by: "admin",
          capabilities: %{"rss" => %{"enabled" => true, "feeds" => []}}
        })

      on_exit(fn -> Supervisor.stop_bot("DurableBot") end)
      {:ok, bot: bot}
    end

    test "a feed added at runtime is still there after the process dies", %{bot: bot} do
      {:ok, pid} =
        Supervisor.start_bot(%{
          id: bot.id,
          name: bot.name,
          nickname: bot.nickname,
          command_prefix: "!",
          created_by: "admin",
          enabled: true,
          cooldown_ms: 0,
          capabilities: bot.capabilities,
          channel_configs: [],
          custom_commands: []
        })

      :sys.replace_state(pid, fn s ->
        feeds = [%{"id" => "f1", "url" => "https://example.com/feed.xml", "channel" => "#news"}]
        update_in(s.capability_states, &Map.put(&1, :rss, %{feeds: feeds, poll_interval_ms: 1}))
      end)

      # Reach the persistence path the same way a poll does.
      send(pid, {:capability_timer, :rss, %{type: :noop}})
      Process.sleep(50)

      stored = Queries.get_bot(bot.id).capabilities

      assert [%{"id" => "f1", "url" => "https://example.com/feed.xml"}] =
               get_in(stored, ["rss", "feeds"]),
             "the feed an operator typed must outlive the process that held it"
    end
  end

  describe "a feed added at runtime gets polled" do
    @rss_bot %{
      id: 991,
      name: "FeedTimerBot",
      nickname: "FeedTimerBot",
      command_prefix: "!",
      created_by: "admin",
      enabled: true,
      cooldown_ms: 0,
      capabilities: %{"rss" => %{"enabled" => true, "feeds" => []}},
      channel_configs: [%{channel_name: "#feedtest", enabled: true, capability_overrides: %{}}],
      custom_commands: []
    }

    setup do
      {:ok, chan} = RetroHexChat.Channels.Supervisor.start_child("#feedtest")
      # Adding a feed is bot administration, so the asker must be a server
      # administrator — ops in the room are not enough.
      {:ok, _} = RetroHexChat.Channels.Server.join("#feedtest", "TestAdmin")

      on_exit(fn ->
        Supervisor.stop_bot("FeedTimerBot")
        if Process.alive?(chan), do: RetroHexChat.Channels.Supervisor.stop_child(chan)
      end)

      :ok
    end

    test "adding a feed enqueues its poll" do
      {:ok, pid} = Supervisor.start_bot(@rss_bot)

      assert :sys.get_state(pid).capability_timers == %{},
             "nothing to poll before a feed exists"

      send(pid, %{
        event: "new_message",
        payload: %{
          id: 1,
          channel: "#feedtest",
          author: "TestAdmin",
          content: "!FeedTimerBot rss add https://93.184.216.34/feed.xml #feedtest",
          type: :message,
          timestamp: DateTime.utc_now(),
          reply_to_id: nil,
          reply_to_author: nil,
          reply_to_preview: nil
        }
      })

      Process.sleep(80)
      state = :sys.get_state(pid)
      [%{"id" => id}] = state.capability_states.rss.feeds

      assert_enqueued(
        worker: RSSPollWorker,
        queue: :rss,
        args: %{bot_id: @rss_bot.id, feed_id: id}
      )

      assert state.capability_timers == %{},
             "a feed nobody polls is a feed that never publishes"
    end
  end

  describe "a visitor without an account starts watching" do
    @visitor_greeter_bot %{
      id: 993,
      name: "VisitorGreetBot",
      nickname: "VisitorGreetBot",
      command_prefix: "!",
      created_by: "admin",
      enabled: true,
      cooldown_ms: 3000,
      capabilities: %{
        "greeter" => %{
          "greeting" => "Welcome {nickname}!",
          "public_greeting" => "{nickname} just walked in.",
          "visitor_greeting" => "Hello {nickname}, you are watching {channel}.",
          "greeting_delivery" => "private_notice",
          "repeat_window_sec" => 60,
          "enabled" => true
        }
      },
      channel_configs: [
        %{channel_name: "#visitorgreet", enabled: true, capability_overrides: %{}}
      ],
      custom_commands: []
    }

    setup do
      {:ok, pid} = RetroHexChat.Channels.Supervisor.start_child("#visitorgreet")
      Phoenix.PubSub.subscribe(RetroHexChat.PubSub, "channel:#visitorgreet")
      Phoenix.PubSub.subscribe(RetroHexChat.PubSub, RetroHexChat.Topics.inbox("Guest4821"))
      {:ok, _bot} = Supervisor.start_bot(@visitor_greeter_bot)
      tab = spawn(fn -> receive do: (:stop -> :ok) end)

      on_exit(fn ->
        send(tab, :stop)
        Supervisor.stop_bot("VisitorGreetBot")
        if Process.alive?(pid), do: RetroHexChat.Channels.Supervisor.stop_child(pid)
      end)

      {:ok, tab: tab}
    end

    test "is greeted privately with the visitor greeting, and the room hears nothing",
         %{tab: tab} do
      {:ok, _} = RetroHexChat.Channels.Server.watch("#visitorgreet", tab, "Guest4821")

      assert_receive %{
                       event: "new_notice",
                       payload: %{
                         author: "VisitorGreetBot",
                         channel: "#visitorgreet",
                         content: "Hello Guest4821, you are watching #visitorgreet."
                       }
                     },
                     2000

      refute_receive %{event: "new_message", payload: %{author: "VisitorGreetBot"}}, 100
      refute_received %{event: "new_notice", payload: %{content: "Welcome Guest4821!"}}

      refute_enqueued(
        worker: BotEventLogWorker,
        args: %{bot_id: @visitor_greeter_bot.id, event_type: "channel_visitor_arrived"}
      )
    end

    test "a second tab of the same visitor is not a second arrival", %{tab: tab} do
      {:ok, _} = RetroHexChat.Channels.Server.watch("#visitorgreet", tab, "Guest4821")
      assert_receive {:visitor_arrived, %{nickname: "Guest4821"}}, 2000

      other_tab = spawn(fn -> receive do: (:stop -> :ok) end)
      on_exit(fn -> send(other_tab, :stop) end)
      {:ok, _} = RetroHexChat.Channels.Server.watch("#visitorgreet", other_tab, "Guest4821")

      refute_receive {:visitor_arrived, _}, 200
    end
  end
end
