defmodule RetroHexChat.Admin.ServerSettingsTest do
  # Server settings are read through a cache every test shares, so a test that
  # writes one runs alone.
  use RetroHexChat.DataCase, async: false

  @moduletag :integration

  alias RetroHexChat.Admin
  alias RetroHexChat.Services.Queries

  describe "server_setting/1" do
    test "answers the default while no admin has set it" do
      assert Admin.server_setting("registration") == "open"
      assert Admin.server_setting("welcome_message") == ""
    end

    test "answers what an admin set" do
      {:ok, _} = Queries.upsert_setting("welcome_message", "Be kind.", "Admin")

      assert Admin.server_setting("welcome_message") == "Be kind."
    end

    test "knows no setting outside the server's own" do
      assert_raise FunctionClauseError, fn -> Admin.server_setting("theme") end
    end
  end

  describe "server_name/0" do
    test "is the brand, untranslated, until an admin names the server" do
      assert Admin.server_name() == "RetroHexChat"

      {:ok, _} = Queries.upsert_setting("server_name", "Night Owls", "Admin")

      assert Admin.server_name() == "Night Owls"
    end
  end

  test "server_settings_values/0 answers every setting the way server_setting/1 does" do
    {:ok, _} = Queries.upsert_setting("server_name", "Night Owls", "Admin")

    assert Admin.server_settings_values() ==
             Map.new(Admin.server_setting_keys(), &{&1, Admin.server_setting(&1)})
  end

  # The server's name and welcome are read for every visitor who arrives; the
  # database is asked once, and a write is seen at once.
  describe "reading through the cache" do
    defp reads(fun) do
      test = self()
      handler = "settings-#{System.unique_integer([:positive])}"

      :telemetry.attach(
        handler,
        [:retro_hex_chat, :repo, :query],
        fn _e, _m, metadata, _c ->
          if metadata.query =~ "server_settings", do: send(test, :read)
        end,
        nil
      )

      result = fun.()
      :telemetry.detach(handler)

      count =
        Stream.repeatedly(fn ->
          receive do
            :read -> 1
          after
            0 -> nil
          end
        end)
        |> Enum.take_while(&(&1 != nil))
        |> length()

      {result, count}
    end

    test "a second read asks nothing" do
      {_name, first} = reads(fn -> Admin.server_name() end)
      {_name, second} = reads(fn -> Admin.server_name() end)

      assert first == 1
      assert second == 0
    end

    test "a write is what the next read answers" do
      _ = Admin.server_name()
      {:ok, _} = Queries.upsert_setting("server_name", "Lanterns", "Admin")

      assert Admin.server_name() == "Lanterns"
    end
  end
end
