import { describe, expect, it } from "vitest";
import { PHASE } from "../../../../js/lib/games/core/solo/phases.js";
import { interpret } from "../../../../js/lib/games/hex_freecell/gestures.js";
import { act, createInitialState, step } from "../../../../js/lib/games/hex_freecell/physics.js";
import {
  createHexFreeCellPlayer,
  settled,
  solve,
} from "../../../../js/lib/games/hex_freecell/player.js";
import { applyMove, won } from "../../../../js/lib/games/hex_freecell/rules.js";

/** A generator for a deal: the same seed deals the same cards. */
function seeded(seed) {
  let s = seed >>> 0 || 1;
  return () => {
    s ^= s << 13;
    s >>>= 0;
    s ^= s >> 17;
    s ^= s << 5;
    s >>>= 0;
    return s / 4294967296;
  };
}

/** What a gesture of the player's does, through the game's own reading of it. */
function gestured(state, gesture) {
  if (gesture.tap) return interpret(state.table, null, { type: "tap", ...gesture.tap }).action;
  const { drag } = interpret(state.table, null, { type: "dragStart", ...gesture.drag.from });
  return interpret(state.table, drag, { type: "drop", ...gesture.drag.to }).action;
}

describe("Hex FreeCell's computer player", () => {
  it("works a deal out: its moves, played in turn, win", () => {
    const { table } = createInitialState(seeded(5));
    const moves = solve(table);
    expect(moves).not.toBeNull();
    const end = moves.reduce((t, move) => settled(applyMove(t, move)), settled(table));
    expect(won(end)).toBe(true);
  });

  it("wins deals on the table with gestures the table always takes", () => {
    for (const seed of [1, 2, 3, 4, 5, 6]) {
      const player = createHexFreeCellPlayer();
      let state = { ...createInitialState(seeded(seed)), phase: PHASE.PLAYING };
      for (let i = 0; i < 3000 && state.phase === PHASE.PLAYING; i++) {
        const gesture = player.nextGesture({ state });
        if (gesture) {
          const action = gestured(state, gesture);
          expect(action?.type).toBe("move");
          state = act(state, action);
        }
        for (let k = 0; k < 12; k++) state = step(state);
      }
      for (let k = 0; k < 6000 && state.phase === PHASE.AUTO_FINISH; k++) state = step(state);
      expect(state.won).toBe(true);
    }
  }, 60_000);

  it("stops when it finds no way, as a player who sees none would", () => {
    const { table } = createInitialState(seeded(9));
    const player = createHexFreeCellPlayer({ budget: 0 });
    const state = { phase: PHASE.PLAYING, table: settled(table), clock: { started: true } };
    expect(player.nextGesture({ state })).toBeNull();
  });
});
