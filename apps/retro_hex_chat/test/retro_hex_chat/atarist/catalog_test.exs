defmodule RetroHexChat.Atarist.CatalogTest do
  @moduledoc """
  What is on the Atari ST, as its window and page tell it: every program
  with what it is, how to open it, its keys, how to close it and its licence.
  The programs and their disks are the ones retro-wasm-builder
  photographed open on the real PC, with their disks (`priv/atarist/programs.json`,
  `scripts/atarist_shots.mjs`).
  """
  use ExUnit.Case, async: true

  @moduletag :unit

  alias RetroHexChat.Atarist.Catalog

  @builder Path.expand(
             "../../../../../../retro-wasm-builder/priv/atarist/programs.json",
             __DIR__
           )

  test "the categories, in the order the window shows them" do
    assert Catalog.categories() == [:games, :demos, :system]
  end

  test "every program says what it is, how to open it, its keys and how to close it, and its licence" do
    for program <- Catalog.programs() do
      assert program.category in Catalog.categories(), program.id
      assert program.name != "", program.id
      assert String.length(program.tagline) in 1..70, "#{program.id}: #{program.tagline}"
      assert [_ | _] = program.about, program.id
      assert [_ | _] = program.open.lines, program.id
      assert program.open.note != "", program.id
      assert is_list(program.keys), program.id
      assert %{action: action} = program.quit
      assert action != "", program.id
      assert program.license != "", program.id
    end
  end

  # Every program is a floppy chosen in the Atari ST's toolbar: its sheet names it.
  test "every program says which disk to pick" do
    for program <- Catalog.programs() do
      assert hd(program.open.lines) =~ ~r/\ADisk ▸ /, program.id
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

  # The builder's list is the proof: a program it did not see open, or a
  # command it did not run, would send people to an error on the Atari ST.
  @tag :sibling
  test "the programs and their commands are the ones the builder photographed" do
    if File.exists?(@builder) do
      proved =
        @builder
        |> File.read!()
        |> Jason.decode!()
        |> Map.fetch!("programs")
        |> Map.new(&{&1["id"], &1})

      assert Enum.sort(Enum.map(Catalog.programs(), & &1.id)) == Enum.sort(Map.keys(proved))

      for program <- Catalog.programs() do
        %{"disk" => disk, "category" => category} = proved[program.id]
        assert Atom.to_string(program.category) == category, program.id
        assert program.command == disk, program.id
      end
    else
      IO.puts("skipped: #{@builder} is not there (retro-wasm-builder beside this repository)")
    end
  end
end
