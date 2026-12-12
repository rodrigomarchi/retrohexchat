defmodule RetroHexChat.Jobs.PcAnnounceWorker do
  @moduledoc """
  Says in a PC's channel that somebody switched it on. Enqueued in the same
  transaction as the boot (`RetroHexChat.Pcs.boot/2`), so the request that
  switched the PC on never waits for the channel. Reloads the boot: a boot
  that is gone (its nickname deleted) has nothing left to say.
  """

  use Oban.Worker,
    queue: :bots,
    max_attempts: 3,
    tags: ["bots", "pcs"],
    unique: [fields: [:worker, :args], period: 3_600]

  alias RetroHexChat.Jobs.ResultMetadata
  alias RetroHexChat.Observability
  alias RetroHexChat.Pcs.Announcer
  alias RetroHexChat.Pcs.Schema.Boot
  alias RetroHexChat.Repo

  @impl Oban.Worker
  @spec timeout(Oban.Job.t()) :: pos_integer()
  def timeout(_job), do: :timer.seconds(30)

  @impl Oban.Worker
  @spec backoff(Oban.Job.t()) :: pos_integer()
  def backoff(%Oban.Job{attempt: attempt}), do: 15 * attempt

  @impl Oban.Worker
  @spec perform(Oban.Job.t()) :: :ok | {:cancel, String.t()} | {:error, term()}
  def perform(%Oban.Job{args: %{"boot_id" => boot_id}}) do
    Observability.span(
      [:retro_hex_chat, :pcs, :announce],
      %{},
      fn -> announce(boot_id) end,
      &result_metadata/1
    )
  end

  defp announce(boot_id) do
    case Repo.get(Boot, boot_id) do
      nil -> {:cancel, "boot is gone"}
      boot -> Announcer.booted(boot)
    end
  end

  defp result_metadata(:ok), do: %{result: "ok"}
  defp result_metadata({:cancel, _reason}), do: %{result: "cancel"}
  defp result_metadata({:error, reason}), do: ResultMetadata.error(reason)
end
