defmodule RetroHexChat.Dos.CatalogTest do
  @moduledoc """
  What is on the DOS PC, as its window and page tell it: every program with
  what it is, how to open it, its keys, how to quit it and its licence. The
  commands are the ones retro-wasm-builder proved on the real PC
  (`priv/dos/programs.json`, checked there by `make test.dos.programs`).
  """
  use ExUnit.Case, async: true

  @moduletag :unit

  alias RetroHexChat.Dos.Catalog

  @builder Path.expand("../../../../../../retro-wasm-builder/priv/dos/programs.json", __DIR__)

  test "the categories, in the order the window shows them" do
    assert Catalog.categories() == [
             :action,
             :adventures,
             :puzzles,
             :desktops,
             :editors,
             :tools,
             :programming
           ]
  end

  test "every program says what it is, how to open it, its keys and how to quit, and its licence" do
    for program <- Catalog.programs() do
      assert program.category in Catalog.categories(), program.id
      assert program.name != "", program.id
      assert String.length(program.tagline) in 1..70, "#{program.id}: #{program.tagline}"
      assert [_ | _] = program.about, program.id
      assert [_ | _] = program.open.lines, program.id
      assert is_list(program.keys), program.id
      assert %{action: action} = program.quit
      assert action != "", program.id
      assert program.license != "", program.id

      for variant <- program[:variants] || [] do
        assert variant.command =~ ~r/\A[A-Z0-9]{1,8}\z/, program.id
        assert variant.name != "", program.id
      end
    end
  end

  # Epic's own terms forbid calling its programs "freeware".
  test "no program of Epic MegaGames is called freeware" do
    for program <- Catalog.programs(), program.license =~ "Epic" do
      refute program.license =~ ~r/freeware/i, program.id
    end
  end

  test "ids are unique, and a program is found by its id and listed under its category" do
    ids = Enum.map(Catalog.programs(), & &1.id)
    assert ids == Enum.uniq(ids)

    for program <- Catalog.programs() do
      assert {:ok, ^program} = Catalog.get(program.id)
      assert program in Catalog.programs(program.category)
    end

    assert Catalog.get("no_such_program") == :error
  end

  # The builder's list is the proof: a program it does not have, or opened by
  # another command, would send people to a "Bad command" on the PC.
  @tag :sibling
  test "the programs and their commands are the ones the builder proved" do
    if File.exists?(@builder) do
      proved =
        @builder
        |> File.read!()
        |> Jason.decode!()
        |> Map.fetch!("programs")
        |> Map.new(&{&1["id"], &1})

      assert Enum.sort(Enum.map(Catalog.programs(), & &1.id)) == Enum.sort(Map.keys(proved))

      for program <- Catalog.programs() do
        %{"command" => command, "folder" => folder, "category" => category} = proved[program.id]
        assert Atom.to_string(program.category) == category, program.id
        assert program.command == command, program.id
        assert command in program.open.lines, program.id
        if folder != "", do: assert(hd(program.open.lines) == "CD #{folder}", program.id)

        proved_variants = for v <- proved[program.id]["variants"] || [], do: v["command"]
        assert Enum.map(program[:variants] || [], & &1.command) == proved_variants, program.id
      end
    else
      IO.puts("skipped: #{@builder} is not there (retro-wasm-builder beside this repository)")
    end
  end
end
