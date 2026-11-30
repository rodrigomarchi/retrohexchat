/**
 * Hex Solitaire's computer player, for the autopilot: it plays Klondike the
 * way a careful person does, with the same taps and drags. Cards go up to the
 * foundations while that is safe; a run moves when it turns a hidden card
 * over, or frees a card for a foundation; the waste's card goes where it
 * fits; else the stock turns. A deal it can no longer move on, it leaves.
 *
 * It is not part of the game: only the e2e server's pages load it, to film a
 * match (`engine_loader.js`).
 *
 * @module games/hex_solitaire/player
 */

import { isRed, rankOf, suitOf } from "../core/cards.js";
import { contains } from "../core/pointer.js";
import { PHASE } from "../core/solo/phases.js";
import { bestDestination } from "./gestures.js";
import { hitTest, layout, sourcePlace } from "./layout.js";
import { COLUMNS } from "./protocol.js";
import { canMove } from "./rules.js";

const sameTo = (a, b) =>
  a.pile === b.pile && (a.pile === "foundation" ? a.suit === b.suit : a.col === b.col);

/**
 * Whether a card can go up without leaving a lower card of the other colour
 * stranded: aces and twos always, others once both foundations of the other
 * colour are no more than one below.
 */
function safeUp(table, card) {
  const rank = rankOf(card);
  if (rank <= 2) return true;
  const others = [0, 1, 2, 3].filter((suit) => isRed(suit * 13) !== isRed(card));
  return others.every((suit) => table.foundations[suit].length >= rank - 1);
}

/** Every move the rules allow on this table. */
function legalMoves(table) {
  const moves = [];
  const add = (move) => canMove(table, move) && moves.push(move);
  const sources = [];
  if (table.waste.length) sources.push({ pile: "waste" });
  table.tableau.forEach((column, col) => {
    column.up.forEach((_, index) => sources.push({ pile: "tableau", col, index }));
  });
  for (const from of sources) {
    for (let suit = 0; suit < 4; suit++) add({ from, to: { pile: "foundation", suit } });
    for (let col = 0; col < COLUMNS; col++) add({ from, to: { pile: "tableau", col } });
  }
  return moves;
}

const cardOf = (table, from) =>
  from.pile === "waste" ? table.waste.at(-1) : table.tableau[from.col].up[from.index];

/** How much a move is worth, or null for one not worth making. */
function worth(table, move) {
  const { from, to } = move;
  const card = cardOf(table, from);
  if (to.pile === "foundation") return safeUp(table, card) ? 100 : 30;
  const empty = (col) => table.tableau[col].up.length + table.tableau[col].down.length === 0;
  if (from.pile === "waste") {
    // A king to an empty column only from the waste, where it does good.
    return rankOf(card) === 13 && empty(to.col) ? 55 : 50;
  }
  const column = table.tableau[from.col];
  if (from.index === 0) {
    // A whole run moved: worth it only when it turns a hidden card over.
    if (column.down.length === 0) return null;
    if (empty(to.col) && rankOf(card) !== 13) return null;
    return 80 + column.down.length;
  }
  // Part of a run moved: worth it when the card it leaves on top goes up.
  const below = column.up[from.index - 1];
  const up = { from: { pile: "tableau", col: from.col, index: from.index - 1 } };
  const freed = canMove(
    {
      ...table,
      tableau: table.tableau.map((c, i) =>
        i === from.col ? { ...c, up: c.up.slice(0, from.index) } : c,
      ),
    },
    { ...up, to: { pile: "foundation", suit: suitOf(below) } },
  );
  return freed && safeUp(table, below) ? 70 : null;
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

/** Where on the canvas the cards a move takes are picked up. */
function grabPoint(table, places, from) {
  const rect = sourcePlace(places, from);
  if (!rect) return null;
  return pointOn(table, rect, from.pile === "waste" ? { pile: "waste" } : from);
}

/** Where a drag drops the cards it holds for them to land on `to`. */
function dropPoint(places, to, grab, from) {
  const source = sourcePlace(places, from);
  const target =
    to.pile === "foundation"
      ? places.foundations[to.suit]
      : (places.columns[to.col].cards.at(-1) ?? places.columns[to.col].slot);
  return { x: target.x + (grab.x - source.x), y: target.y + (grab.y - source.y) };
}

/**
 * @returns {{ nextGesture: (observed: { state: object }) => object | null }}
 */
export function createHexSolitairePlayer() {
  // Turns of the stock since a card last moved: past a whole round of them
  // with nothing done, the deal is stuck.
  let idleTurns = 0;

  return {
    nextGesture({ state }) {
      if (!state || state.phase !== PHASE.PLAYING) return null;
      const table = state.table;
      const places = layout(table);

      const choices = legalMoves(table)
        .map((move) => ({ move, value: worth(table, move) }))
        .filter((choice) => choice.value !== null)
        .sort((a, b) => b.value - a.value);
      const best = choices[0];
      // Any move beats turning the stock; the best one first, an unsafe card
      // going up only when nothing better is on the table.
      if (best) {
        idleTurns = 0;
        const { move } = best;
        const grab = grabPoint(table, places, move.from);
        if (!grab) return null;
        const tap = bestDestination(table, move.from);
        if (tap && sameTo(tap.to, move.to)) return { tap: grab };
        return { drag: { from: grab, to: dropPoint(places, move.to, grab, move.from) } };
      }

      const round = Math.ceil((table.stock.length + table.waste.length) / table.mode) + 1;
      // A round of the deck with nothing played turns up the same cards in
      // the same order: one round more would only cost points.
      if (idleTurns > round) return null;
      if (table.stock.length === 0 && table.waste.length === 0) return null;
      idleTurns++;
      const stock = places.stock;
      if (!contains(stock, stock.x + stock.w / 2, stock.y + stock.h / 2)) return null;
      return {
        tap: { x: Math.round(stock.x + stock.w / 2), y: Math.round(stock.y + stock.h / 2) },
      };
    },
  };
}
