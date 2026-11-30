import { describe, expect, it } from "vitest";
import { createRng } from "../../../../js/lib/games/core/rng.js";
import { PHASE } from "../../../../js/lib/games/core/solo/phases.js";
import { generate } from "../../../../js/lib/games/hex_sudoku/generator.js";
import { interpret } from "../../../../js/lib/games/hex_sudoku/gestures.js";
import { GEOMETRY, layout } from "../../../../js/lib/games/hex_sudoku/layout.js";
import { act, createInitialState, step } from "../../../../js/lib/games/hex_sudoku/physics.js";
import { createHexSudokuPlayer } from "../../../../js/lib/games/hex_sudoku/player.js";
import { LEVEL } from "../../../../js/lib/games/hex_sudoku/protocol.js";
import { nextLogicalStep } from "../../../../js/lib/games/hex_sudoku/solver.js";

/** A grid of `id`'s level played by the player through the game's own taps. */
function played(id, seed, geometry = GEOMETRY.LANDSCAPE) {
  const spec = LEVEL[id];
  const grid = generate(spec, createRng(seed).fork("grid").next);
  const laid = layout(geometry);
  let state = act(
    { ...createInitialState(spec.weight), phase: PHASE.PLAYING },
    { type: "grid", grid },
  );
  const player = createHexSudokuPlayer();
  for (let n = 0; n < 400 && state.phase === PHASE.PLAYING; n++) {
    const gesture = player.nextGesture({ state, view: geometry.view });
    if (!gesture) break;
    state = step(act(state, interpret(laid, { type: "tap", ...gesture.tap }), () => 0.5));
  }
  return state;
}

describe("Hex Sudoku's computer player", () => {
  it("solves a grid of every level by logic alone, with no mistake and no hint", () => {
    for (const id of Object.keys(LEVEL)) {
      const state = played(id, 3);
      expect(state.won).toBe(true);
      expect(state.mistakes).toBe(0);
      expect(state.hints).toBe(0);
    }
  }, 60_000);

  it("plays the table standing up on a phone as well", () => {
    expect(played("hex_sudoku", 5, GEOMETRY.PORTRAIT).won).toBe(true);
  }, 60_000);

  it("finds only digits the solution has", () => {
    const { puzzle, solution } = generate(LEVEL.hex_sudoku_hard, createRng(9).fork("grid").next);
    const values = [...puzzle];
    for (let found = nextLogicalStep(values); found; found = nextLogicalStep(values)) {
      expect(found.d).toBe(solution[found.i]);
      values[found.i] = found.d;
    }
    expect(values).toEqual(solution);
  });
});
