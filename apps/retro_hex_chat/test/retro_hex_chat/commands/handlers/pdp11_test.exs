defmodule RetroHexChat.Commands.Handlers.Pdp11Test do
  @moduledoc "/pdp11 opens the PDP-11 window, the way its menu entry does."
  use ExUnit.Case, async: true

  @moduletag :unit

  alias RetroHexChat.Commands.Handlers.Pdp11
  alias RetroHexChat.Commands.Registry

  test "/pdp11 is a known command, handled by its own module" do
    assert Registry.lookup("pdp11") == {:ok, Pdp11}
    assert Registry.get_syntax("pdp11")
  end

  test "it asks the desktop to open the window, whatever follows it" do
    assert Pdp11.execute([], %{}) == {:ok, :ui_action, :open_pdp11, %{}}
    assert Pdp11.execute(["now"], %{}) == {:ok, :ui_action, :open_pdp11, %{}}
  end
end
