import { describe, expect, it } from "vitest";
import { createRng } from "../../../../js/lib/games/core/rng.js";
import { PHASE } from "../../../../js/lib/games/core/solo/phases.js";
import { keyDown, keyUp } from "../../../../js/lib/games/hex_blocks/gestures.js";
import {
  act,
  createInitialState,
  finalScore,
  step,
} from "../../../../js/lib/games/hex_blocks/physics.js";
import { createHexBlocksPlayer, PLAYER_KEYS } from "../../../../js/lib/games/hex_blocks/player.js";
import { MODE } from "../../../../js/lib/games/hex_blocks/protocol.js";

/**
 * A match played by the computer player through its keys, as the autopilot
 * presses them: each key down or up becomes the game's action, played in the
 * tick, before gravity.
 */
function playMatch(gameId, seed, difficulty = "hard", maxTicks = 60 * 60 * 10) {
  const bag = createRng(seed).fork("bag").next;
  const player = createHexBlocksPlayer({ difficulty });
  const held = new Set();
  let state = { ...createInitialState(MODE[gameId], bag), phase: PHASE.PLAYING };
  let ticks = 0;
  while (state.phase === PHASE.PLAYING && ticks < maxTicks) {
    const want = player.nextInputs({ state });
    const actions = [];
    for (const name of Object.keys(PLAYER_KEYS)) {
      const key = PLAYER_KEYS[name][0];
      if (want[name] && !held.has(name)) {
        held.add(name);
        actions.push(keyDown({ key, repeat: false }));
      } else if (!want[name] && held.has(name)) {
        held.delete(name);
        actions.push(keyUp({ key }));
      }
    }
    for (const action of actions) if (action) state = act(state, action, bag);
    state = step(state, bag);
    ticks++;
  }
  return { state, ticks, score: finalScore(state) };
}

describe("Hex Blocks' computer player", () => {
  it("wins a Sprint: forty rows before the stack tops out", () => {
    for (const seed of [1, 2, 3]) {
      const { state } = playMatch("hex_blocks_sprint", seed);
      expect(state.won).toBe(true);
      expect(state.lines).toBeGreaterThanOrEqual(40);
    }
  }, 120_000);

  it("takes its time when asked for a calmer hand: the same win, slower", () => {
    const quick = playMatch("hex_blocks_sprint", 1, "hard");
    const calm = playMatch("hex_blocks_sprint", 1, "normal");
    expect(calm.state.won).toBe(true);
    expect(calm.ticks).toBeGreaterThan(quick.ticks * 1.5);
    expect(calm.score).toBeLessThan(quick.score);
  }, 120_000);
});
