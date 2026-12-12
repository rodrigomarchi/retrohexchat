defmodule RetroHexChat.Commands.Handlers.DslTest do
  @moduledoc "/dsl opens the DSL PC window, the way its menu entry does."
  use ExUnit.Case, async: true

  @moduletag :unit

  alias RetroHexChat.Commands.Handlers.Dsl
  alias RetroHexChat.Commands.Registry

  test "/dsl is a known command, handled by its own module" do
    assert Registry.lookup("dsl") == {:ok, Dsl}
    assert Registry.get_syntax("dsl")
  end

  test "it asks the desktop to open the window, whatever follows it" do
    assert Dsl.execute([], %{}) == {:ok, :ui_action, :open_dsl, %{}}
    assert Dsl.execute(["now"], %{}) == {:ok, :ui_action, :open_dsl, %{}}
  end
end
