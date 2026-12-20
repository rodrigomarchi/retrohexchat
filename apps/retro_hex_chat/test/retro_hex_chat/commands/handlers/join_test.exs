defmodule RetroHexChat.Commands.Handlers.JoinTest do
  # The channel limit is a server setting, read from the database.
  # Server settings are read through a cache every test shares, so a test that
  # writes one runs alone.
  use RetroHexChat.DataCase, async: false

  @moduletag :integration

  alias RetroHexChat.Commands.Handlers.Join
  alias RetroHexChat.Services.Queries

  @base_context %{
    nickname: "Alice",
    active_channel: "#lobby",
    channels: ["#lobby"],
    identified: false,
    operator_in: []
  }

  describe "validate/1" do
    test "accepts non-empty args" do
      assert :ok = Join.validate("#elixir")
    end

    test "rejects empty args" do
      assert {:error, _} = Join.validate("")
    end
  end

  describe "execute/2" do
    test "returns join for valid channel" do
      assert {:ok, :join, "#elixir", nil} = Join.execute(["#elixir"], @base_context)
    end

    test "rejects channel without # prefix" do
      assert {:error, _} = Join.execute(["elixir"], @base_context)
    end

    test "rejects a bare # with nothing after it" do
      assert {:error, message} = Join.execute(["#"], @base_context)
      assert message =~ "after the #"
    end

    test "rejects channel name too long" do
      long_name = "#" <> String.duplicate("a", 50)
      assert {:error, _} = Join.execute([long_name], @base_context)
    end

    # mIRC brings the window of a channel you are already in forward; it does
    # not answer with a refusal.
    test "a channel already joined is brought forward, not refused" do
      assert {:ok, :ui_action, :focus_channel, %{channel: "#lobby"}} =
               Join.execute(["#lobby"], @base_context)
    end

    test "a channel already joined is brought forward even at the channel limit" do
      channels = Enum.map(1..10, &"#chan#{&1}")
      ctx = %{@base_context | channels: channels}

      assert {:ok, :ui_action, :focus_channel, %{channel: "#chan3"}} =
               Join.execute(["#chan3"], ctx)
    end

    test "rejects when at 10 channel limit" do
      ctx = %{@base_context | channels: Enum.map(1..10, &"#chan#{&1}")}
      assert {:error, "Maximum channel limit reached (10)"} = Join.execute(["#new"], ctx)
    end

    test "rejects at the limit an admin set" do
      {:ok, _} = Queries.upsert_setting("max_channels", "2", "Admin")
      ctx = %{@base_context | channels: ["#one", "#two"]}

      assert {:error, "Maximum channel limit reached (2)"} = Join.execute(["#new"], ctx)
    end

    test "keeps the default limit when the saved one is not a number" do
      {:ok, _} = Queries.upsert_setting("max_channels", "many", "Admin")
      ctx = %{@base_context | channels: Enum.map(1..10, &"#chan#{&1}")}

      assert {:error, "Maximum channel limit reached (10)"} = Join.execute(["#new"], ctx)
    end

    test "returns join with password in result tuple" do
      assert {:ok, :join, "#secret", "mypass"} =
               Join.execute(["#secret", "mypass"], @base_context)
    end

    test "rejects empty args" do
      assert {:error, _} = Join.execute([], @base_context)
    end
  end
end
