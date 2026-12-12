defmodule RetroHexChat.Commands.Handlers.RiscosTest do
  @moduledoc "/riscos opens the RISC OS window, the way its menu entry does."
  use ExUnit.Case, async: true

  @moduletag :unit

  alias RetroHexChat.Commands.Handlers.Riscos
  alias RetroHexChat.Commands.Registry

  test "/riscos is a known command, handled by its own module" do
    assert Registry.lookup("riscos") == {:ok, Riscos}
    assert Registry.get_syntax("riscos")
  end

  test "it asks the desktop to open the window, whatever follows it" do
    assert Riscos.execute([], %{}) == {:ok, :ui_action, :open_riscos, %{}}
    assert Riscos.execute(["now"], %{}) == {:ok, :ui_action, :open_riscos, %{}}
  end
end
