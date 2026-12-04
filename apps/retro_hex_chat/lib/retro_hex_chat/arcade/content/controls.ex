defmodule RetroHexChat.Arcade.Content.Controls do
  @moduledoc """
  The control tables a game's sheet lists, by engine.

  Games on one engine share their keys: every DOOM port moves, fires and opens
  doors the same way, and so do the two Quake games and the ScummVM adventures.
  Each table is the engine's own default key bindings, as the build the arcade
  ships configures them. A table is a keyword list of named rows; a game takes
  its engine's table and `adapt/2`s what differs — one row reworded, one
  dropped, a few inserted.

      Controls.adapt(Controls.doom(), fire: {dpgettext("arcade", "key", "Left Click / Ctrl"), dgettext("arcade", "Fire Zorcher")})

  A row is `{keys, action}`; the texts are translated when the sheet is built.
  """
  use Gettext, backend: RetroHexChat.Gettext

  @type row :: {String.t(), String.t()}

  @doc """
  `base`'s rows with `changes` applied by name: a row replaces the named one,
  a list of rows takes its place (to insert rows, list the named row among
  them), and `nil` drops it.
  """
  @spec adapt(keyword(row()), keyword(row() | [row()] | nil)) :: [row()]
  def adapt(base, changes \\ []) do
    Enum.flat_map(base, fn {name, row} ->
      case Keyword.fetch(changes, name) do
        :error -> [row]
        {:ok, nil} -> []
        {:ok, rows} when is_list(rows) -> rows
        {:ok, replacement} -> [replacement]
      end
    end)
  end

  @doc """
  DOOM and its ports on Dwasm (PrBoom+). The ↑ / ↓ arrows only move through
  the menus, the mouse turns without looking up or down, and there is no jump.
  """
  @spec doom() :: keyword(row())
  def doom do
    [
      forward: {"W", dgettext("arcade", "Move forward")},
      backward: {"S", dgettext("arcade", "Move backward")},
      turn: {"← / →", dgettext("arcade", "Turn left / right")},
      strafe: {"A / D", dgettext("arcade", "Strafe left / right")},
      aim: {dpgettext("arcade", "key", "Mouse"), dgettext("arcade", "Turn")},
      fire: {dpgettext("arcade", "key", "Left Click / Ctrl"), dgettext("arcade", "Fire weapon")},
      mouse_strafe:
        {dpgettext("arcade", "key", "Right Click"),
         dgettext("arcade", "Strafe with the mouse (hold)")},
      use: {dpgettext("arcade", "key", "Space"), dgettext("arcade", "Use / open doors")},
      run: {dpgettext("arcade", "key", "Shift"), dgettext("arcade", "Run (hold)")},
      always_run: {dpgettext("arcade", "key", "Caps Lock"), dgettext("arcade", "Always run")},
      weapons: {"1–7", dgettext("arcade", "Select weapon")},
      map: {"Tab", dgettext("arcade", "Toggle automap")},
      save: {"F6 / F9", dgettext("arcade", "Quicksave / quickload")},
      menu: {dpgettext("arcade", "key", "Esc"), dgettext("arcade", "Menu")}
    ]
  end

  @doc """
  Quake on Qwasm and LibreQuake on FTEQW, which share one layout. The player
  runs unless Shift is held, and there is no use key: doors open as the player
  walks into them and buttons are pressed by touching or shooting them.
  """
  @spec quake() :: keyword(row())
  def quake do
    [
      forward: {dpgettext("arcade", "key", "W / ↑"), dgettext("arcade", "Move forward")},
      backward: {dpgettext("arcade", "key", "S / ↓"), dgettext("arcade", "Move backward")},
      strafe: {"A / D", dgettext("arcade", "Strafe left / right")},
      turn: {"← / →", dgettext("arcade", "Turn left / right")},
      aim: {dpgettext("arcade", "key", "Mouse"), dgettext("arcade", "Aim / look")},
      fire: {dpgettext("arcade", "key", "Left Click / Ctrl"), dgettext("arcade", "Fire weapon")},
      jump: {dpgettext("arcade", "key", "Space"), dgettext("arcade", "Jump")},
      swim_up: {"E", dgettext("arcade", "Swim up")},
      swim_down: {"C", dgettext("arcade", "Swim down")},
      walk: {dpgettext("arcade", "key", "Shift"), dgettext("arcade", "Walk (hold)")},
      next_weapon: {"Q", dgettext("arcade", "Next weapon")},
      weapons: {"1–8", dgettext("arcade", "Select weapon")},
      scores: {"Tab", dgettext("arcade", "Show scores")},
      menu: {dpgettext("arcade", "key", "Esc"), dgettext("arcade", "Menu")}
    ]
  end

  @doc "The Quake II demo on Qwasm2 (Yamagi Quake II), bound by the demo's own default.cfg."
  @spec quake2() :: keyword(row())
  def quake2 do
    [
      move: {"↑ / ↓", dgettext("arcade", "Move forward / backward")},
      turn: {"← / →", dgettext("arcade", "Turn left / right")},
      strafe:
        {dpgettext("arcade", "key", "Alt + ← / → or , / ."),
         dgettext("arcade", "Strafe left / right")},
      aim: {dpgettext("arcade", "key", "Mouse"), dgettext("arcade", "Aim / look")},
      fire: {dpgettext("arcade", "key", "Left Click / Ctrl"), dgettext("arcade", "Fire weapon")},
      mouse_strafe:
        {dpgettext("arcade", "key", "Right Click"),
         dgettext("arcade", "Strafe with the mouse (hold)")},
      jump: {dpgettext("arcade", "key", "Space"), dgettext("arcade", "Jump")},
      crouch: {"C", dgettext("arcade", "Crouch")},
      run: {dpgettext("arcade", "key", "Shift"), dgettext("arcade", "Run (hold)")},
      weapons: {"1–0", dgettext("arcade", "Select weapon")},
      next_weapon: {"/", dgettext("arcade", "Next weapon")},
      inventory: {"Tab", dgettext("arcade", "Inventory")},
      use_item: {dpgettext("arcade", "key", "Enter"), dgettext("arcade", "Use inventory item")},
      help: {"F1", dgettext("arcade", "Mission objectives (help computer)")},
      save: {"F6 / F9", dgettext("arcade", "Quicksave / quickload")},
      menu: {dpgettext("arcade", "key", "Esc"), dgettext("arcade", "Menu")}
    ]
  end

  @doc "Wolfenstein 3D on ECWolf: arrow keys only, no WASD."
  @spec wolfenstein() :: keyword(row())
  def wolfenstein do
    [
      move: {"↑ / ↓", dgettext("arcade", "Move forward / backward")},
      turn: {"← / →", dgettext("arcade", "Turn left / right")},
      strafe:
        {dpgettext("arcade", "key", "Alt + ← / → or , / ."),
         dgettext("arcade", "Strafe left / right")},
      fire: {dpgettext("arcade", "key", "Left Click / Ctrl"), dgettext("arcade", "Fire weapon")},
      use: {dpgettext("arcade", "key", "Space"), dgettext("arcade", "Open doors / use")},
      run: {dpgettext("arcade", "key", "Shift"), dgettext("arcade", "Run (hold)")},
      weapons: {"1–4", dgettext("arcade", "Select weapon")},
      menu: {dpgettext("arcade", "key", "Esc"), dgettext("arcade", "Menu")}
    ]
  end

  @doc "Half-Life on Xash3D-FWGS, bound by the game's own default.cfg: Tab uses, Ctrl ducks."
  @spec halflife() :: keyword(row())
  def halflife do
    [
      forward: {dpgettext("arcade", "key", "W / ↑"), dgettext("arcade", "Move forward")},
      backward: {dpgettext("arcade", "key", "S / ↓"), dgettext("arcade", "Move backward")},
      strafe: {"A / D", dgettext("arcade", "Strafe left / right")},
      turn: {"← / →", dgettext("arcade", "Turn left / right")},
      aim: {dpgettext("arcade", "key", "Mouse"), dgettext("arcade", "Aim / look")},
      fire:
        {dpgettext("arcade", "key", "Left Click / Enter"), dgettext("arcade", "Primary fire")},
      alt_fire: {dpgettext("arcade", "key", "Right Click"), dgettext("arcade", "Secondary fire")},
      use: {"Tab", dgettext("arcade", "Use / interact")},
      jump: {dpgettext("arcade", "key", "Space"), dgettext("arcade", "Jump")},
      duck: {dpgettext("arcade", "key", "Ctrl"), dgettext("arcade", "Duck (hold)")},
      walk: {dpgettext("arcade", "key", "Shift"), dgettext("arcade", "Walk (hold)")},
      reload: {"R", dgettext("arcade", "Reload")},
      weapons: {"1–5", dgettext("arcade", "Weapon category")},
      last_weapon: {"Q", dgettext("arcade", "Last weapon used")},
      flashlight: {"F", dgettext("arcade", "Flashlight toggle")},
      save: {"F6 / F7", dgettext("arcade", "Quicksave / quickload")},
      menu: {dpgettext("arcade", "key", "Esc"), dgettext("arcade", "Menu")}
    ]
  end

  @doc "ScummVM's point-and-click adventures."
  @spec scummvm() :: keyword(row())
  def scummvm do
    [
      walk:
        {dpgettext("arcade", "key", "Left Click"),
         dgettext("arcade", "Walk / interact with object")},
      examine: {dpgettext("arcade", "key", "Right Click"), dgettext("arcade", "Examine object")},
      save: {"F5", dgettext("arcade", "Save / load game")},
      skip_cutscene: {dpgettext("arcade", "key", "Esc"), dgettext("arcade", "Skip cutscene")},
      pause: {dpgettext("arcade", "key", "Space"), dgettext("arcade", "Pause game")},
      skip_line: {".", dgettext("arcade", "Skip dialogue line")}
    ]
  end
end
