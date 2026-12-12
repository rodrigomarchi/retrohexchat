defmodule RetroHexChat.Commands.Handlers.ReactosTest do
  @moduledoc "/reactos opens the ReactOS window, the way its menu entry does."
  use ExUnit.Case, async: true

  @moduletag :unit

  alias RetroHexChat.Commands.Handlers.Reactos
  alias RetroHexChat.Commands.Registry

  test "/reactos is a known command, handled by its own module" do
    assert Registry.lookup("reactos") == {:ok, Reactos}
    assert Registry.get_syntax("reactos")
  end

  test "it asks the desktop to open the window, whatever follows it" do
    assert Reactos.execute([], %{}) == {:ok, :ui_action, :open_reactos, %{}}
    assert Reactos.execute(["now"], %{}) == {:ok, :ui_action, :open_reactos, %{}}
  end
end
