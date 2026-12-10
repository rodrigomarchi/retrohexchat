defmodule RetroHexChat.DosTest do
  use RetroHexChat.DataCase, async: true

  import RetroHexChat.Factory

  alias RetroHexChat.Dos
  alias RetroHexChat.Dos.Schema.Boot
  alias RetroHexChat.Jobs.DosAnnounceWorker

  @moduletag :unit

  describe "switching the PC on" do
    test "records the boot and, in the same transaction, the job that announces it" do
      ana = insert(:registered_nick, nickname: "ana")

      assert {:ok, %Boot{id: id, user_id: user_id}} = Dos.boot(ana.id)
      assert user_id == ana.id
      assert Repo.get!(Boot, id)
      assert_enqueued(worker: DosAnnounceWorker, args: %{"boot_id" => id}, queue: :bots)
    end

    test "is only for registered nicknames" do
      assert {:error, :not_registered} = Dos.boot(nil)
      assert {:error, :not_registered} = Dos.boot(-1)
      refute_enqueued(worker: DosAnnounceWorker)
    end

    test "a deleted nickname takes its boots with it" do
      ana = insert(:registered_nick, nickname: "ana")
      {:ok, boot} = Dos.boot(ana.id)

      Repo.delete!(ana)

      refute Repo.get(Boot, boot.id)
    end
  end

  test "the PC lives beside the arcade games on the static host" do
    base = Application.fetch_env!(:retro_hex_chat, :arcade_base_url)

    assert Dos.url() == base <> "/freedos/index.html"
  end

  test "its channel is #dos" do
    assert Dos.channel() == "#dos"
  end
end
