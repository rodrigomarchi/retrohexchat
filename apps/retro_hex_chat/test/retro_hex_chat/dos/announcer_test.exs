defmodule RetroHexChat.Dos.AnnouncerTest do
  use RetroHexChat.DataCase, async: false

  import RetroHexChat.Factory

  alias RetroHexChat.Channels.Registry, as: ChannelRegistry
  alias RetroHexChat.Channels.Supervisor, as: ChannelSupervisor
  alias RetroHexChat.Chat.Message
  alias RetroHexChat.Dos
  alias RetroHexChat.Dos.Schema.Boot
  alias RetroHexChat.Jobs.DosAnnounceWorker

  @moduletag :integration

  setup do
    on_exit(fn ->
      case ChannelRegistry.lookup("#dos") do
        {:ok, pid} -> ChannelSupervisor.stop_child(pid)
        {:error, :not_found} -> :ok
      end
    end)

    %{ana: insert(:registered_nick, nickname: "ana")}
  end

  defp lines_in_dos do
    Repo.all(from(m in Message, where: m.channel_name == "#dos", select: m.content))
  end

  defp boot_at(user, at) do
    boot = Repo.insert!(%Boot{user_id: user.id, inserted_at: at})
    perform_job(DosAnnounceWorker, %{"boot_id" => boot.id})
  end

  test "switching the PC on is said in #dos by the room's game bot", %{ana: ana} do
    insert_game_announcer(["#dos"], name: "Pixel", nickname: "Pixel")
    {:ok, boot} = Dos.boot(ana.id)

    assert :ok = perform_job(DosAnnounceWorker, %{"boot_id" => boot.id})
    assert lines_in_dos() == ["ana switched on the DOS PC"]
  end

  test "switching it on again within minutes is not said twice; later it is", %{ana: ana} do
    insert_game_announcer(["#dos"], name: "Pixel", nickname: "Pixel")
    now = DateTime.utc_now()

    assert :ok = boot_at(ana, now)
    assert :ok = boot_at(ana, DateTime.add(now, 60, :second))
    assert length(lines_in_dos()) == 1

    assert :ok = boot_at(ana, DateTime.add(now, 6 * 60, :second))
    assert length(lines_in_dos()) == 2
  end

  test "a room with no game bot hears nothing, and the job is done", %{ana: ana} do
    {:ok, boot} = Dos.boot(ana.id)

    assert :ok = perform_job(DosAnnounceWorker, %{"boot_id" => boot.id})
    assert lines_in_dos() == []
  end

  test "a boot that is gone (its nickname deleted) cancels the job" do
    assert {:cancel, _reason} = perform_job(DosAnnounceWorker, %{"boot_id" => -1})
  end
end
