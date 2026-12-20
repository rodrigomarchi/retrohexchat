defmodule RetroHexChat.ShareLinks.MemoTest do
  @moduledoc """
  A card is described once per event, for every reader of that event.
  """
  use ExUnit.Case, async: true

  @moduletag :unit

  alias RetroHexChat.ShareLinks.Memo

  defp counting do
    test = self()

    fn slugs ->
      send(test, {:described, Enum.sort(slugs)})
      Map.new(slugs, &{&1, %{slug: &1}})
    end
  end

  test "the first reader of an event describes, the others read" do
    key = make_ref()

    assert %{"aaa" => _, "bbb" => _} = Memo.fetch(["aaa", "bbb"], key, counting())
    assert_received {:described, ["aaa", "bbb"]}

    assert %{"aaa" => _, "bbb" => _} = Memo.fetch(["aaa", "bbb"], key, counting())
    refute_received {:described, _}
  end

  test "only the cards not yet described for the event are described" do
    key = make_ref()
    Memo.fetch(["aaa"], key, counting())
    assert_received {:described, ["aaa"]}

    Memo.fetch(["aaa", "ccc"], key, counting())
    assert_received {:described, ["ccc"]}
  end

  test "another event is described anew" do
    Memo.fetch(["aaa"], make_ref(), counting())
    Memo.fetch(["aaa"], make_ref(), counting())

    assert_received {:described, ["aaa"]}
    assert_received {:described, ["aaa"]}
  end

  # A description that fails inside the memo must not fail the reader: it is
  # described where it was asked.
  test "a description that fails in the memo is made by the reader" do
    memo = Process.whereis(Memo)
    test = self()

    describe = fn slugs ->
      if self() == memo, do: raise("no database here")
      send(test, {:described_by, self()})
      Map.new(slugs, &{&1, %{slug: &1}})
    end

    assert %{"zzz" => %{slug: "zzz"}} = Memo.fetch(["zzz"], make_ref(), describe)
    assert_received {:described_by, ^test}
  end
end
