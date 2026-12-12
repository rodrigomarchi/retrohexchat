defmodule RetroHexChat.Commands.Registry do
  @moduledoc """
  Maps command names to handler modules.
  Handlers are registered at compile time.
  """

  use Gettext, backend: RetroHexChat.Gettext

  @commands %{
    "admin" => RetroHexChat.Commands.Handlers.Admin,
    "alias" => RetroHexChat.Commands.Handlers.Alias,
    "ascii" => RetroHexChat.Commands.Handlers.Ascii,
    "announce" => RetroHexChat.Commands.Handlers.Announce,
    "autorespond" => RetroHexChat.Commands.Handlers.AutoRespond,
    "autojoin" => RetroHexChat.Commands.Handlers.AutoJoin,
    "away" => RetroHexChat.Commands.Handlers.Away,
    "ban" => RetroHexChat.Commands.Handlers.Ban,
    "bio" => RetroHexChat.Commands.Handlers.Bio,
    "bot" => RetroHexChat.Commands.Handlers.Bot,
    "challenge" => RetroHexChat.Commands.Handlers.Challenge,
    "clear" => RetroHexChat.Commands.Handlers.Clear,
    "clearmotd" => RetroHexChat.Commands.Handlers.ClearMotd,
    "clearwelcome" => RetroHexChat.Commands.Handlers.ClearWelcome,
    "cs" => RetroHexChat.Commands.Handlers.Cs,
    "deop" => RetroHexChat.Commands.Handlers.Deop,
    "devoice" => RetroHexChat.Commands.Handlers.Devoice,
    "event" => RetroHexChat.Commands.Handlers.Event,
    "help" => RetroHexChat.Commands.Handlers.Help,
    "ignore" => RetroHexChat.Commands.Handlers.Ignore,
    "invite" => RetroHexChat.Commands.Handlers.Invite,
    "join" => RetroHexChat.Commands.Handlers.Join,
    "kick" => RetroHexChat.Commands.Handlers.Kick,
    "knock" => RetroHexChat.Commands.Handlers.Knock,
    "leave" => RetroHexChat.Commands.Handlers.Part,
    "lfg" => RetroHexChat.Commands.Handlers.Lfg,
    "list" => RetroHexChat.Commands.Handlers.List,
    "me" => RetroHexChat.Commands.Handlers.Me,
    "mode" => RetroHexChat.Commands.Handlers.Mode,
    "motd" => RetroHexChat.Commands.Handlers.Motd,
    "msg" => RetroHexChat.Commands.Handlers.Msg,
    "mute" => RetroHexChat.Commands.Handlers.MuteCmd,
    "nick" => RetroHexChat.Commands.Handlers.Nick,
    "notice" => RetroHexChat.Commands.Handlers.Notice,
    "notice_routing" => RetroHexChat.Commands.Handlers.NoticeRouting,
    "notify" => RetroHexChat.Commands.Handlers.Notify,
    "ns" => RetroHexChat.Commands.Handlers.Ns,
    "op" => RetroHexChat.Commands.Handlers.Op,
    "p2p" => RetroHexChat.Commands.Handlers.Lobby,
    "paint" => RetroHexChat.Commands.Handlers.Paint,
    "part" => RetroHexChat.Commands.Handlers.Part,
    "popups" => RetroHexChat.Commands.Handlers.Popups,
    "perform" => RetroHexChat.Commands.Handlers.Perform,
    "query" => RetroHexChat.Commands.Handlers.Query,
    "quit" => RetroHexChat.Commands.Handlers.Quit,
    "radio" => RetroHexChat.Commands.Handlers.Radio,
    "dos" => RetroHexChat.Commands.Handlers.Dos,
    "reactos" => RetroHexChat.Commands.Handlers.Reactos,
    "kolibrios" => RetroHexChat.Commands.Handlers.Kolibrios,
    "riscos" => RetroHexChat.Commands.Handlers.Riscos,
    "atarist" => RetroHexChat.Commands.Handlers.Atarist,
    "dsl" => RetroHexChat.Commands.Handlers.Dsl,
    "pdp11" => RetroHexChat.Commands.Handlers.Pdp11,
    "setmotd" => RetroHexChat.Commands.Handlers.SetMotd,
    "setwelcome" => RetroHexChat.Commands.Handlers.SetWelcome,
    "slow" => RetroHexChat.Commands.Handlers.Slow,
    "timer" => RetroHexChat.Commands.Handlers.Timer,
    "pin" => RetroHexChat.Commands.Handlers.Pin,
    "topic" => RetroHexChat.Commands.Handlers.Topic,
    "unpin" => RetroHexChat.Commands.Handlers.Unpin,
    "transfer" => RetroHexChat.Commands.Handlers.Transfer,
    "umode" => RetroHexChat.Commands.Handlers.Umode,
    "unban" => RetroHexChat.Commands.Handlers.Unban,
    "unignore" => RetroHexChat.Commands.Handlers.Unignore,
    "unmute" => RetroHexChat.Commands.Handlers.Unmute,
    "voice" => RetroHexChat.Commands.Handlers.VoiceCmd,
    "wallops" => RetroHexChat.Commands.Handlers.Wallops,
    "whois" => RetroHexChat.Commands.Handlers.Whois,
    "whowas" => RetroHexChat.Commands.Handlers.Whowas
  }

  @category_order [:basics, :channel, :user, :config, :advanced]
  @category_labels %{
    basics: dgettext_noop("commands", "Basics"),
    channel: dgettext_noop("commands", "Channel"),
    user: dgettext_noop("commands", "User"),
    config: dgettext_noop("commands", "Configuration"),
    advanced: dgettext_noop("commands", "Advanced")
  }

  @spec lookup(String.t()) :: {:ok, module()} | {:error, :unknown_command}
  def lookup(name) do
    case Map.fetch(@commands, name) do
      {:ok, module} -> {:ok, module}
      :error -> {:error, :unknown_command}
    end
  end

  @spec list_commands() :: [String.t()]
  def list_commands do
    Map.keys(@commands)
  end

  @spec known?(String.t()) :: boolean()
  def known?(name), do: Map.has_key?(@commands, name)

  @doc """
  Returns metadata for all commands: name, description, category label.
  """
  @spec command_metadata() :: [
          %{
            name: String.t(),
            description: String.t(),
            category: String.t(),
            category_atom: atom()
          }
        ]
  def command_metadata do
    for {name, module} <- @commands do
      help = module.help()

      category =
        if function_exported?(module, :category, 0),
          do: module.category(),
          else: :basics

      %{
        name: name,
        description: help.description,
        category: @category_labels |> Map.fetch!(category) |> t(),
        category_atom: category
      }
    end
  end

  @doc """
  Returns the syntax definition for a given command name, or nil if not available.
  """
  @spec get_syntax(String.t()) :: RetroHexChat.Commands.CommandSyntax.t() | nil
  def get_syntax(name) do
    case Map.fetch(@commands, name) do
      {:ok, module} -> syntax_definition(module)
      :error -> nil
    end
  end

  @doc """
  Returns all available syntax definitions as a map of command name to CommandSyntax.
  """
  @spec all_syntax_definitions() :: %{String.t() => RetroHexChat.Commands.CommandSyntax.t()}
  def all_syntax_definitions do
    @commands
    |> Enum.map(fn {name, module} ->
      {name, syntax_definition(module)}
    end)
    |> Enum.reject(fn {_name, syntax} -> is_nil(syntax) end)
    |> Map.new()
  end

  defp syntax_definition(module) do
    if Code.ensure_loaded?(module) and function_exported?(module, :syntax_definition, 0) do
      module.syntax_definition()
    end
  end

  @doc """
  Returns commands grouped by category in display order.
  Each group is `{category_label, [%{name, description}]}`.
  """
  @spec commands_by_category() :: [{String.t(), [%{name: String.t(), description: String.t()}]}]
  def commands_by_category do
    grouped =
      command_metadata()
      |> Enum.group_by(& &1.category_atom)

    for cat <- @category_order, commands = Map.get(grouped, cat, []), commands != [] do
      label = @category_labels |> Map.fetch!(cat) |> t()
      sorted = Enum.sort_by(commands, & &1.name)
      {label, Enum.map(sorted, &Map.take(&1, [:name, :description]))}
    end
  end

  defp t(msgid), do: Gettext.dgettext(RetroHexChat.Gettext, "commands", msgid)
end
