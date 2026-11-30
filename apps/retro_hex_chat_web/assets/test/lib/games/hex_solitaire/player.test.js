import { describe, expect, it } from "vitest";
import { PHASE } from "../../../../js/lib/games/core/solo/phases.js";
import { interpret } from "../../../../js/lib/games/hex_solitaire/gestures.js";
import { act, createInitialState, step } from "../../../../js/lib/games/hex_solitaire/physics.js";
import { createHexSolitairePlayer } from "../../../../js/lib/games/hex_solitaire/player.js";
import { MODE } from "../../../../js/lib/games/hex_solitaire/protocol.js";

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

/** What a gesture of the player's does on the table, through the game's own reading of it. */
function gestured(state, gesture) {
  if (gesture.tap) return interpret(state.table, null, { type: "tap", ...gesture.tap }).action;
  const { drag } = interpret(state.table, null, { type: "dragStart", ...gesture.drag.from });
  return interpret(state.table, drag, { type: "drop", ...gesture.drag.to }).action;
}

/** A deal played by the player until it wins or leaves it; what it did on the way. */
function played(seed, mode = MODE.DRAW1) {
  const player = createHexSolitairePlayer();
  let state = { ...createInitialState(seeded(seed), mode), phase: PHASE.PLAYING };
  let refused = 0;
  let left = false;
  for (let i = 0; i < 3000 && state.phase === PHASE.PLAYING; i++) {
    const gesture = player.nextGesture({ state });
    if (!gesture) {
      left = true;
      break;
    }
    const action = gestured(state, gesture);
    if (!action || action.type === "refuse" || action.type === "return") refused++;
    if (action) state = act(state, action);
    state = step(state);
  }
  for (let i = 0; i < 4000 && state.phase === PHASE.AUTO_FINISH; i++) state = step(state);
  return { state, refused, left };
}

describe("Hex Solitaire's computer player", () => {
  it("plays deals with gestures the table always takes, and wins some", () => {
    const deals = Array.from({ length: 40 }, (_, i) => played(i + 1));
    expect(deals.every((deal) => deal.refused === 0)).toBe(true);
    expect(deals.filter((deal) => deal.state.won).length).toBeGreaterThanOrEqual(3);
  }, 60_000);

  it("taps an ace on top of a column straight up", () => {
    const state = { ...createInitialState(seeded(1), MODE.DRAW1), phase: PHASE.PLAYING };
    const table = structuredClone(state.table);
    table.tableau[3] = { down: [], up: [13] }; // the ace of the second suit
    const gesture = createHexSolitairePlayer().nextGesture({ state: { ...state, table } });
    const action = gestured({ ...state, table }, gesture);
    expect(gesture.tap).toBeDefined();
    expect(action).toMatchObject({ type: "move", move: { to: { pile: "foundation", suit: 1 } } });
  });

  it("leaves a deal it can no longer move on, after turning the stock round", () => {
    const lost = Array.from({ length: 40 }, (_, i) => played(i + 1)).filter(
      ({ state }) => !state.won,
    );
    expect(lost.length).toBeGreaterThan(0);
    for (const { state, left } of lost) {
      expect(left).toBe(true);
      expect(state.phase).toBe(PHASE.PLAYING);
    }
  }, 60_000);
});
