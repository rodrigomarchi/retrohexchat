defmodule RetroHexChat.DataCase do
  @moduledoc """
  This module defines the setup for tests requiring
  access to the application's data layer.

  You may define functions here to be used as helpers in
  your tests.

  Finally, if the test case interacts with the database,
  we enable the SQL sandbox, so changes done to the database
  are reverted at the end of every test. If you are using
  PostgreSQL, you can even run database tests asynchronously
  by setting `use RetroHexChat.DataCase, async: true`, although
  this option is not recommended for other databases.
  """

  use ExUnit.CaseTemplate

  alias Ecto.Adapters.SQL.Sandbox
  alias RetroHexChat.Channels.Server, as: ChannelServer
  alias RetroHexChat.Channels.Supervisor, as: ChannelSupervisor
  alias RetroHexChat.Scraper.Cache, as: ScraperCache
  alias RetroHexChat.Services.SettingsCache

  using do
    quote do
      alias RetroHexChat.Repo

      use Oban.Testing, repo: RetroHexChat.Repo

      import Ecto
      import Ecto.Changeset
      import Ecto.Query
      import RetroHexChat.DataCase
    end
  end

  setup tags do
    RetroHexChat.DataCase.setup_sandbox(tags)
    :ok
  end

  @doc """
  Sets up the sandbox based on the test tags.
  """
  def setup_sandbox(tags) do
    pid = Sandbox.start_owner!(RetroHexChat.Repo, shared: not tags[:async])

    # ETS caches derived from sandboxed tables do not roll back with them. Left
    # alone, a scrape one test recorded as failed is still cached when the next
    # test starts, and that test silently gets the previous test's answer instead
    # of reaching its own stub.
    ScraperCache.clear()
    SettingsCache.clear()

    on_exit(fn ->
      ScraperCache.clear()
      SettingsCache.clear()
      Sandbox.stop_owner(pid)
    end)
  end

  @doc """
  Puts the default channel back as it was when the test ends: the value it
  had, or no value at all. Umbrella tests share one VM, so a `nil` written
  back for a key that was unset leaves every later test — the web app's
  too — with no default channel, and every visitor page fails to mount.
  """
  @spec restore_default_channel_on_exit() :: :ok
  def restore_default_channel_on_exit do
    previous = Application.fetch_env(:retro_hex_chat, :default_channel)

    on_exit(fn ->
      case previous do
        {:ok, channel} -> Application.put_env(:retro_hex_chat, :default_channel, channel)
        :error -> Application.delete_env(:retro_hex_chat, :default_channel)
      end
    end)
  end

  @doc """
  Keeps the default channel's room up for the test. In tests `#lobby` is an
  unregistered room, which stops when its last visitor leaves — and another
  test's visitor can leave between a page finding it alive and joining it, so
  the mount crashes on a process that is gone. A member of its own holds it.
  """
  @spec keep_lobby_open() :: :ok
  def keep_lobby_open do
    {:ok, _pid} = ChannelSupervisor.ensure_started("#lobby")
    keeper = "Keeper#{System.unique_integer([:positive]) |> rem(100_000)}"
    {:ok, _} = ChannelServer.join("#lobby", keeper)
    on_exit(fn -> ChannelServer.part("#lobby", keeper) end)
  end

  @doc """
  A helper that transforms changeset errors into a map of messages.

      assert {:error, changeset} = Accounts.create_user(%{password: "short"})
      assert "password is too short" in errors_on(changeset).password
      assert %{password: ["password is too short"]} = errors_on(changeset)

  """
  def errors_on(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {message, opts} ->
      Regex.replace(~r"%{(\w+)}", message, fn _, key ->
        opts |> Keyword.get(String.to_existing_atom(key), key) |> to_string()
      end)
    end)
  end
end
