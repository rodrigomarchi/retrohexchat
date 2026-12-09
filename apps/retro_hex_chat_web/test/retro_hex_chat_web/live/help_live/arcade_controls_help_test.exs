defmodule RetroHexChatWeb.HelpLive.ArcadeControlsHelpTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest, only: [rendered_to_string: 1]

  alias RetroHexChatWeb.HelpLive.HelpHelpers

  @moduletag :unit

  @doom_pages ~w(feature-arcade-doom feature-arcade-doom-shareware feature-arcade-freedoom1
                 feature-arcade-freedoom2 feature-arcade-freedm feature-arcade-chex-quest
                 feature-arcade-hacx feature-arcade-rekkr)

  test "DOOM pages list Space as use and no jump or E key" do
    for id <- @doom_pages do
      text = page_text(id)

      assert text =~ "Space — Use / open doors", id
      assert text =~ "W — Move forward", id
      refute text =~ "— Jump", id
      refute text =~ ~r/\bE —/, id
    end
  end

  test "Quake pages swim on E and name Qwasm and FTEQW, never QuakeSpasm" do
    for id <- ~w(feature-arcade-quake feature-arcade-quake-shareware feature-arcade-librequake) do
      text = page_text(id)

      assert text =~ "E — Swim up", id
      refute text =~ ~r/interact|Open doors/i, id
      refute text =~ "QuakeSpasm", id
    end

    assert page_text("feature-arcade-quake") =~ "FTEQW"
    assert page_text("feature-arcade-librequake") =~ "FTEQW"
    assert page_text("feature-arcade-quake-shareware") =~ "Qwasm"
    assert page_text("feature-arcade") =~ "FTEQW"
    refute page_text("feature-arcade") =~ "QuakeSpasm"
  end

  test "Quake II pages have no WASD, reload, use or alt-fire" do
    for id <- ~w(feature-arcade-quake2 feature-arcade-quake2-shareware) do
      text = page_text(id)

      assert text =~ "↑ / ↓ — Move forward / backward", id
      refute text =~ ~r/WASD|R — Reload|E —|Alt-fire/, id
    end
  end

  test "Wolfenstein pages move on the arrows only" do
    for id <- ~w(feature-arcade-wolfenstein feature-arcade-wolfenstein-3d) do
      text = page_text(id)

      assert text =~ "↑ / ↓ — Move forward / backward", id
      refute text =~ ~r/\bW\b \/|\/ W\b|WASD/, id
    end
  end

  test "Half-Life pages use with Tab and duck with Ctrl" do
    for id <- ~w(feature-arcade-halflife feature-arcade-halflife-uplink) do
      text = page_text(id)

      assert text =~ "Tab — Use / interact", id
      assert text =~ "Ctrl — Duck (hold)", id
      refute text =~ ~r/\bE —|Shift — Crouch/, id
    end
  end

  test "the overview and every family page say how to play on a phone" do
    assert page_text("feature-arcade") =~ "On a Phone"

    for {id, buttons} <- [
          {"feature-arcade-doom", "Fire, Use, ◀ Step, Step ▶, Run, Esc, Enter, Map, Y"},
          {"feature-arcade-quake", "Fire, Jump, Strafe, Walk, Esc, Enter, Y"},
          {"feature-arcade-quake2", "Fire, Jump, Strafe, Run, Esc, Enter, Y"},
          {"feature-arcade-wolfenstein", "Fire, Open, Strafe, Run, Esc, Enter, Y"},
          {"feature-arcade-halflife", "Fire, Use, Jump, Duck, Esc, Strafe, Walk"}
        ] do
      assert page_text(id) =~ buttons, id
    end

    scummvm = page_text("feature-arcade-scummvm")
    assert scummvm =~ "On a phone, a tap on the picture is a click"
    assert scummvm =~ "Action makes your next tap a right click"
    assert scummvm =~ "No answers no when a game asks whether to quit"
    assert scummvm =~ "Keys opens the phone's keyboard"
    assert scummvm =~ "Lure of the Temptress adds ▲ and ▼"

    lure = page_text("feature-arcade-scummvm-lure")
    assert lure =~ "▲ and ▼ move through it"
    assert lure =~ "F9 — Restart"
    refute lure =~ "Skip dialogue line"

    soltys = page_text("feature-arcade-scummvm-soltys")
    assert soltys =~ "Action then a tap takes or uses"
    assert soltys =~ "F7 — Load game"
    refute soltys =~ "pirates"
  end

  defp page_text(id) do
    %{id: id}
    |> HelpHelpers.render_topic_content()
    |> rendered_to_string()
    |> Floki.parse_fragment!()
    |> Floki.text(sep: " ")
    |> String.replace(~r/\s+/u, " ")
  end
end
