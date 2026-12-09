defmodule RetroHexChat.Arcade.ContentTest do
  use ExUnit.Case, async: true

  alias RetroHexChat.Arcade.{Catalog, Content}

  @tag :unit
  test "get_content/1 returns content for each catalog game" do
    for game_id <- Catalog.game_ids() do
      assert {:ok, content} = Content.get_content(game_id),
             "missing content for game: #{game_id}"

      assert is_list(content.about), "about should be a list for #{game_id}"
      assert is_list(content.controls), "controls should be a list for #{game_id}"
      assert is_list(content.tips), "tips should be a list for #{game_id}"
    end
  end

  @tag :unit
  test "get_content/1 returns error for unknown game" do
    assert {:error, :not_found} = Content.get_content("nonexistent_game")
  end

  @tag :unit
  test "has_content?/1 returns true for all catalog games" do
    for game_id <- Catalog.game_ids() do
      assert Content.has_content?(game_id), "has_content? should be true for #{game_id}"
    end
  end

  @tag :unit
  test "has_content?/1 returns false for unknown game" do
    refute Content.has_content?("nonexistent_game")
  end

  @tag :unit
  test "content sections have meaningful data" do
    {:ok, content} = Content.get_content("doom_shareware")

    assert length(content.about) >= 2
    assert length(content.controls) >= 5
    assert length(content.tips) >= 3

    assert Enum.all?(content.about, &is_binary/1)

    assert Enum.all?(content.controls, fn {key, action} ->
             is_binary(key) and is_binary(action)
           end)

    assert Enum.all?(content.tips, &is_binary/1)
  end

  describe "controls match each engine's own bindings" do
    @doom ~w(doom_shareware freedoom1 freedoom2 freedm chex_quest hacx rekkr)

    @tag :unit
    test "DOOM games walk on W / S, use with Space, and have no jump or E key" do
      for game_id <- @doom do
        rows = controls(game_id)

        assert rows["W"] == "Move forward", game_id
        assert rows["S"] == "Move backward", game_id
        assert rows["A / D"] == "Strafe left / right", game_id
        assert rows["Space"] == "Use / open doors", game_id
        assert rows["Shift"] == "Run (hold)", game_id
        refute Map.has_key?(rows, "E"), game_id
        refute Enum.any?(Map.values(rows), &(&1 =~ "Jump")), game_id
      end

      assert controls("chex_quest")["1–5"] == "Select Zorcher type"
      assert controls("chex_quest")["Left Click / Ctrl"] == "Fire Zorcher"
    end

    @tag :unit
    test "both Quake games swim on E / C, walk on Shift and have no use key" do
      for game_id <- ~w(quake_shareware librequake) do
        rows = controls(game_id)

        assert rows["E"] == "Swim up", game_id
        assert rows["C"] == "Swim down", game_id
        assert rows["Shift"] == "Walk (hold)", game_id
        assert rows["Space"] == "Jump", game_id
        refute Enum.any?(Map.values(rows), &(&1 =~ ~r/use|interact/i)), game_id
      end
    end

    @tag :unit
    test "Quake II moves on the arrows and has no reload, use or alt-fire" do
      rows = controls("quake2_shareware")

      assert rows["↑ / ↓"] == "Move forward / backward"
      assert rows["C"] == "Crouch"
      assert rows["Tab"] == "Inventory"
      assert rows["Right Click"] == "Strafe with the mouse (hold)"
      refute Map.has_key?(rows, "R")
      refute Map.has_key?(rows, "E")
      refute Map.has_key?(rows, "W / ↑")
    end

    @tag :unit
    test "Wolfenstein 3D moves on the arrows only" do
      rows = controls("wolfenstein_3d")

      assert rows["↑ / ↓"] == "Move forward / backward"
      assert rows["Space"] == "Open doors / use"
      refute Enum.any?(Map.keys(rows), &(&1 =~ "W"))
    end

    @tag :unit
    test "Half-Life uses with Tab and ducks with Ctrl" do
      rows = controls("halflife_uplink")

      assert rows["Tab"] == "Use / interact"
      assert rows["Ctrl"] == "Duck (hold)"
      assert rows["Shift"] == "Walk (hold)"
      refute Map.has_key?(rows, "E")

      {:ok, content} = Content.get_content("halflife_uplink")
      assert Enum.any?(content.tips, &(&1 =~ "Ctrl + Space"))
      refute Enum.any?(content.tips, &(&1 =~ "Shift + Space"))
    end

    @tag :unit
    test "the Quake games name their real engines" do
      {:ok, quake} = Content.get_content("quake_shareware")
      {:ok, libre} = Content.get_content("librequake")

      assert Enum.any?(quake.about, &(&1 =~ "Qwasm"))
      assert Enum.any?(libre.about, &(&1 =~ "FTEQW"))
      refute Enum.any?(quake.about ++ libre.about, &(&1 =~ "QuakeSpasm"))
    end
  end

  describe "a game's license section" do
    @tag :unit
    test "the Freedoom project's games say BSD and name their engine's exact source" do
      for game_id <- ~w(freedoom1 freedoom2 freedm) do
        {:ok, %{license: license}} = Content.get_content(game_id)

        assert license.data =~ "BSD"
        assert license.engine =~ "Dwasm"
        assert license.source_url =~ ~r"github.com/GMH-Code/Dwasm/tree/[0-9a-f]{40}$"
      end
    end

    @tag :unit
    test "Chex Quest says plainly that no formal license exists" do
      {:ok, %{license: license}} = Content.get_content("chex_quest")
      assert license.data =~ "No formal license"
    end

    @tag :unit
    test "HacX names its one condition: never used to make money" do
      {:ok, %{license: license}} = Content.get_content("hacx")
      assert license.data =~ "never be used to make money"
    end

    @tag :unit
    test "REKKR names its Creative Commons license and its one condition" do
      {:ok, %{license: license}} = Content.get_content("rekkr")
      assert license.data =~ "Attribution-NonCommercial 4.0"
      assert license.data =~ "never for money"
    end

    @tag :unit
    test "LibreQuake names both its licenses, on FTEQW at its pinned commit" do
      {:ok, %{license: license}} = Content.get_content("librequake")
      assert license.data =~ "BSD license"
      assert license.data =~ "GNU GPL"
      assert license.engine == "FTEQW"
      assert license.source_url =~ "fte-team/fteqw/tree/f09ac7cccd2d"
    end

    @tag :unit
    test "Wolfenstein 3D quotes its own shareware terms, on ECWolf at its pinned commit" do
      {:ok, %{license: license}} = Content.get_content("wolfenstein_3d")
      assert license.data =~ "feel free to share it with your friends"
      assert license.data =~ "as part of another system"
      assert license.engine =~ "ECWolf"
      assert license.source_url =~ ~r"54ac/ecwolf-js/tree/[0-9a-f]{40}$"
    end

    @tag :unit
    test "no Arcade text calls a game redistributable" do
      for game <- Catalog.list_games(),
          {:ok, content} = Content.get_content(game.id),
          text <- [game.description | content.about] do
        refute text =~ ~r/redistributable/i, "#{game.id}: #{text}"
      end
    end

    @tag :unit
    test "Quake names its shareware licence's grant and limits, on Qwasm at its pinned commit" do
      {:ok, %{license: license}} = Content.get_content("quake_shareware")
      assert license.data =~ "as a whole"
      assert license.data =~ "showing it publicly"
      assert license.engine =~ "Qwasm"
      assert license.source_url =~ ~r"GMH-Code/Qwasm/tree/[0-9a-f]{40}$"
    end

    @tag :unit
    test "the Quake II demo names its licence's grant and limits, on Qwasm2 at its pinned commit" do
      {:ok, %{license: license}} = Content.get_content("quake2_shareware")
      assert license.data =~ "by electronic means"
      assert license.data =~ "showing it publicly"
      assert license.engine =~ "Qwasm2"
      assert license.source_url =~ ~r"GMH-Code/Qwasm2/tree/[0-9a-f]{40}$"
    end

    @tag :unit
    test "Beneath a Steel Sky names its freeware licence and its own mouse buttons" do
      {:ok, %{license: license}} = Content.get_content("scummvm_bass")
      assert license.data =~ "freeware in August 2003"
      assert license.engine == "ScummVM"
      assert license.source_url =~ ~r"scummvm/scummvm/tree/[0-9a-f]{40}$"
      rows = controls("scummvm_bass")
      assert rows["Left Click"] == "Walk / look / talk"
      assert rows["Right Click"] == "Use"
      assert rows["P"] == "Pause game"
      refute Map.has_key?(rows, "Space")
    end

    @tag :unit
    test "Drascula names its freeware licence, its modified music, and its own mouse buttons" do
      {:ok, %{license: license}} = Content.get_content("scummvm_drascula")
      assert license.data =~ "freeware in 2008"
      assert license.data =~ "modified version"
      assert license.engine == "ScummVM"
      rows = controls("scummvm_drascula")
      assert rows["Left Click"] == "Walk / use the chosen verb"
      assert rows["Right Click"] == "Verbs and inventory"
      assert rows["F10"] == "Save game"
      refute Map.has_key?(rows, "F5")
    end

    @tag :unit
    test "Dreamweb names its freeware licence, served unchanged, and its own controls" do
      {:ok, %{license: license}} = Content.get_content("scummvm_dreamweb")
      assert license.data =~ "freeware in 2012"
      assert license.data =~ "no right to change the game"
      rows = controls("scummvm_dreamweb")
      assert rows["Keyboard"] == "Type at the game's computers"
      refute Map.has_key?(rows, "Right Click")
      refute Map.has_key?(rows, "F5")
    end

    @tag :unit
    test "Flight of the Amazon Queen names its freeware licence and its own verbs" do
      {:ok, %{license: license}} = Content.get_content("scummvm_fotaq")
      assert license.data =~ "freeware in 2004"
      rows = controls("scummvm_fotaq")
      assert rows["O C M G L P T U"] =~ "talk to"
      assert rows["F1 / F5"] == "Journal: save, load, options"
      refute Map.has_key?(rows, "F5")
    end

    @tag :unit
    test "Lure of the Temptress names its freeware licence and its own keys" do
      {:ok, %{license: license}} = Content.get_content("scummvm_lure")
      assert license.data =~ "freeware in 2003"
      rows = controls("scummvm_lure")
      assert rows["F5"] == "Save game"
      assert rows["F7"] == "Load game"
      assert rows["F9"] == "Restart"
      assert rows["↑ / ↓"] == "Move through a menu of actions"
      refute Map.has_key?(rows, "Space")
      refute Map.has_key?(rows, ".")
    end

    @tag :unit
    test "Soltys names its freeware licence and its own keys" do
      {:ok, %{license: license, about: about}} = Content.get_content("scummvm_soltys")
      assert license.data =~ "freeware in 2011"
      assert Enum.join(about) =~ "Leon"
      refute Enum.join(about) =~ "pirates"
      rows = controls("scummvm_soltys")
      assert rows["F5"] == "Save game"
      assert rows["F7"] == "Load game"
      assert rows["1–8"] == "Pick an item from the pockets"
      refute Map.has_key?(rows, "Space")
    end

    @tag :unit
    test "a game with no licence that grants sharing has no section" do
      {:ok, content} = Content.get_content("halflife_uplink")
      refute Map.has_key?(content, :license)
    end
  end

  defp controls(game_id) do
    {:ok, content} = Content.get_content(game_id)
    Map.new(content.controls)
  end
end
