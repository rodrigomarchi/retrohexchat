defmodule RetroHexChatWeb.Components.UI.ClassMergeTest do
  use ExUnit.Case, async: true

  @moduletag :unit

  alias RetroHexChatWeb.Components.UI.ClassMerge

  @inputs [
    "p-2 p-4",
    ["chat-nicklist-section", "chat-nicklist-section--guest", nil],
    ["rh-nick-flag", "h-3 w-3", ["text-muted-foreground", nil]],
    ["px-2 py-1", "p-3"],
    ["bg-surface text-sm", "text-lg bg-accent"],
    "",
    nil
  ]

  test "merges exactly as TwMerge does" do
    for input <- @inputs do
      assert ClassMerge.merge(input) == TwMerge.merge(input), inspect(input)
    end
  end

  test "the later class wins a conflict" do
    assert ClassMerge.merge(["p-2", "p-4"]) == "p-4"
  end

  # The configuration is the expensive part; it is built once and every later
  # call reads that same term.
  test "builds the configuration once" do
    first = ClassMerge.config()

    assert :erts_debug.same(first, ClassMerge.config())
    assert first == TwMerge.Config.config()
  end
end
