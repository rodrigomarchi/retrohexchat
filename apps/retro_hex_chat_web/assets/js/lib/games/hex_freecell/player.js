/**
 * Hex FreeCell's computer player, for the autopilot. Every card of FreeCell
 * lies face up, so it plays as a strong player does: it works the deal out
 * before its first move — a best-first search over the game's own rules,
 * the cards that go up by themselves going up in it as they do on the table
 * — and then plays that solution with the same taps and drags a hand makes.
 * When the table is not what its plan expects, it works the rest out again.
 *
 * It is not part of the game: only the e2e server's pages load it, to film a
 * match (`engine_loader.js`).
 *
 * @module games/hex_freecell/player
 */

import { isRed, rankOf } from "../core/cards.js";
import { PHASE } from "../core/solo/phases.js";
import { bestDestination } from "./gestures.js";
import { hitTest, layout, sourcePlace } from "./layout.js";
import { applyMove, canMove, isRun, nextSafeMove, won } from "./rules.js";

/** How many tables the search looks at before it gives up. */
const BUDGET = 150_000;
/** Ticks it thinks between two moves: a person's pace, not a solver's. */
const PAUSE = 70;

/** The table with every card that goes up by itself gone up, as the game does. */
export function settled(table) {
  let next = table;
  for (let move = nextSafeMove(next); move; move = nextSafeMove(next)) {
    next = applyMove(next, move);
  }
  return next;
}

/** A table's name, the same however its cells and columns are ordered. */
function keyOf(table) {
  const cells = table.cells
    .filter((card) => card !== null)
    .sort((a, b) => a - b)
    .join(",");
  const columns = table.columns.map((column) => column.join(",")).sort();
  return `${cells}|${columns.join("/")}|${table.foundations.map((p) => p.length).join(",")}`;
}

/** How far from won a table looks: lower is nearer. */
function distance(table) {
  const up = table.foundations.reduce((sum, pile) => sum + pile.length, 0);
  let buried = 0;
  for (const column of table.columns) {
    // A card lying on a lower card of the same suit, or out of sequence, is in the way.
    for (let i = 1; i < column.length; i++) {
      const below = column[i - 1];
      const card = column[i];
      if (!(rankOf(card) === rankOf(below) - 1 && isRed(card) !== isRed(below))) buried++;
    }
    // The lowest card of each column, and how deep it lies.
    let low = Infinity;
    let depth = 0;
    column.forEach((card, i) => {
      if (rankOf(card) < low) {
        low = rankOf(card);
        depth = column.length - 1 - i;
      }
    });
    if (column.length) buried += depth * 0.5;
  }
  const filled = table.cells.filter((card) => card !== null).length;
  const empty = table.columns.filter((column) => column.length === 0).length;
  return (52 - up) * 3 + buried * 2 + filled - empty;
}

/** The moves worth trying from a table: whole runs, one empty cell, one empty column. */
function* candidates(table) {
  const firstCell = table.cells.indexOf(null);
  const firstEmpty = table.columns.findIndex((column) => column.length === 0);
  const sources = table.cells
    .map((card, cell) => (card === null ? null : { pile: "cell", cell }))
    .filter(Boolean);
  table.columns.forEach((column, col) => {
    for (let index = column.length - 1; index >= 0; index--) {
      if (!isRun(column.slice(index))) break;
      sources.push({ pile: "column", col, index });
    }
  });
  for (const from of sources) {
    const card =
      from.pile === "cell" ? table.cells[from.cell] : table.columns[from.col][from.index];
    const one = from.pile === "cell" || from.index === table.columns[from.col].length - 1;
    if (one) {
      const up = { from, to: { pile: "foundation", suit: Math.floor(card / 13) } };
      if (canMove(table, up)) yield up;
    }
    for (let col = 0; col < table.columns.length; col++) {
      if (table.columns[col].length === 0) continue;
      const move = { from, to: { pile: "column", col } };
      if (canMove(table, move)) yield move;
    }
    if (firstEmpty >= 0) {
      // A whole column gains nothing in another empty one.
      const whole = from.pile === "column" && from.index === 0;
      const move = { from, to: { pile: "column", col: firstEmpty } };
      if (!whole && canMove(table, move)) yield move;
    }
    if (one && from.pile === "column" && firstCell >= 0) {
      yield { from, to: { pile: "cell", cell: firstCell } };
    }
  }
}

