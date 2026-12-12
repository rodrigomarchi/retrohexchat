defmodule RetroHexChat.Pcs.DigestTest do
  use RetroHexChat.DataCase, async: false

  import RetroHexChat.Factory

  alias RetroHexChat.Channels.Registry, as: ChannelRegistry
  alias RetroHexChat.Channels.Supervisor, as: ChannelSupervisor
  alias RetroHexChat.Chat.Message
  alias RetroHexChat.Pcs.Digest
  alias RetroHexChat.Pcs.Schema.Boot

  @moduletag :integration

  @day ~D[2026-12-09]

  setup do
    on_exit(fn ->
      for channel <- ["#dos", "#reactos", "#kolibrios", "#riscos", "#atarist", "#dsl", "#pdp11"] do
        case ChannelRegistry.lookup(channel) do
          {:ok, pid} -> ChannelSupervisor.stop_child(pid)
          {:error, :not_found} -> :ok
        end
      end
    end)

    insert_game_announcer(
      ["#dos", "#reactos", "#kolibrios", "#riscos", "#atarist", "#dsl", "#pdp11"],
      name: "Pixel",
      nickname: "Pixel"
    )

    %{
      ana: insert(:registered_nick, nickname: "ana"),
      beto: insert(:registered_nick, nickname: "beto")
    }
  end

  defp booted(user, time, pc \\ :dos),
    do:
      Repo.insert!(%Boot{
        user_id: user.id,
        pc: pc,
        inserted_at: at(DateTime.new!(@day, time, "Etc/UTC"))
      })

  defp at(datetime), do: %{datetime | microsecond: {0, 6}}

  defp lines(channel \\ "#dos"),
    do: Repo.all(from(m in Message, where: m.channel_name == ^channel, select: m.content))

  test "says how many times the PC was switched on that day, and by how many people", %{
    ana: ana,
    beto: beto
  } do
    booted(ana, ~T[09:00:00])
    booted(ana, ~T[13:00:00])
    booted(beto, ~T[23:59:00])
    Repo.insert!(%Boot{user_id: beto.id, pc: :dos, inserted_at: ~U[2026-12-10 00:00:01.000000Z]})

    assert {:ok, %{posted: 1}} = Digest.post(@day)
    assert lines() == ["Yesterday, the DOS PC was switched on 3 times by 2 players."]
  end

  test "says it in the singular when it was once, by one person", %{ana: ana} do
    booted(ana, ~T[10:00:00])

    assert {:ok, %{posted: 1}} = Digest.post(@day)
    assert lines() == ["Yesterday, the DOS PC was switched on once by 1 player."]
  end

  test "the daily digest job says the DOS PC's day too, and counts it", %{ana: ana} do
    booted(ana, ~T[10:00:00])

    assert {:ok, %{posted: posted}} =
             perform_job(RetroHexChat.Jobs.GameDigestWorker, %{"date" => Date.to_iso8601(@day)})

    assert posted >= 1
    assert lines() == ["Yesterday, the DOS PC was switched on once by 1 player."]
  end

  test "each PC's day is said in its own channel, counting only its own boots", %{
    ana: ana,
    beto: beto
  } do
    booted(ana, ~T[09:00:00], :dos)
    booted(ana, ~T[10:00:00], :reactos)
    booted(beto, ~T[11:00:00], :reactos)
    booted(beto, ~T[12:00:00], :kolibrios)
    booted(ana, ~T[13:00:00], :riscos)
    booted(beto, ~T[14:00:00], :atarist)
    booted(ana, ~T[15:00:00], :dsl)
    booted(beto, ~T[16:00:00], :pdp11)

    assert {:ok, %{posted: 7}} = Digest.post(@day)
    assert lines("#dos") == ["Yesterday, the DOS PC was switched on once by 1 player."]

    assert lines("#reactos") == [
             "Yesterday, the ReactOS PC was switched on 2 times by 2 players."
           ]

    assert lines("#kolibrios") == [
             "Yesterday, the KolibriOS PC was switched on once by 1 player."
           ]

    assert lines("#riscos") == ["Yesterday, the RISC OS PC was switched on once by 1 player."]
    assert lines("#atarist") == ["Yesterday, the Atari ST was switched on once by 1 player."]
    assert lines("#dsl") == ["Yesterday, the DSL PC was switched on once by 1 player."]
    assert lines("#pdp11") == ["Yesterday, the PDP-11 was switched on once by 1 player."]
  end

  test "a day nobody switched it on says nothing" do
    assert {:ok, %{posted: 0}} = Digest.post(@day)
    assert lines() == []
  end
end
