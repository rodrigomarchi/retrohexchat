/**
 * Hex Sudoku — the game's constants. A one-player game never goes on the
 * wire, so this holds no schema: only the levels and the numbers, by name.
 *
 * Time is 60 Hz ticks; positions are the canvas's pixels.
 *
 * @module games/hex_sudoku/protocol
 */

import { WIN_EVENT } from "../core/solo/phases.js";

/**
 * Each catalogue id's grid: the level of the hardest technique it needs
 * (`solver.js`), and how many squares it gives, at least and at most. The
 * level is the technique's; the counts only keep the grids in the range a
 * level's grids fall in, so a hard grid is found in a few dozen tries at most.
 */
export const LEVEL = Object.freeze({
  hex_sudoku: Object.freeze({ level: 1, givens: Object.freeze([36, 42]), weight: 1 }),
  hex_sudoku_medium: Object.freeze({ level: 2, givens: Object.freeze([26, 35]), weight: 2 }),
  hex_sudoku_hard: Object.freeze({ level: 3, givens: Object.freeze([22, 29]), weight: 4 }),
});

/**
 * A win's points: `NUMERATOR` / its ticks, never counting fewer than
 * `MIN_TICKS` (a minute): 1 min is 10,000, 10 min is 1,000. Giving up scores
 * nothing.
 */
export const POINTS = Object.freeze({ NUMERATOR: 36_000_000, MIN_TICKS: 3_600 });

/**
 * The most a game can score, a hard grid won in a minute (its weight). The
 * server refuses more, each level its own.
 */
export const CEILING = (POINTS.NUMERATOR / POINTS.MIN_TICKS) * 4;

/** What the clock adds, in ticks: half a minute for a wrong digit, a minute for a hint. */
export const PENALTY = Object.freeze({ MISTAKE: 1_800, HINT: 3_600 });

/** Three hours on the clock: a game still open then ends, with nothing scored. */
export const SAFETY_TICKS = 3 * 60 * 60 * 60;

/** How many moves back an undo reaches. */
export const UNDO_DEPTH = 200;

/** What happened in a tick, one bit each: the sounds (by name) and the effects read them. */
export const EVENT = Object.freeze({
  PLACE: 1,
  NOTE: 2,
  ERASE: 4,
  MISTAKE: 8,
  COMPLETE: 16,
  HINT: 32,
  UNDO: 64,
  PENCIL: 128,
  WIN: WIN_EVENT,
});

/**
 * Where the game's pictures are served, with the version of their description
 * (`assets/art/sudoku/build_tiles.py` writes it), so a new atlas is never read
 * from an old cache.
 */
export const TILES_URL = "/images/games/sudoku/tiles.json?vsn=0784a1139ed8";
