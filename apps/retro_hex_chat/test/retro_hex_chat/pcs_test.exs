defmodule RetroHexChat.PcsTest do
  use RetroHexChat.DataCase, async: true

  import RetroHexChat.Factory

  alias RetroHexChat.Jobs.PcAnnounceWorker
  alias RetroHexChat.Pcs
  alias RetroHexChat.Pcs.Schema.Boot

  @moduletag :unit

  describe "switching a PC on" do
    test "records the boot and, in the same transaction, the job that announces it" do
      ana = insert(:registered_nick, nickname: "ana")

      assert {:ok, %Boot{id: id, user_id: user_id, pc: :dos}} = Pcs.boot(:dos, ana.id)
      assert user_id == ana.id
      assert Repo.get!(Boot, id)
      assert_enqueued(worker: PcAnnounceWorker, args: %{"boot_id" => id}, queue: :bots)
    end

    test "records which PC was switched on" do
      ana = insert(:registered_nick, nickname: "ana")

      assert {:ok, %Boot{pc: :reactos}} = Pcs.boot(:reactos, ana.id)
    end

    # A double click, a tab opened right after the window, a forged loop: all
    # one sitting, so the digest counts people's uses, not their clicks.
    test "a second boot of the same PC within a minute is the same one: no new record, no new job" do
      ana = insert(:registered_nick, nickname: "ana")
      {:ok, first} = Pcs.boot(:dos, ana.id)

      assert {:ok, %Boot{id: id}} = Pcs.boot(:dos, ana.id)
      assert id == first.id
      assert Repo.aggregate(Boot, :count) == 1
      assert [_one] = all_enqueued(worker: PcAnnounceWorker)
    end

    test "switching the other PC on within that minute is a boot of its own" do
      ana = insert(:registered_nick, nickname: "ana")
      {:ok, dos} = Pcs.boot(:dos, ana.id)

      assert {:ok, %Boot{id: id, pc: :reactos}} = Pcs.boot(:reactos, ana.id)
      refute id == dos.id
      assert Repo.aggregate(Boot, :count) == 2
    end

    test "a minute later it is a new boot" do
      ana = insert(:registered_nick, nickname: "ana")
      {:ok, first} = Pcs.boot(:dos, ana.id)
      earlier = DateTime.add(DateTime.utc_now(), -61, :second)
      Repo.update_all(Boot, set: [inserted_at: earlier])

      assert {:ok, %Boot{id: id}} = Pcs.boot(:dos, ana.id)
      refute id == first.id
      assert Repo.aggregate(Boot, :count) == 2
    end

    test "another person's boot is their own" do
      ana = insert(:registered_nick, nickname: "ana")
      bob = insert(:registered_nick, nickname: "bob")
      {:ok, _} = Pcs.boot(:dos, ana.id)
      {:ok, _} = Pcs.boot(:dos, bob.id)

      assert Repo.aggregate(Boot, :count) == 2
    end

    test "is only for registered nicknames" do
      assert {:error, :not_registered} = Pcs.boot(:dos, nil)
      assert {:error, :not_registered} = Pcs.boot(:reactos, -1)
      refute_enqueued(worker: PcAnnounceWorker)
    end

    test "a deleted nickname takes its boots with it" do
      ana = insert(:registered_nick, nickname: "ana")
      {:ok, boot} = Pcs.boot(:dos, ana.id)

      Repo.delete!(ana)

      refute Repo.get(Boot, boot.id)
    end
  end

  test "the PCs are the DOS Prompt, ReactOS, KolibriOS, RISC OS, the Atari ST, DSL and the PDP-11" do
    assert Pcs.pcs() == [:dos, :reactos, :kolibrios, :riscos, :atarist, :dsl, :pdp11]
  end

  test "each PC lives beside the arcade games on the static host" do
    base = Application.fetch_env!(:retro_hex_chat, :arcade_base_url)

    assert Pcs.url(:dos) == base <> "/freedos/index.html"
    assert Pcs.licences_url(:dos) == base <> "/licenses/freedos.txt"
    assert Pcs.source_url(:dos) == base <> "/freedos/source/"
    assert Pcs.url(:reactos) == base <> "/reactos/index.html"
    assert Pcs.licences_url(:reactos) == base <> "/licenses/reactos.txt"
    assert Pcs.source_url(:reactos) == base <> "/reactos/source/"
    assert Pcs.url(:kolibrios) == base <> "/kolibrios/index.html"
    assert Pcs.licences_url(:kolibrios) == base <> "/licenses/kolibrios.txt"
    assert Pcs.source_url(:kolibrios) == base <> "/kolibrios/source/"
    assert Pcs.url(:riscos) == base <> "/riscos/index.html"
    assert Pcs.licences_url(:riscos) == base <> "/licenses/riscos.txt"
    assert Pcs.url(:atarist) == base <> "/atarist/index.html"
    assert Pcs.url(:dsl) == base <> "/dsl/index.html"
    assert Pcs.url(:pdp11) == base <> "/pdp11/index.html"
  end

  test "each PC has its own channel" do
    assert Pcs.channel(:dos) == "#dos"
    assert Pcs.channel(:reactos) == "#reactos"
    assert Pcs.channel(:kolibrios) == "#kolibrios"
    assert Pcs.channel(:riscos) == "#riscos"
    assert Pcs.channel(:atarist) == "#atarist"
    assert Pcs.channel(:dsl) == "#dsl"
    assert Pcs.channel(:pdp11) == "#pdp11"
  end
end
