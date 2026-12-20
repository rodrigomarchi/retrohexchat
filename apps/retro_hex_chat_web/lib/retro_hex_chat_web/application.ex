defmodule RetroHexChatWeb.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  alias RetroHexChatWeb.Components.UI.ClassMerge

  @impl true
  def start(_type, _args) do
    RetroHexChatWeb.OpenTelemetry.setup()

    # Built before the first page is drawn: every component merges its classes
    # with it, and the first screens would otherwise build it at once.
    ClassMerge.config()

    children =
      [
        RetroHexChatWeb.PromEx,
        RetroHexChatWeb.Telemetry,
        # Tailwind class merging cache (used by UI primitive components)
        TwMerge.Cache,
        # Lines drawn once for every screen that shows them
        RetroHexChatWeb.RenderedContent,
        # Start to serve requests, typically the last entry
        RetroHexChatWeb.Endpoint
      ] ++ warm_caches()

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: RetroHexChatWeb.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Work that would otherwise fall on the first request after a deploy, done
  # in the background once the endpoint is up. Off where nothing is crawled.
  defp warm_caches do
    if Application.get_env(:retro_hex_chat_web, :warm_caches_on_boot, false),
      do: [
        Supervisor.child_spec({Task, &RetroHexChatWeb.SitemapController.warm/0},
          id: :warm_sitemaps
        )
      ],
      else: []
  end

  # Runs before any application of the node stops, so the dashboard history
  # handlers go while the registry they depend on still exists.
  @impl true
  def prep_stop(state) do
    RetroHexChatWeb.DashboardHistory.detach_handlers()
    state
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    RetroHexChatWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
