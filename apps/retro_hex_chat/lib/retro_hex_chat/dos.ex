defmodule RetroHexChat.Dos do
  @moduledoc """
  The DOS Prompt: a PC that boots FreeDOS in the browser (the v86 emulator),
  served from the static host beside the arcade games. The server's part is
  small: who may switch it on (registered nicknames), where it lives, and the
  record of each boot, which `#dos` hears about.
  """

  alias RetroHexChat.Dos.Schema.Boot
  alias RetroHexChat.Jobs
  alias RetroHexChat.Jobs.DosAnnounceWorker
  alias RetroHexChat.Repo
  alias RetroHexChat.Services.Queries, as: ServiceQueries

  @channel "#dos"

  @doc """
  Record that a registered nickname switched the PC on, and enqueue — in the
  same transaction — the job that says so in `#dos`.
  """
  @spec boot(integer() | nil) :: {:ok, Boot.t()} | {:error, :not_registered | term()}
  def boot(user_id) do
    if ServiceQueries.registered_id?(user_id),
      do: Repo.transaction(fn -> record_boot(user_id) end),
      else: {:error, :not_registered}
  end

  defp record_boot(user_id) do
    boot = Repo.insert!(%Boot{user_id: user_id, inserted_at: DateTime.utc_now()})

    case Jobs.insert(DosAnnounceWorker.new(%{"boot_id" => boot.id})) do
      {:ok, _job} -> boot
      {:error, reason} -> Repo.rollback(reason)
    end
  end

  @doc "The PC's page on the static host."
  @spec url() :: String.t()
  def url, do: Application.fetch_env!(:retro_hex_chat, :arcade_base_url) <> "/freedos/index.html"

  @doc "The channel that hears who switched the PC on."
  @spec channel() :: String.t()
  def channel, do: @channel
end
