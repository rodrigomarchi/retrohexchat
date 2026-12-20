defmodule RetroHexChat.PerLocaleTest do
  @moduledoc """
  Values made of code and translations are built once per language.
  """
  use ExUnit.Case, async: true

  @moduletag :unit

  alias RetroHexChat.Chat.HelpTopics
  alias RetroHexChat.PerLocale

  test "builds once per language and keeps languages apart" do
    name = {__MODULE__, make_ref()}
    test = self()

    build = fn locale ->
      fn ->
        send(test, {:built, locale})
        locale
      end
    end

    assert PerLocale.fetch(name, "en", build.("en")) == "en"
    assert PerLocale.fetch(name, "en", build.("en")) == "en"
    assert PerLocale.fetch(name, "ja", build.("ja")) == "ja"

    assert_received {:built, "en"}
    refute_received {:built, "en"}
    assert_received {:built, "ja"}
  end

  # Every lookup used to rebuild every topic of every category.
  test "the help topics are the same built term on every lookup" do
    assert :erts_debug.same(HelpTopics.all_topics(), HelpTopics.all_topics())
  end
end
