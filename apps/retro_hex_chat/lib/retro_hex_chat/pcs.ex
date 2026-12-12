defmodule RetroHexChat.Pcs do
  @moduledoc """
  The desktop's PCs: emulated computers that boot a whole operating system in
  the browser (the v86 emulator), served from the static host beside the
  arcade games — the DOS Prompt (FreeDOS), ReactOS,
  KolibriOS, RISC OS, the Atari ST, Damn Small Linux and the PDP-11. The server's part is
  small: who may switch one on (registered nicknames), where each lives, and
  the record of each boot, which the PC's own channel hears about.
  """

  import Ecto.Query, only: [where: 3, order_by: 2, limit: 2]

  alias RetroHexChat.Jobs
  alias RetroHexChat.Jobs.PcAnnounceWorker
  alias RetroHexChat.Pcs.Schema.Boot
  alias RetroHexChat.Repo
  alias RetroHexChat.Services.Queries, as: ServiceQueries

  @type pc :: :dos | :reactos | :kolibrios | :riscos | :atarist | :dsl | :pdp11

  # Each PC: its folder on the static host (also its licence file's name) and
  # the channel that hears who switched it on.
  @pcs [
    dos: %{dir: "freedos", channel: "#dos"},
    reactos: %{dir: "reactos", channel: "#reactos"},
    kolibrios: %{dir: "kolibrios", channel: "#kolibrios"},
    riscos: %{dir: "riscos", channel: "#riscos"},
    atarist: %{dir: "atarist", channel: "#atarist"},
    dsl: %{dir: "dsl", channel: "#dsl"},
    pdp11: %{dir: "pdp11", channel: "#pdp11"}
  ]
  @pc_names Keyword.keys(@pcs)

  # A boot this soon after the same person's last one of the same PC is the
  # same sitting: a double click, a tab opened right after the window.
  @same_sitting_seconds 60

  @doc "Every PC, in the order they are listed."
  @spec pcs() :: [pc()]
  def pcs, do: @pc_names

  @doc """
  Record that a registered nickname switched `pc` on, and enqueue — in the
  same transaction — the job that says so in the PC's channel. Within a minute
  of that person's last boot of the same PC it is the same one, returned as it
  is: the digest counts uses, not clicks. A nickname deleted meanwhile is
  `{:error, :not_registered}`.
  """
  @spec boot(pc(), integer() | nil) :: {:ok, Boot.t()} | {:error, :not_registered | term()}
  def boot(pc, user_id) when pc in @pc_names do
    if ServiceQueries.registered_id?(user_id),
      do: Repo.transaction(fn -> record_boot(pc, user_id) end),
      else: {:error, :not_registered}
  end

  defp record_boot(pc, user_id) do
    now = DateTime.utc_now()

    case recent_boot(pc, user_id, DateTime.add(now, -@same_sitting_seconds, :second)) do
      %Boot{} = boot -> boot
      nil -> insert_boot(pc, user_id, now)
    end
  end

  defp recent_boot(pc, user_id, since) do
    Boot
    |> where([b], b.pc == ^pc and b.user_id == ^user_id and b.inserted_at > ^since)
    |> order_by(desc: :inserted_at)
    |> limit(1)
    |> Repo.one()
  end

  defp insert_boot(pc, user_id, now) do
    changeset =
      %Boot{pc: pc, user_id: user_id, inserted_at: now}
      |> Ecto.Changeset.change()
      |> Ecto.Changeset.foreign_key_constraint(:user_id)

    with {:ok, boot} <- Repo.insert(changeset),
         {:ok, _job} <- Jobs.insert(PcAnnounceWorker.new(%{"boot_id" => boot.id})) do
      boot
    else
      {:error, %Ecto.Changeset{}} -> Repo.rollback(:not_registered)
      {:error, reason} -> Repo.rollback(reason)
    end
  end

  @doc "The PC's page on the static host."
  @spec url(pc()) :: String.t()
  def url(pc), do: base() <> "/#{dir(pc)}/index.html"

  @doc "The licences of everything on the PC, beside it on the static host."
  @spec licences_url(pc()) :: String.t()
  def licences_url(pc), do: base() <> "/licenses/#{dir(pc)}.txt"

  @doc "The source of every program on the PC, beside it on the static host."
  @spec source_url(pc()) :: String.t()
  def source_url(pc), do: base() <> "/#{dir(pc)}/source/"

  @doc "The channel that hears who switched the PC on."
  @spec channel(pc()) :: String.t()
  def channel(pc), do: Keyword.fetch!(@pcs, pc).channel

  defp dir(pc), do: Keyword.fetch!(@pcs, pc).dir

  defp base, do: Application.fetch_env!(:retro_hex_chat, :arcade_base_url)
end
