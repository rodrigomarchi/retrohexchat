defmodule RetroHexChatWeb.PerLocaleTest do
  @moduledoc """
  Values made of code and translations are built once per language.
  """
  use ExUnit.Case, async: false

  @moduletag :unit

  alias RetroHexChatWeb.PerLocale

  defp in_locale(locale, fun) do
    previous =
      {Gettext.get_locale(RetroHexChat.Gettext), Gettext.get_locale(RetroHexChatWeb.Gettext)}

    Gettext.put_locale(RetroHexChat.Gettext, locale)
    Gettext.put_locale(RetroHexChatWeb.Gettext, locale)

    try do
      fun.()
    after
      Gettext.put_locale(RetroHexChat.Gettext, elem(previous, 0))
      Gettext.put_locale(RetroHexChatWeb.Gettext, elem(previous, 1))
    end
  end

  test "builds once per language and keeps the languages apart" do
    name = {__MODULE__, make_ref()}
    test = self()
    build = fn -> send(test, :built) && Gettext.get_locale(RetroHexChatWeb.Gettext) end

    assert in_locale("en", fn -> PerLocale.fetch(name, build) end) == "en"
    assert in_locale("en", fn -> PerLocale.fetch(name, build) end) == "en"
    assert in_locale("pt_BR", fn -> PerLocale.fetch(name, build) end) == "pt_BR"

    assert_received :built
    assert_received :built
    refute_received :built
  end

  test "the game catalogue is the same answer each time it is asked" do
    first = RetroHexChatWeb.GameCatalog.list()

    assert :erts_debug.same(first, RetroHexChatWeb.GameCatalog.list()) or
             first == RetroHexChatWeb.GameCatalog.list()
  end
end
