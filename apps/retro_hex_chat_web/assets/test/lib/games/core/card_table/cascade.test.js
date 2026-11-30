import { describe, expect, it } from "vitest";
import { createEffects, stepEffects } from "../../../../../js/lib/games/core/card_table/effects.js";
import { PHASE } from "../../../../../js/lib/games/core/solo/phases.js";
import * as effects from "../../../../../js/lib/games/hex_solitaire/effects.js";
import { matchPerTest } from "../../../../support/games/harness.js";

/** A won Klondike table: every card on its foundation. */
const won = () => ({
  mode: 1,
  stock: [],
  waste: [],
  fan: 0,
  tableau: Array.from({ length: 7 }, () => ({ down: [], up: [] })),
  foundations: [0, 1, 2, 3].map((suit) => Array.from({ length: 13 }, (_, r) => suit * 13 + r)),
});

describe("a card table's cascade", () => {
  const play = matchPerTest({ gameId: "hex_solitaire" });

  it("flies its cards off the felt, and is over once they are gone", () => {
    const fx = createEffects({ reduced: false, size: "full" });
    let seed = 1;
    const random = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
    effects.cascadeEffects(fx, won(), 0, random);
    const [cascade] = fx.list;
    const first = { ...cascade.items[0] };

    for (let now = 1; now <= 30; now++) stepEffects(fx, now);
    expect(cascade.items[0].x).not.toBe(first.x);
    expect(cascade.items[0].y).not.toBe(first.y);

    for (let now = 31; now < 5000 && fx.list.length > 0; now++) stepEffects(fx, now);
    expect(fx.list).toEqual([]);
  });

  // The show is the board games' flow: a card table hands it its own stepper,
  // or the cascade's cards are launched and stay where they were.
  it("moves on the real table, through the show after a win", async () => {
    const match = await play({ mode: "solo", seed: 3 });
    const engine = match.engines.host;
    match.advance(500);
    // Every card up but the four kings, face up on the table: the finish is
    // left to the table, then the show.
    const table = won();
    for (let suit = 0; suit < 4; suit++) {
      table.tableau[suit].up = [table.foundations[suit].pop()];
    }
    engine.gameState = {
      ...engine.gameState,
      phase: PHASE.AUTO_FINISH,
      table: { ...engine.gameState.table, ...table },
    };

    match.advance(3_000);
    const cascade = engine.fx.list.find((effect) => effect.kind === "cascade");
    expect(cascade).toBeDefined();
    const launched = cascade.items.filter((item) => item.launch <= engine.frameCount);
    expect(launched.length).toBeGreaterThan(0);
    const foundationsY = Math.min(...launched.map((item) => item.y));
    expect(launched.some((item) => item.y > foundationsY + 20 || item.gone)).toBe(true);
  });
});
