defmodule RetroHexChat.Commands.Handlers.Bot do
  @moduledoc "Handler for /bot (Bot management commands)"
  use Gettext, backend: RetroHexChat.Gettext
  @behaviour RetroHexChat.Commands.Handler

  alias RetroHexChat.Bots.Capabilities.{CustomCommands, Greeter, Help, Mention}
  alias RetroHexChat.Bots.{Feeds, Lifecycle, Policy, Queries, Server}
  alias RetroHexChat.ChangesetErrors
  alias RetroHexChat.Channels.Name
  alias RetroHexChat.Chat.Content.IrcArt
  alias RetroHexChat.Chat.{Formatter, IrcEscapes}
  alias RetroHexChat.Commands.Handler
  alias RetroHexChat.Locales

  # Setting names are identifiers a user types verbatim, so they are interpolated
  # rather than translated. Handed to a catalog they came back as prose — the
  # Portuguese entry offered "data *" for `dice_*`, the French "dés *".
  @setting_keys ~w(
    prefix cooldown description language greeting farewell mention_response
    public_greeting onboarding_1 onboarding_2 onboarding_3 onboarding_4 visitor_greeting
    greeting_delivery onboarding_delivery farewell_delivery greeter_repeat_window
    dice_max_dice dice_max_sides dice_default
    mod_words mod_action mod_spam mod_flood mod_warn
    trivia_category trivia_time trivia_questions trivia_points
    sched_max sched_min_interval
    rss_interval rss_max_feeds rss_max_items
    game_announce
  )

  @delivery_modes ~w(public channel_notice private_notice silent)
  @rss_max_items_limit 10_000

  # One key per line of the tour, rather than a subcommand that appends one.
  # These scripts are pasted more than once — `docs/provisioning/` says so — and
  # an `addcmd`-shaped `addtour` would grow the tour by a copy every time.
  # Kept in step with the capability by `bot_test.exs`.
  @onboarding_keys ~w(onboarding_1 onboarding_2 onboarding_3 onboarding_4)

  @doc """
  Every key `/bot set` accepts.

  Public because it is the only honest answer to "is this provisioning script
  valid?" — every script in `docs/provisioning/` is linted against this list, which is
  how `arcade_enabled`, a setting the error message once advertised and no clause
  ever handled, got into a shipped script.
  """
  @spec settings() :: [String.t()]
  def settings, do: @setting_keys

  @impl true
  @spec validate(String.t()) :: :ok | {:error, String.t()}
  def validate(_), do: :ok

  @doc """
  Runs a `/bot` subcommand, for an administrator only.

  Every branch is authorized, reads included. A bot's roster, its prefix and
  cooldown, the custom commands someone wrote for it and the feed URLs it has
  been pointed at are all server configuration — knowing them is the first half
  of changing them, and the feed list in particular is a map of what the server
  reaches out to fetch.
  """
  @impl true
  @spec execute([String.t()], Handler.context()) :: Handler.result()
  def execute(args, context) do
    with :ok <- Policy.authorize(context), do: run(args, context)
  end

  @spec run([String.t()], Handler.context()) :: Handler.result()
  defp run([], _context) do
    {:ok, :ui_action, :open_bot_dialog, %{}}
  end

  defp run(["create", name | rest], context) do
    description = if rest == [], do: nil, else: Enum.join(rest, " ")
    do_create(name, description, context.nickname)
  end

  defp run(["destroy", name], _context) do
    do_destroy(name)
  end

  defp run(["list"], _context) do
    {:ok, :system, %{content: format_bot_list()}}
  end

  defp run(["info", name], _context) do
    do_info(name)
  end

  # Feeds are the one part of a bot's configuration that a provisioning script
  # could not reach: they live inside the rss capability's config, and `/bot set`
  # only ever handled scalars.
  defp run(["rss", "add", bot_name, url, channel], _context) do
    do_rss(bot_name, &Feeds.add(&1, url, channel), fn _bot ->
      dgettext("commands", "[BotService] Feed added to %{name}: %{url} → %{channel}",
        name: bot_name,
        url: url,
        channel: channel
      )
    end)
  end

  defp run(["rss", "remove", bot_name, feed_id], _context) do
    do_rss(bot_name, &Feeds.remove(&1, feed_id), fn _bot ->
      dgettext("commands", "[BotService] Feed '%{id}' removed from %{name}.",
        id: feed_id,
        name: bot_name
      )
    end)
  end

  defp run(["rss", "list", bot_name], _context) do
    case Queries.get_bot_by_name(bot_name) do
      nil ->
        {:error, dgettext("commands", "[BotService] Bot '%{name}' not found.", name: bot_name)}

      bot ->
        {:ok, :system, %{content: format_feed_list(bot_name, Feeds.list(bot))}}
    end
  end

  defp run(["join", bot_name, channel], _context) do
    do_join(bot_name, channel)
  end

  defp run(["part", bot_name, channel], _context) do
    do_part(bot_name, channel)
  end

  defp run(["enable", bot_name], _context) do
    do_set_enabled(bot_name, true)
  end

  defp run(["disable", bot_name], _context) do
    do_set_enabled(bot_name, false)
  end

  defp run(["set", bot_name, key | value_parts], _context) do
    value = Enum.join(value_parts, " ")
    do_set(bot_name, key, value)
  end

  # A room's picture, a line at a time: a console runs one line per command, and
  # a numbered line can be pasted twice without drawing the picture twice.
  defp run(["art", bot_name, channel, "clear"], _context) do
    do_art(bot_name, channel, &Map.delete(&1, "art"), fn ->
      dgettext("commands", "[BotService] %{name} draws no picture in %{channel} now.",
        name: bot_name,
        channel: Name.ensure_prefix(channel)
      )
    end)
  end

  defp run(["art", bot_name, channel, number, "|" <> line], _context) do
    with {:ok, index} <- art_line_number(number),
         text = IrcEscapes.decode(line),
         :ok <- art_line_fits(text) do
      put_line = fn greeter ->
        Map.update(greeter, "art", %{index => text}, &Map.put(&1, index, text))
      end

      do_art(bot_name, channel, put_line, fn ->
        dgettext(
          "commands",
          "[BotService] Line %{number} of %{name}'s picture in %{channel} set.",
          number: index,
          name: bot_name,
          channel: Name.ensure_prefix(channel)
        )
      end)
    end
  end

  defp run(["art" | _], _context) do
    {:error,
     dgettext(
       "commands",
       "[BotService] Usage: %{set} (%{second} for a second picture), or %{clear}",
       set: "/bot art <bot> <channel> <line 1-#{IrcArt.max_lines()}> |<text>",
       second: "2.<line>",
       clear: "/bot art <bot> <channel> clear"
     )}
  end

  defp run(["commands", bot_name], _context) do
    do_list_commands(bot_name)
  end

  defp run(["addcmd", bot_name, trigger | response_parts], context) do
    response = response_parts |> Enum.join(" ") |> IrcEscapes.decode()
    do_add_command(bot_name, trigger, response, context.nickname)
  end

  defp run(["delcmd", bot_name, trigger], _context) do
    do_delete_command(bot_name, trigger)
  end

  defp run(["help"], _context) do
    {:ok, :system, %{content: help_text()}}
  end

  defp run([subcmd | _], _context) do
    {:error, "Unknown /bot subcommand: #{subcmd}. Try /bot help"}
  end

  @impl true
  @spec help() :: map()
  def help do
    %{
      name: "bot",
      syntax: dgettext("commands", "/bot <subcommand> [args]"),
      description:
        dgettext("commands", "Create, manage, and configure bots for your channels.\n") <>
          dgettext(
            "commands",
            "Subcommands: create, destroy, list, info, join, part, enable, disable, "
          ) <>
          dgettext("commands", "set, art, commands, addcmd, delcmd, help.\n") <>
          dgettext(
            "commands",
            "Without arguments, opens the Bot Management dialog (admins) or shows bot list."
          ),
      examples: [
        dgettext("commands", "/bot create GreeterBot Welcomes new users"),
        dgettext("commands", "/bot join GreeterBot #general"),
        dgettext("commands", "/bot addcmd GreeterBot rules Read the #rules channel"),
        dgettext("commands", "/bot set GreeterBot greeting Welcome, {nickname}!"),
        dgettext("commands", "/bot art GreeterBot #general 1 |\\c04 ( welcome ) "),
        dgettext("commands", "/bot info GreeterBot"),
        dgettext("commands", "/bot list"),
        dgettext("commands", "/bot disable GreeterBot")
      ]
    }
  end

  @impl true
  @spec category() :: Handler.category()
  def category, do: :advanced

  # ── Private helpers ──

  @spec do_create(String.t(), String.t() | nil, String.t()) :: Handler.result()
  defp do_create(name, description, creator) do
    default_caps = %{
      "mention" => Mention.default_config(),
      "greeter" => Greeter.default_config(),
      "custom_commands" => CustomCommands.default_config(),
      "help" => Help.default_config()
    }

    attrs = %{
      name: name,
      nickname: name,
      description: description,
      created_by: creator,
      capabilities: default_caps
    }

    case Lifecycle.create(attrs) do
      {:ok, _bot} ->
        {:ok, :system,
         %{content: dgettext("commands", "[BotService] Bot '%{name}' created.", name: name)}}

      {:error, changeset} ->
        msg = format_changeset_errors(changeset)

        {:error,
         dgettext("commands", "[BotService] Failed to create bot: %{message}", message: msg)}
    end
  end

  @spec do_destroy(String.t()) :: Handler.result()
  @spec do_rss(String.t(), (map() -> {:ok, map()} | {:error, String.t()}), (map() -> String.t())) ::
          Handler.result()
  defp do_rss(bot_name, action, message) do
    case Queries.get_bot_by_name(bot_name) do
      nil ->
        {:error, dgettext("commands", "[BotService] Bot '%{name}' not found.", name: bot_name)}

      bot ->
        case action.(bot) do
          {:ok, updated} ->
            {:ok, :system, %{content: message.(updated)}}

          {:error, reason} ->
            {:error, dgettext("commands", "[BotService] %{reason}", reason: reason)}
        end
    end
  end

  @spec format_feed_list(String.t(), [map()]) :: String.t()
  defp format_feed_list(bot_name, []) do
    dgettext("commands", "[BotService] %{name} carries no feeds.", name: bot_name)
  end

  defp format_feed_list(bot_name, feeds) do
    lines =
      Enum.map_join(feeds, "\n", fn feed ->
        dgettext("commands", "  %{id} | %{channel} | %{url} | last checked: %{when}",
          id: feed["id"],
          channel: feed["channel"],
          url: feed["url"],
          when: feed["last_polled_at"] || dgettext("commands", "never")
        )
      end)

    dgettext("commands", "[BotService] Feeds for %{name}:", name: bot_name) <> "\n" <> lines
  end

  defp do_destroy(name) do
    case Queries.get_bot_by_name(name) do
      nil ->
        {:error, dgettext("commands", "[BotService] Bot '%{name}' not found.", name: name)}

      bot ->
        Lifecycle.destroy_bot(bot)

        {:ok, :system,
         %{content: dgettext("commands", "[BotService] Bot '%{name}' destroyed.", name: name)}}
    end
  end

  @spec do_info(String.t()) :: Handler.result()
  defp do_info(name) do
    case Queries.get_bot_by_name(name) do
      nil ->
        {:error, dgettext("commands", "[BotService] Bot '%{name}' not found.", name: name)}

      bot ->
        channels = Queries.list_channel_configs(bot.id)
        commands = Queries.list_custom_commands(bot.id)

        status =
          if bot.enabled,
            do: dgettext("commands", "Enabled"),
            else: dgettext("commands", "Disabled")

        runtime_info =
          case Server.get_state(bot.nickname) do
            {:ok, state} ->
              dgettext("commands", "Uptime stats: %{state_stats_messages_handled} msgs handled",
                state_stats_messages_handled: state.stats.messages_handled
              )

            {:error, :not_found} ->
              dgettext("commands", "Process: Not running")
          end

        lines =
          [
            dgettext("commands", "[BotService] Bot Info: %{name}", name: bot.name),
            dgettext("commands", "  Nickname: %{nickname}", nickname: bot.nickname),
            dgettext("commands", "  Status: %{status}", status: status),
            dgettext("commands", "  Prefix: %{command_prefix}",
              command_prefix: bot.command_prefix
            ),
            dgettext("commands", "  Cooldown: %{cooldown_ms}ms", cooldown_ms: bot.cooldown_ms),
            dgettext("commands", "  Language: %{language}",
              language: Locales.label(bot.locale) || dgettext("commands", "none")
            ),
            dgettext("commands", "  Created by: %{created_by}", created_by: bot.created_by),
            dgettext("commands", "  Channels: %{channels_count}",
              channels_count: length(channels)
            ),
            dgettext("commands", "  Commands: %{commands_count}",
              commands_count: length(commands)
            ),
            "  #{runtime_info}"
          ]
          |> maybe_add_description(bot.description)

        {:ok, :system, %{content: Enum.join(lines, "\n")}}
    end
  end

  @spec do_join(String.t(), String.t()) :: Handler.result()
  defp do_join(bot_name, channel) do
    channel = Name.ensure_prefix(channel)

    case Queries.get_bot_by_name(bot_name) do
      nil ->
        {:error, dgettext("commands", "[BotService] Bot '%{name}' not found.", name: bot_name)}

      bot ->
        join_bot_to_channel(bot, bot_name, channel)
    end
  end

  defp join_bot_to_channel(bot, bot_name, channel) do
    case Queries.add_channel_config(bot.id, channel) do
      {:ok, _} ->
        Lifecycle.if_running(bot.nickname, &Server.join_channel(&1, channel))

        {:ok, :system,
         %{
           content:
             dgettext("commands", "[BotService] Bot '%{name}' joined %{channel}.",
               name: bot_name,
               channel: channel
             )
         }}

      {:error, _} ->
        {:error,
         dgettext("commands", "[BotService] Bot '%{name}' is already in %{channel}.",
           name: bot_name,
           channel: channel
         )}
    end
  end

  @spec do_part(String.t(), String.t()) :: Handler.result()
  defp do_part(bot_name, channel) do
    channel = Name.ensure_prefix(channel)

    case Queries.get_bot_by_name(bot_name) do
      nil ->
        {:error, dgettext("commands", "[BotService] Bot '%{name}' not found.", name: bot_name)}

      bot ->
        Queries.remove_channel_config(bot.id, channel)
        Lifecycle.if_running(bot.nickname, &Server.part_channel(&1, channel))

        {:ok, :system,
         %{
           content:
             dgettext("commands", "[BotService] Bot '%{name}' left %{channel}.",
               name: bot_name,
               channel: channel
             )
         }}
    end
  end

  @spec do_set_enabled(String.t(), boolean()) :: Handler.result()
  defp do_set_enabled(bot_name, enabled) do
    case Queries.get_bot_by_name(bot_name) do
      nil ->
        {:error, dgettext("commands", "[BotService] Bot '%{name}' not found.", name: bot_name)}

      bot ->
        Queries.update_bot(bot, %{enabled: enabled})
        Lifecycle.if_running(bot.nickname, &Server.set_enabled(&1, enabled))

        action = if enabled, do: "enabled", else: "disabled"

        {:ok, :system,
         %{
           content:
             dgettext("commands", "[BotService] Bot '%{name}' %{action}.",
               name: bot_name,
               action: action
             )
         }}
    end
  end

  @spec do_set(String.t(), String.t(), String.t()) :: Handler.result()
  defp do_set(bot_name, key, value) do
    case Queries.get_bot_by_name(bot_name) do
      nil ->
        {:error, dgettext("commands", "[BotService] Bot '%{name}' not found.", name: bot_name)}

      bot ->
        case apply_setting(bot, key, value) do
          {:ok, msg} ->
            {:ok, :system,
             %{content: dgettext("commands", "[BotService] %{message}", message: msg)}}

          {:error, msg} ->
            {:error, dgettext("commands", "[BotService] %{message}", message: msg)}
        end
    end
  end

  # `5` is line 5 of the room's first picture, `2.5` line 5 of its second.
  @spec art_line_number(String.t()) :: {:ok, String.t()} | {:error, String.t()}
  defp art_line_number(number) do
    max = IrcArt.max_lines()
    pictures = Greeter.max_art_pictures()

    with {:ok, picture, line} <- split_art_number(number),
         true <- picture in 1..pictures//1 and line in 1..max//1 do
      {:ok, Greeter.art_key(picture, line)}
    else
      _other ->
        {:error,
         dgettext(
           "commands",
           "[BotService] A picture's line is numbered from 1 to %{max}, or from 2.1 to %{pictures}.%{max} for the room's next pictures.",
           max: max,
           pictures: pictures
         )}
    end
  end

  defp split_art_number(number) do
    case String.split(number, ".") do
      [line] -> parse_art_numbers("1", line)
      [picture, line] -> parse_art_numbers(picture, line)
      _other -> :error
    end
  end

  defp parse_art_numbers(picture, line) do
    with {p, ""} <- Integer.parse(picture),
         {n, ""} <- Integer.parse(line),
         do: {:ok, p, n},
         else: (_ -> :error)
  end

  @spec art_line_fits(String.t()) :: :ok | {:error, String.t()}
  defp art_line_fits(text) do
    max = IrcArt.max_columns()

    if String.length(Formatter.visible_text(text)) <= max,
      do: :ok,
      else:
        {:error,
         dgettext("commands", "[BotService] A picture's line holds at most %{max} characters.",
           max: max
         )}
  end

  # The picture lives in the greeter's overrides for that one room, so a bot
  # that greets in many rooms draws each its own, and the running bot is handed
  # the room's new overrides without a restart.
  @spec do_art(String.t(), String.t(), (map() -> map()), (-> String.t())) :: Handler.result()
  defp do_art(bot_name, channel, change, done) do
    channel = Name.ensure_prefix(channel)

    with {:bot, %{} = bot} <- {:bot, Queries.get_bot_by_name(bot_name)},
         {:room, %{} = config} <- {:room, Queries.get_channel_config(bot.id, channel)} do
      greeter = Map.get(config.capability_overrides, "greeter", %{})
      overrides = Map.put(config.capability_overrides, "greeter", change.(greeter))

      case Queries.put_capability_overrides(config, overrides) do
        {:ok, saved} ->
          Lifecycle.if_running(
            bot.nickname,
            &Server.put_channel_overrides(&1, channel, saved.capability_overrides)
          )

          {:ok, :system, %{content: done.()}}

        {:error, changeset} ->
          {:error, format_changeset_errors(changeset)}
      end
    else
      {:bot, nil} ->
        {:error, dgettext("commands", "[BotService] Bot '%{name}' not found.", name: bot_name)}

      {:room, nil} ->
        {:error,
         dgettext(
           "commands",
           "[BotService] Bot '%{name}' is not in %{channel}: /bot join it first.",
           name: bot_name,
           channel: channel
         )}
    end
  end

  @spec apply_setting(map(), String.t(), String.t()) :: {:ok, String.t()} | {:error, String.t()}
  defp apply_setting(bot, "prefix", value) do
    case Queries.update_bot(bot, %{command_prefix: value}) do
      {:ok, _} ->
        maybe_update_running(bot.nickname, %{command_prefix: value})
        {:ok, dgettext("commands", "Prefix set to '%{value}'.", value: value)}

      {:error, _} ->
        {:error, dgettext("commands", "Invalid prefix.")}
    end
  end

  defp apply_setting(bot, "cooldown", value) do
    case Integer.parse(value) do
      {ms, _} ->
        case Queries.update_bot(bot, %{cooldown_ms: ms}) do
          {:ok, _} ->
            maybe_update_running(bot.nickname, %{cooldown_ms: ms})
            {:ok, dgettext("commands", "Cooldown set to %{ms}ms.", ms: ms)}

          {:error, _} ->
            {:error, dgettext("commands", "Invalid cooldown value.")}
        end

      :error ->
        {:error, dgettext("commands", "Cooldown must be a number.")}
    end
  end

  defp apply_setting(bot, "description", value) do
    Queries.update_bot(bot, %{description: value})
    {:ok, dgettext("commands", "Description updated.")}
  end

  # `none` clears it, as every other text setting reads it.
  defp apply_setting(bot, "language", value) do
    case Lifecycle.set_locale(bot, if(value in ["none", ""], do: nil, else: value)) do
      {:ok, %{locale: nil}} ->
        {:ok, dgettext("commands", "%{name} no longer has a language.", name: bot.name)}

      {:ok, %{locale: locale}} ->
        {:ok,
         dgettext("commands", "%{name} speaks %{language} (%{code}).",
           name: bot.name,
           language: Locales.label(locale),
           code: locale
         )}

      {:error, :unknown_locale} ->
        {:error,
         dgettext("commands", "Unknown language: %{code}. Languages: %{codes}",
           code: value,
           codes: Enum.join(Locales.codes(), ", ")
         )}

      {:error, _changeset} ->
        {:error, dgettext("commands", "The language could not be saved.")}
    end
  end

  defp apply_setting(bot, "greeting", value) do
    greeter_reply(bot, "greeting", value, dgettext("commands", "Greeting disabled."), fn text ->
      dgettext("commands", "Greeting set to '%{greeting}'.", greeting: text)
    end)
  end

  defp apply_setting(bot, "public_greeting", value) do
    greeter_reply(
      bot,
      "public_greeting",
      value,
      dgettext("commands", "Public greeting disabled."),
      &dgettext("commands", "Public greeting set to '%{greeting}'.", greeting: &1)
    )
  end

  defp apply_setting(bot, "visitor_greeting", value) do
    greeter_reply(
      bot,
      "visitor_greeting",
      value,
      dgettext("commands", "The bot will not greet visitors."),
      &dgettext("commands", "The bot will greet visitors with '%{greeting}'.", greeting: &1)
    )
  end

  defp apply_setting(bot, key, value) when key in @onboarding_keys do
    greeter_reply(
      bot,
      key,
      value,
      dgettext("commands", "Onboarding line %{key} cleared.", key: key),
      &dgettext("commands", "Onboarding line %{key} set to '%{line}'.", key: key, line: &1)
    )
  end

  defp apply_setting(bot, "farewell", value) do
    farewell = if value == "none", do: nil, else: IrcEscapes.decode(value)
    caps = put_capability_field(bot.capabilities, "greeter", "farewell", farewell)
    Queries.update_bot(bot, %{capabilities: caps})
    reload_bot_capabilities(bot)

    message =
      if farewell do
        dgettext("commands", "Farewell set to '%{farewell}'.", farewell: farewell)
      else
        dgettext("commands", "Farewell disabled.")
      end

    {:ok, message}
  end

  defp apply_setting(bot, "greeting_delivery", value) do
    update_delivery_setting(bot, "greeting_delivery", value)
  end

  defp apply_setting(bot, "onboarding_delivery", value) do
    update_delivery_setting(bot, "onboarding_delivery", value)
  end

  defp apply_setting(bot, "farewell_delivery", value) do
    update_delivery_setting(bot, "farewell_delivery", value)
  end

  defp apply_setting(bot, "greeter_repeat_window", value) do
    update_capability_int(bot, "greeter", "repeat_window_sec", value, 0, 86_400)
  end

  defp apply_setting(bot, "mention_response", value) do
    caps = put_capability_field(bot.capabilities, "mention", "response", IrcEscapes.decode(value))
    Queries.update_bot(bot, %{capabilities: caps})
    reload_bot_capabilities(bot)
    {:ok, dgettext("commands", "Mention response updated.")}
  end

  # ── Dice settings ──

  defp apply_setting(bot, "dice_max_dice", value) do
    update_capability_int(bot, "dice", "max_dice", value, 1, 1000)
  end

  defp apply_setting(bot, "dice_max_sides", value) do
    update_capability_int(bot, "dice", "max_sides", value, 2, 10_000)
  end

  defp apply_setting(bot, "dice_default", value) do
    update_capability_field(bot, "dice", "default_notation", value)
  end

  # ── Moderation settings ──

  defp apply_setting(bot, "mod_words", value) do
    words = value |> String.split(",") |> Enum.map(&String.trim/1) |> Enum.reject(&(&1 == ""))
    update_capability_field(bot, "moderation", "blocked_words", words)
  end

  defp apply_setting(bot, "mod_action", value) do
    if value in ["warn", "mute", "kick"] do
      update_capability_field(bot, "moderation", "action", value)
    else
      {:error, dgettext("commands", "Action must be: warn, mute, or kick.")}
    end
  end

  defp apply_setting(bot, "mod_spam", value) do
    update_capability_int(bot, "moderation", "spam_threshold", value, 2, 100)
  end

  defp apply_setting(bot, "mod_flood", value) do
    update_capability_int(bot, "moderation", "flood_threshold", value, 2, 100)
  end

  defp apply_setting(bot, "mod_warn", value) do
    update_capability_field(bot, "moderation", "warn_message", IrcEscapes.decode(value))
  end

  # ── Trivia settings ──

  defp apply_setting(bot, "trivia_category", value) do
    update_capability_field(bot, "trivia", "category", value)
  end

  defp apply_setting(bot, "trivia_time", value) do
    update_capability_int(bot, "trivia", "time_limit_sec", value, 5, 300)
  end

  defp apply_setting(bot, "trivia_questions", value) do
    update_capability_int(bot, "trivia", "questions_per_round", value, 1, 50)
  end

  defp apply_setting(bot, "trivia_points", value) do
    update_capability_int(bot, "trivia", "points_per_answer", value, 1, 1000)
  end

  # ── Scheduler settings ──

  defp apply_setting(bot, "sched_max", value) do
    update_capability_int(bot, "scheduler", "max_schedules", value, 1, 50)
  end

  defp apply_setting(bot, "sched_min_interval", value) do
    update_capability_int(bot, "scheduler", "min_interval_min", value, 1, 1440)
  end

  # ── RSS settings ──

  defp apply_setting(bot, "rss_interval", value) do
    update_capability_int(bot, "rss", "poll_interval_min", value, 5, 1440)
  end

  defp apply_setting(bot, "rss_max_feeds", value) do
    update_capability_int(bot, "rss", "max_feeds", value, 1, 20)
  end

  defp apply_setting(bot, "rss_max_items", value) do
    update_capability_int(bot, "rss", "max_items_per_poll", value, 1, @rss_max_items_limit)
  end

  # ── Game settings ──

  defp apply_setting(bot, "game_announce", value) when value in ["on", "off"] do
    update_capability_field(bot, "game", "enabled", value == "on")
  end

  defp apply_setting(_bot, "game_announce", _value) do
    {:error, dgettext("commands", "%{setting} must be on or off.", setting: "game_announce")}
  end

  defp apply_setting(_bot, key, _value) do
    {:error,
     dgettext("commands", "Unknown setting '%{key}'. Valid: %{settings}",
       key: key,
       settings: Enum.join(@setting_keys, ", ")
     )}
  end

  # A greeter line saved: `off` when it was cleared, `on` given the line kept.
  @spec greeter_reply(map(), String.t(), String.t(), String.t(), (String.t() -> String.t())) ::
          {:ok, String.t()}
  defp greeter_reply(bot, key, value, off, on) do
    case update_greeter_text(bot, key, value) do
      {:ok, nil} -> {:ok, off}
      {:ok, text} -> {:ok, on.(text)}
    end
  end

  # Every line a greeter can say is stored the same way: `none` clears it, and
  # anything else carries IRC formatting escapes that have to be decoded before
  # they reach the config, because the script that sets them is plain text.
  @spec update_greeter_text(map(), String.t(), String.t()) :: {:ok, String.t() | nil}
  defp update_greeter_text(bot, field, value) do
    text = if value == "none", do: nil, else: IrcEscapes.decode(value)
    caps = put_capability_field(bot.capabilities, "greeter", field, text)
    Queries.update_bot(bot, %{capabilities: caps})
    reload_bot_capabilities(bot)
    {:ok, text}
  end

  @spec update_delivery_setting(map(), String.t(), String.t()) ::
          {:ok, String.t()} | {:error, String.t()}
  defp update_delivery_setting(bot, field, value) do
    if value in @delivery_modes do
      update_capability_field(bot, "greeter", field, value)
    else
      {:error,
       dgettext("commands", "%{field} must be one of: %{modes}.",
         field: field,
         modes: Enum.join(@delivery_modes, ", ")
       )}
    end
  end

  # A bot owns only greeter, custom_commands, help and mention at creation; the
  # rest come into being on their first setting. `Map.update/4` would ignore the
  # updater for an absent key and store the bare default, so that first setting —
  # the one that turns the capability on — arrived with its value already gone.
  @spec put_capability_field(map(), String.t(), String.t(), term()) :: map()
  defp put_capability_field(capabilities, cap_name, field, value) do
    Map.update(capabilities, cap_name, %{field => value}, &Map.put(&1, field, value))
  end

  @spec update_capability_field(map(), String.t(), String.t(), term()) ::
          {:ok, String.t()} | {:error, String.t()}
  defp update_capability_field(bot, cap_name, field, value) do
    caps = put_capability_field(bot.capabilities, cap_name, field, value)
    Queries.update_bot(bot, %{capabilities: caps})
    reload_bot_capabilities(bot)
    display = if is_list(value), do: Enum.join(value, ", "), else: inspect(value)

    {:ok,
     dgettext("commands", "%{cap_name}.%{field} set to %{display}.",
       cap_name: cap_name,
       field: field,
       display: display
     )}
  end

  @spec update_capability_int(map(), String.t(), String.t(), String.t(), integer(), integer()) ::
          {:ok, String.t()} | {:error, String.t()}
  defp update_capability_int(bot, cap_name, field, value_str, min, max) do
    case Integer.parse(value_str) do
      {n, _} when n >= min and n <= max ->
        update_capability_field(bot, cap_name, field, n)

      {_, _} ->
        {:error, "#{field} must be between #{min} and #{max}."}

      :error ->
        {:error, "#{field} must be a number."}
    end
  end

  @spec do_list_commands(String.t()) :: Handler.result()
  defp do_list_commands(bot_name) do
    case Queries.get_bot_by_name(bot_name) do
      nil ->
        {:error, dgettext("commands", "[BotService] Bot '%{name}' not found.", name: bot_name)}

      bot ->
        commands = Queries.list_custom_commands(bot.id)
        format_command_list(bot, bot_name, commands)
    end
  end

  defp format_command_list(_bot, bot_name, []) do
    {:ok, :system,
     %{
       content:
         dgettext("commands", "[BotService] %{name} has no custom commands.", name: bot_name)
     }}
  end

  defp format_command_list(bot, bot_name, commands) do
    lines =
      [dgettext("commands", "[BotService] Commands for %{bot_name}:", bot_name: bot_name)] ++
        Enum.map(commands, &format_command_line(bot, bot_name, &1))

    {:ok, :system, %{content: Enum.join(lines, "\n")}}
  end

  defp format_command_line(bot, bot_name, cmd) do
    status = if cmd.enabled, do: "", else: " [disabled]"

    dgettext(
      "commands",
      "  %{command_prefix}%{bot_name} %{trigger} — %{cmd_description_cmd_response}%{status}",
      command_prefix: bot.command_prefix,
      bot_name: bot_name,
      trigger: cmd.trigger,
      cmd_description_cmd_response: cmd.description || cmd.response,
      status: status
    )
  end

  @spec do_add_command(String.t(), String.t(), String.t(), String.t()) :: Handler.result()
  defp do_add_command(bot_name, trigger, response, added_by) do
    case Queries.get_bot_by_name(bot_name) do
      nil ->
        {:error, dgettext("commands", "[BotService] Bot '%{name}' not found.", name: bot_name)}

      bot ->
        attrs = %{trigger: trigger, response: response, added_by: added_by}

        case Queries.add_custom_command(bot.id, attrs) do
          {:ok, _} ->
            Lifecycle.reload_commands(bot)

            {:ok, :system,
             %{
               content:
                 dgettext("commands", "[BotService] Command '%{trigger}' set for %{name}.",
                   trigger: trigger,
                   name: bot_name
                 )
             }}

          {:error, changeset} ->
            msg = format_changeset_errors(changeset)

            {:error,
             dgettext("commands", "[BotService] Failed to add command '%{trigger}': %{message}",
               trigger: trigger,
               message: msg
             )}
        end
    end
  end

  @spec do_delete_command(String.t(), String.t()) :: Handler.result()
  defp do_delete_command(bot_name, trigger) do
    case Queries.get_bot_by_name(bot_name) do
      nil ->
        {:error, dgettext("commands", "[BotService] Bot '%{name}' not found.", name: bot_name)}

      bot ->
        Queries.remove_custom_command(bot.id, trigger)
        Lifecycle.reload_commands(bot)

        {:ok, :system,
         %{
           content:
             dgettext("commands", "[BotService] Command '%{trigger}' removed from %{name}.",
               trigger: trigger,
               name: bot_name
             )
         }}
    end
  end

  @spec reload_bot_capabilities(map()) :: :ok
  defp reload_bot_capabilities(bot) do
    Lifecycle.if_running(bot.nickname, fn nickname ->
      fresh = Queries.get_bot_by_name(bot.name)
      if fresh, do: Server.reload_capabilities(nickname, fresh.capabilities)
    end)
  end

  @spec maybe_update_running(String.t(), map()) :: :ok
  defp maybe_update_running(nickname, updates) do
    Lifecycle.if_running(nickname, &Server.update_config(&1, updates))
  end

  @spec format_bot_list() :: String.t()
  defp format_bot_list do
    case Queries.list_bots() do
      [] ->
        dgettext("commands", "[BotService] No bots configured.")

      bots ->
        lines =
          [dgettext("commands", "[BotService] Bots:")] ++ Enum.map(bots, &format_bot_entry/1)

        Enum.join(lines, "\n")
    end
  end

  defp format_bot_entry(bot) do
    status = if bot.enabled, do: dgettext("commands", "ON"), else: dgettext("commands", "OFF")
    description = bot.description || dgettext("commands", "No description")

    dgettext("commands", "  %{name} [%{status}] — %{description}",
      name: bot.name,
      status: status,
      description: description
    )
  end

  @spec format_changeset_errors(Ecto.Changeset.t()) :: String.t()
  defp format_changeset_errors(changeset) do
    ChangesetErrors.by_field(changeset)
    |> Enum.map(fn {field, errors} ->
      dgettext("commands", "%{field}: %{errors}", field: field, errors: Enum.join(errors, ", "))
    end)
    |> Enum.join("; ")
  end

  @spec maybe_add_description([String.t()], String.t() | nil) :: [String.t()]
  defp maybe_add_description(lines, nil), do: lines

  defp maybe_add_description(lines, desc),
    do: lines ++ [dgettext("commands", "  Description: %{desc}", desc: desc)]

  @spec help_text() :: String.t()
  defp help_text do
    """
    [BotService] Bot Commands:
      /bot create <name> [description] — Create a new bot
      /bot destroy <name> — Delete a bot
      /bot list — List all bots
      /bot info <name> — Show bot details
      /bot join <bot> <channel> — Add bot to channel
      /bot part <bot> <channel> — Remove bot from channel
      /bot enable <bot> — Enable a bot
      /bot disable <bot> — Disable a bot
      /bot set <bot> <key> <value> — Change bot setting
      /bot art <bot> <channel> <n> |<text> — Line n (1-30) of the picture the bot draws above its welcome in that channel; 2.n for a second picture, 3.n a third
      /bot art <bot> <channel> clear — Remove that channel's picture
      /bot commands <bot> — List bot's custom commands
      /bot addcmd <bot> <trigger> <response> — Add custom command
      /bot delcmd <bot> <trigger> — Remove custom command
    Settings: prefix, cooldown, description, language, greeting, farewell, mention_response,
      public_greeting, onboarding_1, onboarding_2, onboarding_3, onboarding_4,
      visitor_greeting, greeting_delivery, onboarding_delivery, farewell_delivery, greeter_repeat_window,
      dice_max_dice, dice_max_sides, dice_default,
      mod_words, mod_action, mod_spam, mod_flood, mod_warn,
      trivia_category, trivia_time, trivia_questions, trivia_points,
      sched_max, sched_min_interval,
      rss_interval, rss_max_feeds, rss_max_items,
      game_announce
    language takes a code such as pt_BR (none removes it): the flag beside the bot's name.
    game_announce on|off: the bot says the Retro Games matches played in its channels.
    Bot text accepts IRC formatting escapes: \\c04 red, \\b bold, \\i italic,
      \\u underline, \\s strike, \\v reverse, \\o reset.
    """
  end
end
