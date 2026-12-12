defmodule RetroHexChat.Pcs.Digest do
  @moduledoc """
  Each PC's day in its own channel, said once the morning after: how many
  times it was switched on and by how many people. A boot is announced as it
  happens only once every few minutes per player, so the digest is the line
  that counts all of them. A day nobody switched a PC on says nothing there.
  """

  use Gettext, backend: RetroHexChat.Gettext

  import Ecto.Query

  alias RetroHexChat.Games.Announcer
  alias RetroHexChat.Pcs
  alias RetroHexChat.Pcs.Schema.Boot
  alias RetroHexChat.Repo

  @doc "Say `date`'s digest (UTC) in the channel of every PC switched on that day."
  @spec post(Date.t()) :: {:ok, %{posted: non_neg_integer()}}
  def post(%Date{} = date) do
    since = DateTime.new!(date, ~T[00:00:00], "Etc/UTC")
    until = DateTime.add(since, 1, :day)

    days =
      Repo.all(
        from(b in Boot,
          where: b.inserted_at >= ^since and b.inserted_at < ^until,
          group_by: b.pc,
          select: {b.pc, count(b.id), count(b.user_id, :distinct)}
        )
      )

    posted =
      Enum.count(days, fn {pc, boots, people} ->
        Announcer.say(Pcs.channel(pc), line(pc, %{boots: boots, people: people})) == :ok
      end)

    {:ok, %{posted: posted}}
  end

  @doc "The digest's sentence for `pc`."
  @spec line(Pcs.pc(), %{boots: pos_integer(), people: pos_integer()}) :: String.t()
  def line(:dos, %{boots: boots, people: people}) do
    dngettext(
      "arcade",
      "Yesterday, the DOS PC was switched on once by %{players}.",
      "Yesterday, the DOS PC was switched on %{count} times by %{players}.",
      boots,
      count: boots,
      players: players(people)
    )
  end

  def line(:reactos, %{boots: boots, people: people}) do
    dngettext(
      "arcade",
      "Yesterday, the ReactOS PC was switched on once by %{players}.",
      "Yesterday, the ReactOS PC was switched on %{count} times by %{players}.",
      boots,
      count: boots,
      players: players(people)
    )
  end

  def line(:kolibrios, %{boots: boots, people: people}) do
    dngettext(
      "arcade",
      "Yesterday, the KolibriOS PC was switched on once by %{players}.",
      "Yesterday, the KolibriOS PC was switched on %{count} times by %{players}.",
      boots,
      count: boots,
      players: players(people)
    )
  end

  def line(:riscos, %{boots: boots, people: people}) do
    dngettext(
      "arcade",
      "Yesterday, the RISC OS PC was switched on once by %{players}.",
      "Yesterday, the RISC OS PC was switched on %{count} times by %{players}.",
      boots,
      count: boots,
      players: players(people)
    )
  end

  def line(:atarist, %{boots: boots, people: people}) do
    dngettext(
      "arcade",
      "Yesterday, the Atari ST was switched on once by %{players}.",
      "Yesterday, the Atari ST was switched on %{count} times by %{players}.",
      boots,
      count: boots,
      players: players(people)
    )
  end

  def line(:dsl, %{boots: boots, people: people}) do
    dngettext(
      "arcade",
      "Yesterday, the DSL PC was switched on once by %{players}.",
      "Yesterday, the DSL PC was switched on %{count} times by %{players}.",
      boots,
      count: boots,
      players: players(people)
    )
  end

  def line(:pdp11, %{boots: boots, people: people}) do
    dngettext(
      "arcade",
      "Yesterday, the PDP-11 was switched on once by %{players}.",
      "Yesterday, the PDP-11 was switched on %{count} times by %{players}.",
      boots,
      count: boots,
      players: players(people)
    )
  end

  defp players(people),
    do: dngettext("arcade", "%{count} player", "%{count} players", people, count: people)
end
