/**
 * Hex Mines's computer player, for the autopilot: it plays as a good player
 * does, from the numbers on the board alone. A number whose mines are all
 * found clears the squares around it; one whose closed squares are all mines
 * flags them; two numbers side by side are read together. Only when the
 * numbers say nothing more does it guess — the square least likely to hold a
 * mine. It opens with a tap and flags with the right button, as a hand would.
 *
 * It is not part of the game: only the e2e server's pages load it, to film a
 * match (`engine_loader.js`).
 *
 * @module games/hex_mines/player
 */

import { PHASE } from "../core/solo/phases.js";
import { laidFor } from "../core/solo/view.js";
import { boardPlace, geometryFor, layout } from "./layout.js";
import { CELL, neighbours } from "./rules.js";

/** Ticks it thinks between two presses. */
const PAUSE = 18;

/** What each open number says: the closed squares around it, and how many of them are mines. */
function constraints(board) {
  const found = [];
  board.cell.forEach((cell, i) => {
    if (cell !== CELL.OPEN) return;
    const around = neighbours(board, i);
    const closed = around.filter((n) => board.cell[n] === CELL.CLOSED);
    if (!closed.length) return;
    const flags = around.filter((n) => board.cell[n] === CELL.FLAG).length;
    found.push({ i, closed, mines: count(board, i) - flags });
  });
  return found;
}

/** The number on open square `i`: its mines, from the board the player sees. */
function count(board, i) {
  // An open square's number is the game's own: the mines around it.
  return neighbours(board, i).filter((n) => board.mine[n]).length;
}

/**
 * What the numbers prove: squares that are safe and squares that are mines,
 * each number on its own and every pair whose closed squares overlap.
 */
export function deduce(board) {
  const safe = new Set();
  const mines = new Set();
  const all = constraints(board);
  for (const c of all) {
    if (c.mines === 0) c.closed.forEach((n) => safe.add(n));
    if (c.mines === c.closed.length) c.closed.forEach((n) => mines.add(n));
  }
  if (safe.size || mines.size) return { safe, mines };
  for (const a of all) {
    for (const b of all) {
      if (a === b) continue;
      const inA = new Set(a.closed);
      if (!b.closed.every((n) => inA.has(n))) continue;
      // b's squares lie inside a's: the rest of a holds a's mines less b's.
      const rest = a.closed.filter((n) => !b.closed.includes(n));
      if (!rest.length) continue;
      const left = a.mines - b.mines;
      if (left === 0) rest.forEach((n) => safe.add(n));
      if (left === rest.length) rest.forEach((n) => mines.add(n));
    }
  }
  return { safe, mines };
}

/** The closed square least likely to hold a mine, by the numbers around it, or the board's odds. */
export function bestGuess(board) {
  const closed = board.cell.flatMap((cell, i) => (cell === CELL.CLOSED ? [i] : []));
  const flags = board.cell.filter((cell) => cell === CELL.FLAG).length;
  const odds = (board.mines - flags) / Math.max(1, closed.length);
  const risk = new Map(closed.map((i) => [i, odds]));
  for (const c of constraints(board)) {
    const p = c.mines / c.closed.length;
    for (const n of c.closed) risk.set(n, Math.max(risk.get(n) === odds ? 0 : risk.get(n), p));
  }
  // A corner or an edge, at the same odds, opens more of the board when it is safe.
  const edge = (i) => {
    const x = i % board.cols;
    const y = Math.floor(i / board.cols);
    return (x === 0 || x === board.cols - 1 ? 1 : 0) + (y === 0 || y === board.rows - 1 ? 1 : 0);
  };
  return closed.reduce((best, i) =>
    risk.get(i) < risk.get(best) || (risk.get(i) === risk.get(best) && edge(i) > edge(best))
      ? i
      : best,
  );
}

/** The middle of square `i` on the canvas. */
function centre(laid, i) {
  const place = boardPlace(laid, i);
  return { x: Math.round(place.x + place.w / 2), y: Math.round(place.y + place.h / 2) };
}

/**
 * The next press: a proven mine flagged, a proven square opened, the first
 * press in the middle, or the safest guess.
 * @param {object} board
 * @returns {{ type: "open" | "flag", i: number }}
 */
export function nextPress(board) {
  if (!board.mine) {
    return { type: "open", i: Math.floor(board.rows / 2) * board.cols + (board.cols >> 1) };
  }
  const { safe, mines } = deduce(board);
  const mine = [...mines].find((i) => board.cell[i] === CELL.CLOSED);
  if (mine !== undefined) return { type: "flag", i: mine };
  const open = [...safe].find((i) => board.cell[i] === CELL.CLOSED);
  if (open !== undefined) return { type: "open", i: open };
  return { type: "open", i: bestGuess(board) };
}

/**
 * @returns {{ pause: number, nextGesture: (observed: { state: object, view: object }) => object | null }}
 */
export function createHexMinesPlayer() {
  return {
    pause: PAUSE,
    nextGesture({ state, view }) {
      if (!state || state.phase !== PHASE.PLAYING || !view) return null;
      const { board } = state;
      if (state.mode === "flag") return null;
      const level = { cols: board.cols, rows: board.rows, mines: board.mines };
      const gameId = board.cols === 30 ? "hex_mines_expert" : "hex_mines";
      const laid = layout(level, laidFor(geometryFor(gameId), view));
      const press = nextPress(board);
      const at = centre(laid, press.i);
      return press.type === "flag" ? { tap: at, button: "secondary" } : { tap: at };
    },
  };
}
