defmodule RetroHexChat.Commands.Handlers.DosTest do
  @moduledoc "/dos opens the DOS Prompt's window, the way its menu entry does."
  use ExUnit.Case, async: true

  @moduletag :unit

  alias RetroHexChat.Commands.Handlers.Dos
  alias RetroHexChat.Commands.Registry

  test "/dos is a known command, handled by its own module" do
    assert Registry.lookup("dos") == {:ok, Dos}
    assert Registry.get_syntax("dos")
  end

  test "it asks the desktop to open the window, whatever follows it" do
    assert Dos.execute([], %{}) == {:ok, :ui_action, :open_dos, %{}}
    assert Dos.execute(["now"], %{}) == {:ok, :ui_action, :open_dos, %{}}
  end
end
