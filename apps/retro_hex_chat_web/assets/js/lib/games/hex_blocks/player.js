/**
 * Hex Blocks' computer player, for the autopilot: it plays as a good player
 * does, through the same keys. When a piece comes in it tries every way of
 * setting it down — each turn, each column it can slide to, and the piece
 * held instead — in the game's own rules, and keeps the one that leaves the
 * well lowest and flattest, with the fewest hexagons buried under others and
 * the most rows cleared. Then it turns the piece, slides it there and drops
 * it, a key at a time, as a hand would.
 *
 * It is not part of the game: only the e2e server's pages load it, to film a
 * match (`engine_loader.js`).
 *
 * @module games/hex_blocks/player
 */

import { PHASE } from "../core/solo/phases.js";
import { COLS, ROWS } from "./protocol.js";
import { cellsOf, clearLines, landing, lock, rotate, shift, spawn } from "./rules.js";

/** The keys it presses, by the move each makes (`gestures.js`). */
export const PLAYER_KEYS = Object.freeze({
  left: ["ArrowLeft"],
  right: ["ArrowRight"],
  turn_cw: ["x"],
  turn_ccw: ["z"],
  drop: [" "],
  hold: ["c"],
});

const NONE = Object.freeze(
  Object.fromEntries(Object.keys(PLAYER_KEYS).map((name) => [name, false])),
);

/**
 * Ticks between two presses — a key goes down, comes up, and the next
 * follows — by how quick a hand the page asked for.
 */
export const PACE = Object.freeze({ easy: 12, normal: 8, hard: 4 });

/** What it weighs in a well, each per unit (Dellacherie's features). */
const WEIGHT = Object.freeze({
  height: -4.5,
  rows: 3.4,
  rowTransitions: -3.2,
  columnTransitions: -9.3,
  holes: -7.9,
  wells: -3.4,
});

const at = (cells, c, r) => (c < 0 || c >= COLS || r >= ROWS ? 1 : r < 0 ? 0 : cells[r * COLS + c]);

/** How a well with a piece just set in it looks to a player: the less said against it, the better. */
export function worth(before, piece) {
  const set = lock(before, piece);
  const { well, lines } = clearLines(set);
  const cells = well.cells;
  // How high the piece came to rest, from the floor, after its rows went.
  const rows = cellsOf(piece).map(([, r]) => r);
  const height = ROWS - (Math.min(...rows) + Math.max(...rows)) / 2;
  let rowTransitions = 0;
  let columnTransitions = 0;
  let holes = 0;
  let wells = 0;
  for (let r = 0; r < ROWS; r++) {
    for (let c = -1; c < COLS; c++) {
      if (Boolean(at(cells, c, r)) !== Boolean(at(cells, c + 1, r))) rowTransitions++;
    }
  }
  for (let c = 0; c < COLS; c++) {
    let covered = false;
    let depth = 0;
    for (let r = 0; r <= ROWS; r++) {
      const full = Boolean(at(cells, c, r));
      if (r > 0 && full !== Boolean(at(cells, c, r - 1))) columnTransitions++;
      if (full) covered = true;
      else if (r < ROWS && covered) holes++;
      // A gap both neighbours stand over: a well, deeper the worse.
      if (r < ROWS && !full && at(cells, c - 1, r) && at(cells, c + 1, r)) wells += ++depth;
      else depth = 0;
    }
  }
  return (
    WEIGHT.height * height +
    WEIGHT.rows * lines.length +
    WEIGHT.rowTransitions * rowTransitions +
    WEIGHT.columnTransitions * columnTransitions +
    WEIGHT.holes * holes +
    WEIGHT.wells * wells
  );
}

/**
 * Every way of setting `piece` down from where it is: turned 0 to 5 sixths
 * (the shorter way round), then slid along to each column it reaches, then
 * dropped. Each with the presses that make it and how good the well is after.
 */
export function placements(well, piece) {
  const found = [];
  for (let t = 0; t < 6; t++) {
    const dir = t <= 3 ? 1 : -1;
    const turns = t <= 3 ? t : 6 - t;
    let turned = piece;
    for (let i = 0; i < turns && turned; i++) turned = rotate(well, turned, dir);
    if (!turned) continue;
    const turnKeys = Array(turns).fill(dir === 1 ? "turn_cw" : "turn_ccw");
    for (const side of [0, -1, 1]) {
      let slid = turned;
      let slides = 0;
      while (slid) {
        if (side !== 0 || slides === 0) {
          const name = side === -1 ? "left" : "right";
          const keys = [...turnKeys, ...Array(slides).fill(name), "drop"];
          const landed = landing(well, slid);
          found.push({ keys, landed, worth: worth(well, landed) });
        }
        if (side === 0) break;
        slid = shift(well, slid, side);
        slides++;
      }
    }
  }
  return found;
}

const best = (options) => options.reduce((a, b) => (b.worth > a.worth ? b : a));

/** The presses for the piece in play: its best place, or hold first when the other piece goes better. */
export function plan(state) {
  const here = best(placements(state.well, state.piece));
  if (!state.canHold) return here.keys;
  const other = state.held ?? state.queue[0];
  const instead = best(placements(state.well, spawn(other)));
  return instead.worth > here.worth ? ["hold", ...instead.keys] : here.keys;
}

/** Which piece is in play: a new one each lock, and each hold. */
const pieceId = (state) => `${state.landed?.n ?? 0}:${state.held}:${state.canHold}`;

/**
 * @param {{ difficulty?: string }} [options] - how quick its hand is (`PACE`), the quickest unnamed
 * @returns {{ keys: object, nextInputs: (observed: { state: object }) => object }}
 */
export function createHexBlocksPlayer({ difficulty } = {}) {
  const pace = PACE[difficulty] ?? PACE.hard;
  let id = null;
  let presses = [];
  let wait = 0;

  return {
    keys: PLAYER_KEYS,
    nextInputs({ state }) {
      if (!state || state.phase !== PHASE.PLAYING || !state.piece) {
        id = null;
        return NONE;
      }
      if (wait > 0) {
        wait--;
        return NONE;
      }
      const now = pieceId(state);
      if (now !== id) {
        id = now;
        presses = plan(state);
      }
      const press = presses.shift();
      if (!press) return NONE;
      // A hold brings another piece in: it is planned afresh once it shows.
      if (press === "hold") presses = [];
      wait = pace - 1;
      return { ...NONE, [press]: true };
    },
  };
}
