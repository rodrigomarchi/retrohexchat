defmodule RetroHexChat.Dos do
  @moduledoc """
  The DOS Prompt: a PC that boots FreeDOS in the browser (the v86 emulator),
  served from the static host beside the arcade games. The server's part is
  small: who may switch it on (registered nicknames), where it lives, and the
  record of each boot, which `#dos` hears about.
  """

  import Ecto.Query, only: [where: 3, order_by: 2, limit: 2]

  alias RetroHexChat.Dos.Schema.Boot
  alias RetroHexChat.Jobs
  alias RetroHexChat.Jobs.DosAnnounceWorker
  alias RetroHexChat.Repo
  alias RetroHexChat.Services.Queries, as: ServiceQueries

  @channel "#dos"

  # A boot this soon after the same person's last one is the same sitting: a
  # double click, a tab opened right after the window.
  @same_sitting_seconds 60

  @doc """
  Record that a registered nickname switched the PC on, and enqueue — in the
  same transaction — the job that says so in `#dos`. Within a minute of that
  person's last boot it is the same one, returned as it is: the digest counts
  uses, not clicks. A nickname deleted meanwhile is `{:error, :not_registered}`.
  """
  @spec boot(integer() | nil) :: {:ok, Boot.t()} | {:error, :not_registered | term()}
  def boot(user_id) do
    if ServiceQueries.registered_id?(user_id),
      do: Repo.transaction(fn -> record_boot(user_id) end),
      else: {:error, :not_registered}
  end

  defp record_boot(user_id) do
    now = DateTime.utc_now()

    case recent_boot(user_id, DateTime.add(now, -@same_sitting_seconds, :second)) do
      %Boot{} = boot -> boot
      nil -> insert_boot(user_id, now)
    end
  end

  defp recent_boot(user_id, since) do
    Boot
    |> where([b], b.user_id == ^user_id and b.inserted_at > ^since)
    |> order_by(desc: :inserted_at)
    |> limit(1)
    |> Repo.one()
  end

  defp insert_boot(user_id, now) do
    changeset =
      %Boot{user_id: user_id, inserted_at: now}
      |> Ecto.Changeset.change()
      |> Ecto.Changeset.foreign_key_constraint(:user_id)

    with {:ok, boot} <- Repo.insert(changeset),
         {:ok, _job} <- Jobs.insert(DosAnnounceWorker.new(%{"boot_id" => boot.id})) do
      boot
    else
      {:error, %Ecto.Changeset{}} -> Repo.rollback(:not_registered)
      {:error, reason} -> Repo.rollback(reason)
    end
  end

  @doc "The PC's page on the static host."
  @spec url() :: String.t()
  def url, do: Application.fetch_env!(:retro_hex_chat, :arcade_base_url) <> "/freedos/index.html"

  @doc "The licences of everything on the PC, beside it on the static host."
  @spec licences_url() :: String.t()
  def licences_url,
    do: Application.fetch_env!(:retro_hex_chat, :arcade_base_url) <> "/licenses/freedos.txt"

  @doc "The source of every program on the PC, beside it on the static host."
  @spec source_url() :: String.t()
  def source_url,
    do: Application.fetch_env!(:retro_hex_chat, :arcade_base_url) <> "/freedos/source/"

  @doc "The channel that hears who switched the PC on."

  @spec channel() :: String.t()
  def channel, do: @channel
end
