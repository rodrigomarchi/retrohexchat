defmodule RetroHexChat.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    Supervisor.start_link(children(), strategy: :one_for_one, name: RetroHexChat.Supervisor)
  end

  @doc """
  The domain's processes, in the order they start; they stop in the reverse.
  """
  @spec children() :: [Supervisor.child_spec() | {module(), term()} | module()]
  def children do
    [
      RetroHexChat.PromEx,
      RetroHexChat.Repo,
      {DNSCluster, query: Application.get_env(:retro_hex_chat, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: RetroHexChat.PubSub},
      {Registry, keys: :unique, name: RetroHexChat.Channels.ChannelRegistry},
      RetroHexChat.Services.SettingsCache,
      RetroHexChat.Flight,
      RetroHexChat.Channels.Snapshots,
      RetroHexChat.Channels.Memberships,
      RetroHexChat.ShareLinks.Memo,
      RetroHexChat.Channels.Supervisor,
      RetroHexChat.Accounts.GuestNames,
      RetroHexChat.P2P.RateLimitTable,
      RetroHexChat.P2P.Turn.Supervisor,
      {Registry, keys: :unique, name: RetroHexChat.Lobby.SessionRegistry},
      RetroHexChat.Lobby.Supervisor,
      {Registry, keys: :unique, name: RetroHexChat.GroupCall.RoomRegistry},
      {Registry, keys: :unique, name: RetroHexChat.GroupCall.PeerRegistry},
      RetroHexChat.GroupCall.Supervisor,
      {Registry, keys: :unique, name: RetroHexChat.VirtualSpace.SessionRegistry},
      RetroHexChat.VirtualSpace.Supervisor,
      # After the spaces it watches: it re-adopts the worlds that outlived a
      # restart of its own, and there is nothing to adopt before they exist.
      RetroHexChat.VirtualSpace.SessionRecorder,
      {Registry, keys: :unique, name: RetroHexChat.Arcade.SessionRegistry},
      RetroHexChat.Arcade.Supervisor,
      RetroHexChat.Admin.BanCache,
      RetroHexChat.Admin.RoleCache,
      RetroHexChat.Chat.CustomEmojis,
      RetroHexChat.Admin.GlobalMuteTable,
      # One shard per scheduler: every presence read and write is a call to the
      # shard that owns the topic, and a single shard serialises the whole
      # server's channels behind each other.
      {RetroHexChat.Presence.Tracker, pool_size: System.schedulers_online()},
      RetroHexChat.Presence.Activity,
      RetroHexChat.Games.Board,
      RetroHexChat.VirtualSpace.Rosters,
      # Ahead of nothing in particular, but after the channel servers it parts
      # people from: it decides when the last of someone's screens has closed.
      RetroHexChat.Surfaces,
      RetroHexChat.RateLimit.Table,
      RetroHexChat.Scraper.Cache,
      RetroHexChat.Radio.Cache,
      RetroHexChat.Presence.WhowasCache,
      RetroHexChat.Services.NickServ,
      RetroHexChat.Services.ChanServ,
      {Registry, keys: :unique, name: RetroHexChat.Bots.BotRegistry},
      # Ahead of the bots themselves: a bot that speaks before the pacer exists
      # would speak unpaced, which is the burst this prevents.
      RetroHexChat.Bots.Pace,
      RetroHexChat.Bots.Supervisor,
      # After everything a job calls, so a job still running when the node
      # stops finds it alive: Oban stops first and waits for its jobs. Ahead of
      # the loader, whose bots schedule jobs as they start.
      {Oban, Application.fetch_env!(:retro_hex_chat, Oban)},
      RetroHexChat.Bots.Loader
    ]
  end
end