/** A min-heap of search nodes, by their `f`. */
function heap() {
  const items = [];
  const up = (i) => {
    while (i > 0) {
      const parent = (i - 1) >> 1;
      if (items[parent].f <= items[i].f) return;
      [items[parent], items[i]] = [items[i], items[parent]];
      i = parent;
    }
  };
  const down = (i) => {
    for (;;) {
      const l = 2 * i + 1;
      const r = l + 1;
      let m = i;
      if (l < items.length && items[l].f < items[m].f) m = l;
      if (r < items.length && items[r].f < items[m].f) m = r;
      if (m === i) return;
      [items[m], items[i]] = [items[i], items[m]];
      i = m;
    }
  };
  return {
    push(item) {
      items.push(item);
      up(items.length - 1);
    },
    pop() {
      const top = items[0];
      const last = items.pop();
      if (items.length) {
        items[0] = last;
        down(0);
      }
      return top;
    },
    get size() {
      return items.length;
    },
  };
}

/**
 * The moves that win from `table` (each one played on the table the last
 * left, once the cards that go up by themselves have), or null when the
 * search runs out first.
 * @param {object} table
 * @param {number} [budget]
 * @returns {object[] | null}
 */
export function solve(table, budget = BUDGET) {
  const start = settled(table);
  if (won(start)) return [];
  const seen = new Set([keyOf(start)]);
  const open = heap();
  open.push({ table: start, path: [], f: distance(start) });
  for (let looked = 0; open.size > 0 && looked < budget; looked++) {
    const node = open.pop();
    for (const move of candidates(node.table)) {
      const moved = applyMove(node.table, move);
      if (!moved) continue;
      const next = settled(moved);
      const path = [...node.path, move];
      if (won(next)) return path;
      const key = keyOf(next);
      if (seen.has(key)) continue;
      seen.add(key);
      open.push({ table: next, path, f: distance(next) + path.length * 0.5 });
    }
  }
  return null;
}

/** A point on the canvas that lands on `wanted` (`layout.hitTest`). */
function pointOn(table, rect, wanted) {
  const lands = (x, y) => {
    const hit = hitTest(table, x, y);
    return hit && Object.entries(wanted).every(([key, value]) => hit[key] === value);
  };
  const cx = Math.round(rect.x + rect.w / 2);
  for (let dy = 2; dy < rect.h; dy += 2) {
    if (lands(cx, Math.round(rect.y + dy))) return { x: cx, y: Math.round(rect.y + dy) };
  }
  return null;
}

/** The gesture that makes `move` on `table`: a tap where the game's tap does it, else a drag. */
function gestureFor(table, move) {
  const places = layout(table);
  const source = sourcePlace(places, move.from);
  if (!source) return null;
  const grab = pointOn(table, source, move.from);
  if (!grab) return null;
  const tap = bestDestination(table, move.from);
  const same =
    tap &&
    tap.to.pile === move.to.pile &&
    (tap.to.pile === "foundation"
      ? tap.to.suit === move.to.suit
      : tap.to.pile === "cell"
        ? tap.to.cell === move.to.cell
        : tap.to.col === move.to.col);
  if (same) return { tap: grab };
  const target =
    move.to.pile === "foundation"
      ? places.foundations[move.to.suit]
      : move.to.pile === "cell"
        ? places.cells[move.to.cell]
        : (places.columns[move.to.col].cards.at(-1) ?? places.columns[move.to.col].slot);
  return {
    drag: {
      from: grab,
      to: { x: target.x + (grab.x - source.x), y: target.y + (grab.y - source.y) },
    },
  };
}

/**
 * @param {{ budget?: number }} [options]
 * @returns {{ nextGesture: (observed: { state: object }) => object | null }}
 */
export function createHexFreeCellPlayer({ budget = BUDGET } = {}) {
  let plan = null;
  let expected = null;
  let given = false;

  return {
    pause: PAUSE,
    nextGesture({ state }) {
      if (!state || state.phase !== PHASE.PLAYING) return null;
      const table = state.table;
      // A card still to go up by itself: wait for it — or, before the first
      // move has started the clock (and the cards going up), send it up.
      if (settled(table) !== table) {
        return state.clock.started ? null : gestureFor(table, nextSafeMove(table));
      }
      if (!plan || !expected || keyOf(table) !== expected) {
        if (given) return null;
        plan = solve(table, budget);
        if (!plan) {
          // No way found: the player stops, as one who sees none would.
          given = true;
          return null;
        }
      }
      const move = plan.shift();
      if (!move) return null;
      if (!canMove(table, move)) {
        plan = null;
        return null;
      }
      expected = keyOf(settled(applyMove(table, move)));
      return gestureFor(table, move);
    },
  };
}
