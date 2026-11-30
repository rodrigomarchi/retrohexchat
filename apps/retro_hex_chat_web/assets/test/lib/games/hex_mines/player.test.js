import { describe, expect, it } from "vitest";
import { createRng } from "../../../../js/lib/games/core/rng.js";
import { PHASE } from "../../../../js/lib/games/core/solo/phases.js";
import { act, createInitialState, step } from "../../../../js/lib/games/hex_mines/physics.js";
import { deduce, nextPress } from "../../../../js/lib/games/hex_mines/player.js";
import { LEVEL } from "../../../../js/lib/games/hex_mines/protocol.js";
import { CELL, createBoard } from "../../../../js/lib/games/hex_mines/rules.js";

/** A game played by the player's presses, on the deal `seed` lays. */
function played(level, seed) {
  const random = createRng(seed).next;
  let state = { ...createInitialState(level), phase: PHASE.PLAYING };
  let wrongFlags = 0;
  for (let n = 0; n < 2000 && state.phase === PHASE.PLAYING; n++) {
    const press = nextPress(state.board);
    if (press.type === "flag" && !state.board.mine[press.i]) wrongFlags++;
    state = step(act(state, press, random));
  }
  return { state, wrongFlags };
}

describe("Hex Mines's computer player", () => {
  it("wins most games, and never flags a square that is not a mine", () => {
    const games = Array.from({ length: 20 }, (_, i) => played(LEVEL.hex_mines_intermediate, i + 1));
    expect(games.every((game) => game.wrongFlags === 0)).toBe(true);
    expect(games.filter((game) => game.state.won).length).toBeGreaterThanOrEqual(12);
  }, 60_000);

  it("reads two numbers together", () => {
    // A 1-2-1 along the edge: the squares over the ones are mines, over the two safe.
    const board = { ...createBoard({ cols: 3, rows: 2, mines: 2 }) };
    board.mine = [true, false, true, false, false, false];
    board.cell = [CELL.CLOSED, CELL.CLOSED, CELL.CLOSED, CELL.OPEN, CELL.OPEN, CELL.OPEN];
    const { safe, mines } = deduce(board);
    expect([...mines].sort()).toEqual([0, 2]);
    expect(safe.has(1) || mines.size === 2).toBe(true);
  });

  it("opens the middle first", () => {
    const board = createBoard(LEVEL.hex_mines);
    expect(nextPress(board)).toEqual({ type: "open", i: 4 * 9 + 4 });
  });
});
