defmodule RetroHexChatWeb.MachineNamesTest do
  @moduledoc """
  An emulated machine is called by its name. The PDP-11 is a minicomputer, the
  Atari ST is not PC-compatible, and ReactOS, KolibriOS, RISC OS and Damn
  Small Linux are systems, not machines: a text that calls any of them "the
  PC" is wrong. Only the DOS Prompt says "PC", and the texts that state a
  fact about real or emulated PCs.
  """
  use ExUnit.Case, async: true

  alias Expo.Message
  alias Expo.PO

  # "PC" where it is a fact: a part, a product's name, a period, a magazine,
  # or v86, which does emulate a PC.
  @facts [
    "PC speaker",
    "Risc PC",
    "emulated PC",
    "286 PC",
    "every PC of the era",
    "a PC showed",
    "old PCs",
    "operating system for PCs",
    "PC gaming",
    "more PCs than",
    "on the PC by",
    "A whole PC, simulated",
    "The PC is simulated by v86"
  ]

  @dos_files ~r/dos|help_topics\/(commands|user_interface)|pcs\/(announcer|digest)/
  @dos_words ~r/DOS|C:\\>|retro PC/

  test "only the DOS Prompt and plain facts say PC" do
    wrong =
      for path <- templates(),
          message <- PO.parse_file!(path).messages,
          text = text(message),
          says_pc?(text),
          not dos?(message, text),
          do: "#{Path.basename(path)}: #{text}"

    assert wrong == []
  end

  test "each machine's button carries its name" do
    labels =
      for module <- ~w(Pdp11 Atarist Riscos Reactos Kolibrios Dsl)a do
        Module.concat([RetroHexChatWeb.Components.UI, "#{module}Catalog"]).open_label()
      end

    assert labels == [
             "Open the PDP-11",
             "Open the Atari ST",
             "Open RISC OS",
             "Open ReactOS",
             "Open KolibriOS",
             "Open Damn Small Linux"
           ]
  end

  # Portuguese once told #pdp11 that "o PC DOS foi ligado 3 vezes": the plural
  # had kept another machine's sentence.
  test "a translation that speaks of a machine names that machine" do
    names = ["PDP-11", "ReactOS", "KolibriOS", "RISC OS", "Damn Small Linux"]

    wrong =
      for path <- catalogs(),
          message <- PO.parse_file!(path).messages,
          name <- names,
          text(message) =~ name,
          form <- forms(message),
          form != "" and not (form =~ name),
          do: "#{Path.relative_to(path, apps())}: #{form}"

    assert wrong == []
  end

  defp apps, do: Path.expand("../../..", __DIR__)

  defp catalogs, do: Path.wildcard(Path.join(apps(), "*/priv/gettext/*/LC_MESSAGES/*.po"))

  defp forms(%Message.Singular{msgstr: msgstr}), do: [IO.iodata_to_binary(msgstr)]

  defp forms(%Message.Plural{msgstr: msgstr}),
    do: for({_index, form} <- msgstr, do: IO.iodata_to_binary(form))

  defp templates do
    paths = Path.wildcard(Path.join(apps(), "*/priv/gettext/*.pot"))
    assert length(paths) > 2
    paths
  end

  defp text(%Message.Singular{msgid: msgid}), do: IO.iodata_to_binary(msgid)

  defp text(%Message.Plural{msgid: one, msgid_plural: many}),
    do: IO.iodata_to_binary([one, " | ", many])

  defp says_pc?(text) do
    @facts |> Enum.reduce(text, &String.replace(&2, &1, "")) |> String.match?(~r/\bPCs?\b/)
  end

  # A DOS text comes from the DOS Prompt's own files alone; in a file several
  # machines share, it names DOS.
  defp dos?(message, text) do
    files = for refs <- message.references, ref <- refs, do: file(ref)

    Enum.all?(files, &(&1 =~ @dos_files)) and
      (Enum.all?(files, &(&1 =~ "dos")) or text =~ @dos_words)
  end

  defp file({path, _line}), do: path
  defp file(path), do: path
end
