defmodule RetroHexChat.Services.SettingsCache do
  @moduledoc """
  The server's settings as last read or written, kept where every reader can
  read them without the database.

  The server's name and its welcome are read for every visitor who arrives,
  several times each, and they change only when an admin changes them. Every
  write goes through `Services.Queries.upsert_setting/3`, which puts the new
  value here as it writes the row, so a reader never sees a value older than
  the last write. Without the table — the application not started, as in a
  script — every read goes to the database.
  """

  use GenServer

  @table :server_settings_cache

  @spec start_link(keyword()) :: GenServer.on_start()
  def start_link(opts \\ []), do: GenServer.start_link(__MODULE__, opts, name: __MODULE__)

  @doc "The value of `key`, read from the database by `load` the first time."
  @spec fetch(String.t(), (-> String.t() | nil)) :: String.t() | nil
  def fetch(key, load) do
    case :ets.lookup(@table, key) do
      [{^key, value}] ->
        value

      [] ->
        value = load.()
        :ets.insert(@table, {key, value})
        value
    end
  rescue
    # No table: the application is not running — a script or a release
    # command reading a setting. The database answers directly.
    ArgumentError -> load.()
  end

  @doc "Keeps `value` as `key`'s, as it is written."
  @spec put(String.t(), String.t() | nil) :: :ok
  def put(key, value) do
    :ets.insert(@table, {key, value})
    :ok
  rescue
    # No table, nothing kept to bring up to date.
    ArgumentError -> :ok
  end

  @doc "Forgets every value — for a database rolled back underneath it, as each test's is."
  @spec clear() :: :ok
  def clear do
    :ets.delete_all_objects(@table)
    :ok
  rescue
    ArgumentError -> :ok
  end

  @impl true
  def init(_opts) do
    :ets.new(@table, [:named_table, :public, :set, read_concurrency: true])
    {:ok, %{}}
  end
end
