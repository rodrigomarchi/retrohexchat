defmodule RetroHexChat.Pcs.Announcer do
  @moduledoc """
  Says in a PC's channel (`#dos`, `#reactos`,
  `#kolibrios`, `#riscos`, `#atarist`, `#dsl`, `#pdp11`) that somebody switched it on, as
  the room's bot with the `game` capability — the voice and the rule of the
  games' announcements: a room with no such bot hears nothing, and a player
  switching the same PC on again within a few minutes is said once.
  """

  use Gettext, backend: RetroHexChat.Gettext

  import Ecto.Query

  alias RetroHexChat.Games.Announcer, as: GamesAnnouncer
  alias RetroHexChat.Pcs
  alias RetroHexChat.Pcs.Schema.Boot
  alias RetroHexChat.Repo
  alias RetroHexChat.Services.RegisteredNick

  @doc """
  Announce `boot` unless another boot of the same PC by the same nickname was
  announced within the games' interval before it, and remember that it was.
  `:ok` also when the room has no game bot (there is nobody to say it).
  """
  @spec booted(Boot.t()) :: :ok | {:error, term()}
  def booted(%Boot{} = boot) do
    with %RegisteredNick{nickname: nickname} <- Repo.get(RegisteredNick, boot.user_id),
         false <- announced_just_before?(boot) do
      case GamesAnnouncer.say(Pcs.channel(boot.pc), line(boot.pc, nickname)) do
        :ok -> mark_announced(boot)
        {:error, :no_announcer} -> :ok
        {:error, reason} -> {:error, reason}
      end
    else
      _nothing_to_say -> :ok
    end
  end

  @doc "The sentence a boot of `pc` is announced with."
  @spec line(Pcs.pc(), String.t()) :: String.t()
  def line(:dos, nickname),
    do: dgettext("arcade", "%{nickname} switched on the DOS PC", nickname: nickname)

  def line(:reactos, nickname),
    do: dgettext("arcade", "%{nickname} switched on the ReactOS PC", nickname: nickname)

  def line(:kolibrios, nickname),
    do: dgettext("arcade", "%{nickname} switched on the KolibriOS PC", nickname: nickname)

  def line(:riscos, nickname),
    do: dgettext("arcade", "%{nickname} switched on the RISC OS PC", nickname: nickname)

  def line(:atarist, nickname),
    do: dgettext("arcade", "%{nickname} switched on the Atari ST", nickname: nickname)

  def line(:dsl, nickname),
    do: dgettext("arcade", "%{nickname} switched on the DSL PC", nickname: nickname)

  def line(:pdp11, nickname),
    do: dgettext("arcade", "%{nickname} switched on the PDP-11", nickname: nickname)

  defp announced_just_before?(boot) do
    since = DateTime.add(boot.inserted_at, -GamesAnnouncer.interval_ms(), :millisecond)

    Repo.exists?(
      from(b in Boot,
        where:
          b.pc == ^boot.pc and b.user_id == ^boot.user_id and b.id != ^boot.id and
            b.announced_at >= ^since
      )
    )
  end

  defp mark_announced(boot) do
    Repo.update_all(from(b in Boot, where: b.id == ^boot.id),
      set: [announced_at: boot.inserted_at]
    )

    :ok
  end
end
