defmodule RetroHexChat.Channels.MasksGlobTest do
  @moduledoc """
  The nick part of a ban mask is a glob: `*` any run, `?` one character, ASCII
  letters in either case, the whole nickname matched.
  """
  use ExUnit.Case, async: true

  @moduletag :unit

  alias RetroHexChat.Channels.Masks

  test "the cases bans are written with" do
    assert Masks.matches?("Troll*!*@*", "trolling")
    assert Masks.matches?("*bot", "SpamBot")
    assert Masks.matches?("a?c", "ABC")
    assert Masks.matches?("*", "anyone")
    assert Masks.matches?("*a*b*", "xxaxxbxx")
    assert Masks.matches?("n[1]*", "N[1]x")
    refute Masks.matches?("a?c", "ac")
    refute Masks.matches?("bob", "bobby")
    refute Masks.matches?("*bot", "bots")
    refute Masks.matches?("!*@*", "anyone")
    refute Masks.matches?("bob", nil)
  end

  # Every pattern over a small alphabet against every value over it, beside
  # the same rule written as an anchored, case-insensitive pattern.
  test "agrees with the anchored pattern on every short pattern and value" do
    alphabet = ["a", "B", "*", "?", "."]

    values =
      for a <- ["", "a", "b", "A"], b <- ["", "a", "b", "."], c <- ["", "a", "B"], do: a <> b <> c

    patterns =
      for a <- alphabet, b <- ["" | alphabet], c <- ["" | alphabet], do: a <> b <> c

    for pattern <- patterns, value <- Enum.uniq(values) do
      expected =
        pattern
        |> Regex.escape()
        |> String.replace("\\*", ".*")
        |> String.replace("\\?", ".")
        |> then(&Regex.compile!("^#{&1}$", "is"))
        |> Regex.match?(value)

      assert Masks.matches?(pattern, value) == expected,
             "#{inspect(pattern)} against #{inspect(value)}"
    end
  end
end
