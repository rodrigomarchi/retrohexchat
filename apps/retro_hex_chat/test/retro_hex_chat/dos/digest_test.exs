defmodule RetroHexChat.Dos.DigestTest do
  use RetroHexChat.DataCase, async: false

  import RetroHexChat.Factory

  alias RetroHexChat.Channels.Registry, as: ChannelRegistry
  alias RetroHexChat.Channels.Supervisor, as: ChannelSupervisor
  alias RetroHexChat.Chat.Message
  alias RetroHexChat.Dos.Digest
  alias RetroHexChat.Dos.Schema.Boot

  @moduletag :integration

  @day ~D[2026-12-09]

  setup do
    on_exit(fn ->
      case ChannelRegistry.lookup("#dos") do
        {:ok, pid} -> ChannelSupervisor.stop_child(pid)
        {:error, :not_found} -> :ok
      end
    end)

    insert_game_announcer(["#dos"], name: "Pixel", nickname: "Pixel")

    %{
      ana: insert(:registered_nick, nickname: "ana"),
      beto: insert(:registered_nick, nickname: "beto")
    }
  end

  defp booted(user, time),
    do:
      Repo.insert!(%Boot{user_id: user.id, inserted_at: at(DateTime.new!(@day, time, "Etc/UTC"))})

  defp at(datetime), do: %{datetime | microsecond: {0, 6}}

  defp lines, do: Repo.all(from(m in Message, where: m.channel_name == "#dos", select: m.content))

  test "says how many times the PC was switched on that day, and by how many people", %{
    ana: ana,
    beto: beto
  } do
    booted(ana, ~T[09:00:00])
    booted(ana, ~T[13:00:00])
    booted(beto, ~T[23:59:00])
    Repo.insert!(%Boot{user_id: beto.id, inserted_at: ~U[2026-12-10 00:00:01.000000Z]})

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

  test "a day nobody switched it on says nothing" do
    assert {:ok, %{posted: 0}} = Digest.post(@day)
    assert lines() == []
  end
end
