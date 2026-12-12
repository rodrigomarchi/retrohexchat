defmodule RetroHexChat.Pcs.AnnouncerTest do
  use RetroHexChat.DataCase, async: false

  import RetroHexChat.Factory

  alias RetroHexChat.Channels.Registry, as: ChannelRegistry
  alias RetroHexChat.Channels.Supervisor, as: ChannelSupervisor
  alias RetroHexChat.Chat.Message
  alias RetroHexChat.Jobs.PcAnnounceWorker
  alias RetroHexChat.Pcs
  alias RetroHexChat.Pcs.Schema.Boot

  @moduletag :integration

  setup do
    on_exit(fn ->
      for channel <- ["#dos", "#reactos", "#kolibrios", "#riscos", "#atarist", "#dsl", "#pdp11"] do
        case ChannelRegistry.lookup(channel) do
          {:ok, pid} -> ChannelSupervisor.stop_child(pid)
          {:error, :not_found} -> :ok
        end
      end
    end)

    %{ana: insert(:registered_nick, nickname: "ana")}
  end

  defp lines_in(channel) do
    Repo.all(from(m in Message, where: m.channel_name == ^channel, select: m.content))
  end

  defp lines_in_dos, do: lines_in("#dos")

  defp boot_at(user, at, pc \\ :dos) do
    boot = Repo.insert!(%Boot{user_id: user.id, pc: pc, inserted_at: at})
    perform_job(PcAnnounceWorker, %{"boot_id" => boot.id})
  end

  test "switching the PC on is said in #dos by the room's game bot", %{ana: ana} do
    insert_game_announcer(["#dos"], name: "Pixel", nickname: "Pixel")
    {:ok, boot} = Pcs.boot(:dos, ana.id)

    assert :ok = perform_job(PcAnnounceWorker, %{"boot_id" => boot.id})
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

  test "switching ReactOS on is said in #reactos, not in #dos", %{ana: ana} do
    insert_game_announcer(["#dos", "#reactos"], name: "Pixel", nickname: "Pixel")
    {:ok, boot} = Pcs.boot(:reactos, ana.id)

    assert :ok = perform_job(PcAnnounceWorker, %{"boot_id" => boot.id})
    assert lines_in("#reactos") == ["ana switched on the ReactOS PC"]
    assert lines_in_dos() == []
  end

  test "switching KolibriOS on is said in #kolibrios", %{ana: ana} do
    insert_game_announcer(["#dos", "#kolibrios"], name: "Pixel", nickname: "Pixel")
    {:ok, boot} = Pcs.boot(:kolibrios, ana.id)

    assert :ok = perform_job(PcAnnounceWorker, %{"boot_id" => boot.id})
    assert lines_in("#kolibrios") == ["ana switched on the KolibriOS PC"]
    assert lines_in_dos() == []
  end

  test "switching RISC OS on is said in #riscos", %{ana: ana} do
    insert_game_announcer(["#dos", "#riscos"], name: "Pixel", nickname: "Pixel")
    {:ok, boot} = Pcs.boot(:riscos, ana.id)

    assert :ok = perform_job(PcAnnounceWorker, %{"boot_id" => boot.id})
    assert lines_in("#riscos") == ["ana switched on the RISC OS PC"]
    assert lines_in_dos() == []
  end

  test "switching the Atari ST on is said in #atarist", %{ana: ana} do
    insert_game_announcer(["#dos", "#atarist"], name: "Pixel", nickname: "Pixel")
    {:ok, boot} = Pcs.boot(:atarist, ana.id)

    assert :ok = perform_job(PcAnnounceWorker, %{"boot_id" => boot.id})
    assert lines_in("#atarist") == ["ana switched on the Atari ST"]
    assert lines_in_dos() == []
  end

  test "switching the DSL PC on is said in #dsl", %{ana: ana} do
    insert_game_announcer(["#dos", "#dsl"], name: "Pixel", nickname: "Pixel")
    {:ok, boot} = Pcs.boot(:dsl, ana.id)

    assert :ok = perform_job(PcAnnounceWorker, %{"boot_id" => boot.id})
    assert lines_in("#dsl") == ["ana switched on the DSL PC"]
    assert lines_in_dos() == []
  end

  test "switching the PDP-11 on is said in #pdp11", %{ana: ana} do
    insert_game_announcer(["#dos", "#pdp11"], name: "Pixel", nickname: "Pixel")
    {:ok, boot} = Pcs.boot(:pdp11, ana.id)

    assert :ok = perform_job(PcAnnounceWorker, %{"boot_id" => boot.id})
    assert lines_in("#pdp11") == ["ana switched on the PDP-11"]
    assert lines_in_dos() == []
  end

  test "the not-twice rule is per PC: DOS then ReactOS are both said", %{ana: ana} do
    insert_game_announcer(["#dos", "#reactos"], name: "Pixel", nickname: "Pixel")
    now = DateTime.utc_now()

    assert :ok = boot_at(ana, now, :dos)
    assert :ok = boot_at(ana, DateTime.add(now, 60, :second), :reactos)
    assert length(lines_in_dos()) == 1
    assert length(lines_in("#reactos")) == 1
  end

  test "a room with no game bot hears nothing, and the job is done", %{ana: ana} do
    {:ok, boot} = Pcs.boot(:dos, ana.id)

    assert :ok = perform_job(PcAnnounceWorker, %{"boot_id" => boot.id})
    assert lines_in_dos() == []
  end

  test "a boot that is gone (its nickname deleted) cancels the job" do
    assert {:cancel, _reason} = perform_job(PcAnnounceWorker, %{"boot_id" => -1})
  end
end
