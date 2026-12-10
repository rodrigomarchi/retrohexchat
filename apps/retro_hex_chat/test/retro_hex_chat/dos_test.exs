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

    # A double click, a tab opened right after the window, a forged loop: all
    # one sitting, so the digest counts people's uses, not their clicks.
    test "a second boot within a minute is the same one: no new record, no new job" do
      ana = insert(:registered_nick, nickname: "ana")
      {:ok, first} = Dos.boot(ana.id)

      assert {:ok, %Boot{id: id}} = Dos.boot(ana.id)
      assert id == first.id
      assert Repo.aggregate(Boot, :count) == 1
      assert [_one] = all_enqueued(worker: DosAnnounceWorker)
    end

    test "a minute later it is a new boot" do
      ana = insert(:registered_nick, nickname: "ana")
      {:ok, first} = Dos.boot(ana.id)
      earlier = DateTime.add(DateTime.utc_now(), -61, :second)
      Repo.update_all(Boot, set: [inserted_at: earlier])

      assert {:ok, %Boot{id: id}} = Dos.boot(ana.id)
      refute id == first.id
      assert Repo.aggregate(Boot, :count) == 2
    end

    test "another person's boot is their own" do
      ana = insert(:registered_nick, nickname: "ana")
      bob = insert(:registered_nick, nickname: "bob")
      {:ok, _} = Dos.boot(ana.id)
      {:ok, _} = Dos.boot(bob.id)

      assert Repo.aggregate(Boot, :count) == 2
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
