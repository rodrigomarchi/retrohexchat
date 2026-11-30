/**
 * Hex Spider's computer player, for the autopilot: it plays as a careful
 * person does, seeing only the cards face up. It looks two moves ahead over
 * the game's own rules and keeps the move that does the most good — a hidden
 * card turned over, a column emptied, a run of one suit grown, a suit
 * completed — never going back to a table it has already had. With nothing
 * worth doing it deals a row, and with nothing left to deal it stops.
 *
 * It is not part of the game: only the e2e server's pages load it, to film a
 * match (`engine_loader.js`).
 *
 * @module games/hex_spider/player
 */

import { faceOf, rankOf, suitOf } from "../core/cards.js";
import { contains } from "../core/pointer.js";
import { PHASE } from "../core/solo/phases.js";
import { bestDestination } from "./gestures.js";
import { hitTest, layout, sourcePlace } from "./layout.js";
import { applyMove, canMove, canPick, dealRow } from "./rules.js";

const rank = (card) => rankOf(faceOf(card));
const suit = (card) => suitOf(faceOf(card));

/** Ticks it thinks between two moves: a person's pace. */
const PAUSE = 30;

/**
 * How far along a table is, from what can be seen of it: suits completed,
 * then hidden cards turned over, then cards lying on one a rank higher of
 * their own suit, then of another. A move is made only when this grows, so
 * no move ever undoes another.
 */
function worth(table) {
  let value = table.foundations.length * 10_000;
  for (const column of table.columns) {
    value -= column.down.length * 100;
    for (let i = 1; i < column.up.length; i++) {
      const below = column.up[i - 1];
      const card = column.up[i];
      if (rank(card) === rank(below) - 1) value += suit(card) === suit(below) ? 10 : 1;
    }
  }
  return value;
}

/** What can be seen of a table: its name, to know a table already had. */
const seenAs = (table) =>
  table.columns.map((c) => `${c.down.length}:${c.up.map(faceOf).join(".")}`).join("|") +
  `#${table.stock.length}/${table.foundations.length}`;

/** The moves worth trying: a run of one suit onto a card one higher, or into an empty column. */
function moves(table) {
  const found = [];
  table.columns.forEach((column, col) => {
    for (let index = column.up.length - 1; index >= 0; index--) {
      const from = { pile: "column", col, index };
      if (!canPick(table, from)) break;
      // A whole column moved gains nothing in another empty one.
      const whole = index === 0 && column.down.length === 0;
      table.columns.forEach((target, to) => {
        const empty = target.up.length === 0 && target.down.length === 0;
        if (empty && whole) return;
        const move = { from, to: { pile: "column", col: to } };
        if (canMove(table, move)) found.push(move);
      });
    }
  });
  return found;
}

/**
 * The best move from `table` and what it is worth, looking `depth` moves
 * ahead; a move that turns a hidden card over ends the look there (what lies
 * under it cannot be seen).
 */
function best(table, depth, visited) {
  let top = { move: null, value: worth(table) };
  for (const move of moves(table)) {
    const result = applyMove(table, move);
    if (!result) continue;
    const key = seenAs(result.state);
    if (visited.has(key)) continue;
    let value = worth(result.state);
    // A move that changes nothing yet may open one that does: looked at
    // again from the table it leaves.
    if (depth > 1 && !result.flipped && value >= worth(table)) {
      visited.add(key);
      value = Math.max(value, best(result.state, depth - 1, visited).value);
      visited.delete(key);
    }
    if (value > top.value) top = { move, value };
  }
  return top;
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

/** The gesture that makes `move`: a tap where the game's tap does it, else a drag. */
function gestureFor(table, move) {
  const places = layout(table);
  const source = sourcePlace(places, move.from);
  if (!source) return null;
  const grab = pointOn(table, source, move.from);
  if (!grab) return null;
  const tap = bestDestination(table, move.from);
  if (tap && tap.to.col === move.to.col) return { tap: grab };
  const column = places.columns[move.to.col];
  const target = column.cards.at(-1) ?? column.slot;
  return {
    drag: {
      from: grab,
      to: { x: target.x + (grab.x - source.x), y: target.y + (grab.y - source.y) },
    },
  };
}

/** A tap on the stock's next deal. */
function dealTap(table) {
  const deal = layout(table).stock.at(-1);
  if (!deal) return null;
  const at = { x: Math.round(deal.x + deal.w / 2), y: Math.round(deal.y + deal.h / 2) };
  return contains(deal, at.x, at.y) ? { tap: at } : null;
}

/**
 * @param {{ depth?: number }} [options]
 * @returns {{ pause: number, nextGesture: (observed: { state: object }) => object | null }}
 */
export function createHexSpiderPlayer({ depth = 2 } = {}) {
  const visited = new Set();

  return {
    pause: PAUSE,
    nextGesture({ state }) {
      if (!state || state.phase !== PHASE.PLAYING) return null;
      const table = state.table;
      visited.add(seenAs(table));
      const choice = best(table, depth, visited);
      if (choice.move && choice.value > worth(table)) {
        const result = applyMove(table, choice.move);
        visited.add(seenAs(result.state));
        return gestureFor(table, choice.move);
      }
      if (dealRow(table)) return dealTap(table);
      // An empty column stops a deal: fill it with the run that is worth least where it is.
      const empty = table.columns.findIndex((c) => c.up.length === 0 && c.down.length === 0);
      if (empty >= 0 && table.stock.length) {
        const fill = moves(table).find((move) => move.to.col === empty);
        if (fill) return gestureFor(table, fill);
      }
      return null;
    },
  };
}
