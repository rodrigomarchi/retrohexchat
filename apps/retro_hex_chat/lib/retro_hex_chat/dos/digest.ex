defmodule RetroHexChat.Dos.Digest do
  @moduledoc """
  The DOS PC's day in `#dos`, said once the morning after: how many times it
  was switched on and by how many people. A boot is announced as it happens
  only once every few minutes per player, so the digest is the line that
  counts all of them. A day nobody switched it on says nothing.
  """

  use Gettext, backend: RetroHexChat.Gettext

  import Ecto.Query

  alias RetroHexChat.Dos
  alias RetroHexChat.Dos.Schema.Boot
  alias RetroHexChat.Games.Announcer
  alias RetroHexChat.Repo

  @doc "Say `date`'s digest (UTC) in `#dos` if the PC was switched on that day."
  @spec post(Date.t()) :: {:ok, %{posted: non_neg_integer()}}
  def post(%Date{} = date) do
    since = DateTime.new!(date, ~T[00:00:00], "Etc/UTC")
    until = DateTime.add(since, 1, :day)

    {boots, people} =
      Repo.one(
        from(b in Boot,
          where: b.inserted_at >= ^since and b.inserted_at < ^until,
          select: {count(b.id), count(b.user_id, :distinct)}
        )
      )

    posted =
      if boots > 0 and Announcer.say(Dos.channel(), line(%{boots: boots, people: people})) == :ok,
        do: 1,
        else: 0

    {:ok, %{posted: posted}}
  end

  @doc "The digest's sentence."
  @spec line(%{boots: pos_integer(), people: pos_integer()}) :: String.t()
  def line(%{boots: boots, people: people}) do
    dngettext(
      "arcade",
      "Yesterday, the DOS PC was switched on once by %{players}.",
      "Yesterday, the DOS PC was switched on %{count} times by %{players}.",
      boots,
      count: boots,
      players: dngettext("arcade", "%{count} player", "%{count} players", people, count: people)
    )
  end
end
