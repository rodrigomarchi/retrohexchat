/**
 * Hex Sudoku's computer player, for the autopilot: it solves the grid as a
 * person does, by logic alone — the next digit a single shows, after the
 * eliminations it takes to see one (`solver.js` `nextLogicalStep`) — and
 * puts each down as a person would, a tap on its square, then a tap on its
 * key. It never guesses; with nothing left to find, it stops.
 *
 * It is not part of the game: only the e2e server's pages load it, to film a
 * match (`engine_loader.js`).
 *
 * @module games/hex_sudoku/player
 */

import { PHASE } from "../core/solo/phases.js";
import { laidFor } from "../core/solo/view.js";
import { GEOMETRY, layout, squarePlace } from "./layout.js";
import { nextLogicalStep } from "./solver.js";

/** Ticks it thinks between two taps: a person's pace, reading the grid. */
const PAUSE = 40;

const middle = (r) => ({ x: Math.round(r.x + r.w / 2), y: Math.round(r.y + r.h / 2) });

/**
 * @returns {{ pause: number, nextGesture: (observed: { state: object, view: object }) => object | null }}
 */
export function createHexSudokuPlayer() {
  return {
    pause: PAUSE,
    nextGesture({ state, view }) {
      if (!state?.board || state.phase !== PHASE.PLAYING || !view) return null;
      const laid = layout(laidFor(GEOMETRY, view));
      // The pencil writes notes: put it down before a digit.
      if (state.pencil) return { tap: middle(laid.tools.pencil) };
      const step = nextLogicalStep(state.board.values);
      if (!step) return null;
      if (state.selected !== step.i) return { tap: middle(squarePlace(laid, step.i)) };
      return { tap: middle(laid.keys[step.d - 1]) };
    },
  };
}
