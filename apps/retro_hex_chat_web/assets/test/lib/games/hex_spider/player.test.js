import { describe, expect, it } from "vitest";
import { PHASE } from "../../../../js/lib/games/core/solo/phases.js";
import { interpret } from "../../../../js/lib/games/hex_spider/gestures.js";
import { act, createInitialState, step } from "../../../../js/lib/games/hex_spider/physics.js";
import { createHexSpiderPlayer } from "../../../../js/lib/games/hex_spider/player.js";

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

/** A game played by the player until it ends or the player stops. */
function played(seed, suits) {
  const player = createHexSpiderPlayer();
  let state = { ...createInitialState(seeded(seed), suits), phase: PHASE.PLAYING };
  let refused = 0;
  let left = false;
  for (let i = 0; i < 2000 && state.phase === PHASE.PLAYING; i++) {
    const gesture = player.nextGesture({ state });
    if (!gesture) {
      left = true;
      break;
    }
    const action = gestured(state, gesture);
    if (!action || (action.type !== "move" && action.type !== "deal")) refused++;
    if (action) state = act(state, action);
    state = step(state);
  }
  return { state, refused, left };
}

describe("Hex Spider's computer player", () => {
  it("plays one suit with gestures the table always takes, completes suits and wins some", () => {
    const games = Array.from({ length: 12 }, (_, i) => played(i + 1, 1));
    expect(games.every((game) => game.refused === 0)).toBe(true);
    expect(games.some((game) => game.state.won)).toBe(true);
    const suits = games.reduce((sum, game) => sum + game.state.table.foundations.length, 0);
    expect(suits / games.length).toBeGreaterThanOrEqual(3);
  }, 60_000);

  it("ends every game it does not win: no way on, or it stops", () => {
    for (const { state, left } of [1, 2, 3, 4].map((seed) => played(seed, 2))) {
      if (state.won) continue;
      expect(left || state.phase !== PHASE.PLAYING).toBe(true);
    }
  }, 60_000);
});
