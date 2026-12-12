defmodule RetroHexChat.Commands.Handlers.KolibriosTest do
  @moduledoc "/kolibrios opens the KolibriOS window, the way its menu entry does."
  use ExUnit.Case, async: true

  @moduletag :unit

  alias RetroHexChat.Commands.Handlers.Kolibrios
  alias RetroHexChat.Commands.Registry

  test "/kolibrios is a known command, handled by its own module" do
    assert Registry.lookup("kolibrios") == {:ok, Kolibrios}
    assert Registry.get_syntax("kolibrios")
  end

  test "it asks the desktop to open the window, whatever follows it" do
    assert Kolibrios.execute([], %{}) == {:ok, :ui_action, :open_kolibrios, %{}}
    assert Kolibrios.execute(["now"], %{}) == {:ok, :ui_action, :open_kolibrios, %{}}
  end
end
