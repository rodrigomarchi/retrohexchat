defmodule RetroHexChat.Commands.Handlers.AtaristTest do
  @moduledoc "/atarist opens the Atari ST window, the way its menu entry does."
  use ExUnit.Case, async: true

  @moduletag :unit

  alias RetroHexChat.Commands.Handlers.Atarist
  alias RetroHexChat.Commands.Registry

  test "/atarist is a known command, handled by its own module" do
    assert Registry.lookup("atarist") == {:ok, Atarist}
    assert Registry.get_syntax("atarist")
  end

  test "it asks the desktop to open the window, whatever follows it" do
    assert Atarist.execute([], %{}) == {:ok, :ui_action, :open_atarist, %{}}
    assert Atarist.execute(["now"], %{}) == {:ok, :ui_action, :open_atarist, %{}}
  end
end
