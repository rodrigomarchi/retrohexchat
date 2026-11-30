import { afterEach, describe, expect, it, vi } from "vitest";
import {
  AUTOPILOT_GLOBAL,
  AUTOPILOT_META,
  autopilotRequest,
  createAutopilot,
  createPointerAutopilot,
  reportSeen,
} from "../../../../js/lib/games/core/autopilot.js";
import { matchPerTest } from "../../../support/games/harness.js";

/** A keyboard that writes down every key event it is sent. */
function listeningKeyboard() {
  const target = new EventTarget();
  const heard = [];
  for (const type of ["keydown", "keyup"]) {
    target.addEventListener(type, (event) => heard.push(`${type} ${event.key}`));
  }
  return { target, heard };
}

/** A controller that answers each step with the next of `answers`. */
function scripted(answers) {
  let turn = 0;
  return { nextInputs: () => answers[Math.min(turn++, answers.length - 1)] };
}

/** A page as the e2e server builds it (with the meta), or as any other build does. */
const page = (e2e, request) => ({
  document: { querySelector: (selector) => (e2e && selector === AUTOPILOT_META ? {} : null) },
  ...(request === undefined ? {} : { [AUTOPILOT_GLOBAL]: request }),
});

/** The meta the e2e server prints, on the page the tests run in. */
function builtByTheE2EServer() {
  const meta = document.createElement("meta");
  meta.name = "rhc-autopilot";
  meta.content = "allowed";
  document.head.appendChild(meta);
}

afterEach(() => {
  document.head.querySelector(AUTOPILOT_META)?.remove();
});

describe("autopilotRequest", () => {
  it("is null until the page asks", () => {
    expect(autopilotRequest(page(true))).toBeNull();
    expect(autopilotRequest(page(true, true))).toBeNull();
  });

  it("carries the difficulty the page asked for", () => {
    expect(autopilotRequest(page(true, { difficulty: "hard" }))).toEqual({ difficulty: "hard" });
    expect(autopilotRequest(page(true, { difficulty: 3 }))).toEqual({ difficulty: undefined });
    // A film may name its deal: a whole number above zero, and nothing else.
    expect(autopilotRequest(page(true, { seed: 42 }))).toEqual({ difficulty: undefined, seed: 42 });
    expect(autopilotRequest(page(true, { seed: "42" }))).toEqual({ difficulty: undefined });
    expect(autopilotRequest(page(true, { seed: 0 }))).toEqual({ difficulty: undefined });
  });

  it("is null on a page the e2e server did not build, whatever the page asks", () => {
    expect(autopilotRequest(page(false, { difficulty: "hard" }))).toBeNull();
    expect(autopilotRequest({ [AUTOPILOT_GLOBAL]: { difficulty: "hard" } })).toBeNull();
  });
});

describe("createAutopilot", () => {
  const inputs = { left: ["ArrowLeft", "a"], fire: [" "] };

  it("presses a key once while the AI holds it and lets go when it stops", () => {
    const { target, heard } = listeningKeyboard();
    const pilot = createAutopilot({
      controller: scripted([{ left: true }, { left: true, fire: true }, { fire: true }, {}]),
      inputs,
      observe: () => ({}),
      target,
    });

    for (let i = 0; i < 4; i++) pilot.step();

    expect(heard).toEqual(["keydown ArrowLeft", "keydown  ", "keyup ArrowLeft", "keyup  "]);
    expect(pilot.held()).toEqual([]);
  });

  it("tells `report` what each step was shown", () => {
    const shown = [];
    const pilot = createAutopilot({
      controller: scripted([{}]),
      inputs,
      observe: () => ({ state: { round: shown.length + 1 } }),
      target: listeningKeyboard().target,
      report: (observed) => shown.push(observed.state.round),
    });

    pilot.step();
    pilot.step();

    expect(shown).toEqual([1, 2]);
  });

  it("lets go of every held key on release", () => {
    const { target, heard } = listeningKeyboard();
    const pilot = createAutopilot({
      controller: scripted([{ left: true, fire: true }]),
      inputs,
      observe: () => ({}),
      target,
    });

    pilot.step();
    pilot.release();

    expect(heard.filter((line) => line.startsWith("keyup"))).toHaveLength(2);
    expect(pilot.held()).toEqual([]);
  });

  it("keeps what is held when the AI has no answer this step", () => {
    const { target, heard } = listeningKeyboard();
    const pilot = createAutopilot({
      controller: scripted([{ left: true }, null]),
      inputs,
      observe: () => ({}),
      target,
    });

    pilot.step();
    pilot.step();

    expect(heard).toEqual(["keydown ArrowLeft"]);
    expect(pilot.held()).toEqual(["left"]);
  });
});

describe("a seat on autopilot", () => {
  const play = matchPerTest({ gameId: "hex_invaders" });

  it("plays a solo match by itself, through the seat's keys", async () => {
    builtByTheE2EServer();
    vi.stubGlobal(AUTOPILOT_GLOBAL, { difficulty: "hard" });
    const match = await play({ mode: "solo" });

    match.advance(20_000);

    expect(match.engines.host.gameState.score1).toBeGreaterThan(0);
  });

  it("leaves the state it last played on the page's request, for the director", async () => {
    builtByTheE2EServer();
    vi.stubGlobal(AUTOPILOT_GLOBAL, { difficulty: "hard" });
    const match = await play({ mode: "solo" });

    match.advance(5_000);

    const { seen } = globalThis[AUTOPILOT_GLOBAL];
    expect(seen.phase).toBe(match.engines.host.gameState.phase);
    expect(seen.wave).toBe(match.engines.host.gameState.wave);
  });

  it("reports nothing on a page that asked for no autopilot", () => {
    const scope = {};
    reportSeen({ state: { round: 1 } }, scope);
    expect(scope).toEqual({});
  });

  it("leaves the seat to the person when nothing asks for it", async () => {
    builtByTheE2EServer();
    const match = await play({ mode: "solo" });

    match.advance(20_000);

    expect(match.engines.host.gameState.score1).toBe(0);
  });

  it("leaves the seat to the person on a page any other build made", async () => {
    vi.stubGlobal(AUTOPILOT_GLOBAL, { difficulty: "hard" });
    const match = await play({ mode: "solo" });

    match.advance(20_000);

    expect(match.engines.host.gameState.score1).toBe(0);
  });

  it("plays the guest's seat over the wire", async () => {
    builtByTheE2EServer();
    vi.stubGlobal(AUTOPILOT_GLOBAL, { difficulty: "hard" });
    const match = await play({ mode: "p2p" });

    match.advance(20_000);

    expect(match.engines.host.gameState.score1).toBeGreaterThan(0);
    expect(match.engines.host.gameState.score2).toBeGreaterThan(0);
  });
});

// Light Trails reads its turns as presses, and its AI was written for seat
// two: on autopilot it presses the arrows, and wins rounds from either seat.
describe("a Light Trails seat on autopilot", () => {
  const play = matchPerTest({ gameId: "light_trails" });

  it("plays both seats over the wire, each winning rounds", async () => {
    builtByTheE2EServer();
    vi.stubGlobal(AUTOPILOT_GLOBAL, { difficulty: "hard" });
    const match = await play({ mode: "p2p", seed: 2 });

    match.advance(60_000);

    const { score1, score2 } = match.engines.host.gameState;
    expect(score1 + score2).toBeGreaterThanOrEqual(3);
    expect(Math.min(score1, score2)).toBeGreaterThan(0);
  }, 30_000);
});

// A one-player game has no AI; its player for the autopilot is loaded by the
// page alone (`engine_loader.js`), and walks the jungle through its keys.
describe("a Hex Jungle expedition on autopilot", () => {
  const play = matchPerTest({ gameId: "hex_jungle" });

  it("finds treasure, through the explorer's keys", async () => {
    builtByTheE2EServer();
    vi.stubGlobal(AUTOPILOT_GLOBAL, { difficulty: "hard" });
    const match = await play({ mode: "solo" });

    match.advance(90_000);

    const state = match.engines.host.gameState;
    expect(state.treasures).toBeGreaterThan(0);
    expect(state.lives).toBe(3);
  }, 60_000);

  it("leaves the explorer to the person when nothing asks for it", async () => {
    builtByTheE2EServer();
    const match = await play({ mode: "solo" });

    match.advance(20_000);

    expect(match.engines.host.gameState.player.x).toBe(20);
  });
});

// A card game is played with a mouse or a finger: its player for the
// autopilot taps and drags the cards through the canvas, as a hand would.
describe("a Hex Solitaire deal on autopilot", () => {
  const play = matchPerTest({ gameId: "hex_solitaire" });

  it("moves cards through the canvas's own pointer events", async () => {
    builtByTheE2EServer();
    vi.stubGlobal(AUTOPILOT_GLOBAL, {});
    const match = await play({ mode: "solo", seed: 7 });

    match.advance(30_000);

    const { table, score } = match.engines.host.gameState;
    const moved = table.waste.length > 0 || table.foundations.some((pile) => pile.length > 0);
    expect(moved).toBe(true);
    expect(score).toBeGreaterThan(0);
  }, 60_000);

  it("leaves the cards to the person when nothing asks for it", async () => {
    builtByTheE2EServer();
    const match = await play({ mode: "solo", seed: 7 });

    match.advance(10_000);

    expect(match.engines.host.gameState.table.waste).toEqual([]);
  });
});

// FreeCell's player works a deal out, then plays it through the canvas.
describe("a Hex FreeCell deal on autopilot", () => {
  const play = matchPerTest({ gameId: "hex_freecell" });

  it("is won, every move made by the canvas's own pointer events", async () => {
    builtByTheE2EServer();
    vi.stubGlobal(AUTOPILOT_GLOBAL, {});
    const match = await play({ mode: "solo", seed: 11 });

    match.advance(240_000);

    expect(match.engines.host.gameState.won).toBe(true);
  }, 180_000);
});

describe("a pointer autopilot", () => {
  /** A canvas that writes down the presses it is sent. */
  function canvas() {
    const target = document.createElement("canvas");
    target.getBoundingClientRect = () => ({ left: 0, top: 0, width: 640, height: 480 });
    const downs = [];
    target.addEventListener("pointerdown", (event) => downs.push(event.clientX));
    return { target, downs };
  }

  it("presses the right button when its player asks for it", () => {
    const target = document.createElement("canvas");
    target.getBoundingClientRect = () => ({ left: 0, top: 0, width: 640, height: 480 });
    const buttons = [];
    for (const type of ["pointerdown", "pointerup"]) {
      target.addEventListener(type, (event) => buttons.push(`${type} ${event.button}`));
    }
    const presses = [{ tap: { x: 5, y: 5 }, button: "secondary" }, { tap: { x: 9, y: 9 } }];
    const pilot = createPointerAutopilot({
      controller: { pause: 0, nextGesture: () => presses.shift() ?? null },
      canvas: target,
      view: () => ({ width: 640, height: 480 }),
      observe: () => ({}),
    });
    for (let tick = 0; tick < 20; tick++) pilot.step();
    expect(buttons).toEqual(["pointerdown 2", "pointerup 2", "pointerdown 0", "pointerup 0"]);
  });

  it("taps as a hand does, and thinks as long as its player says between two", () => {
    const quick = canvas();
    const slow = canvas();
    const tapper = (pause) => ({ pause, nextGesture: () => ({ tap: { x: 10, y: 10 } }) });
    const a = createPointerAutopilot({
      controller: tapper(undefined),
      canvas: quick.target,
      view: () => ({ width: 640, height: 480 }),
      observe: () => ({}),
    });
    const b = createPointerAutopilot({
      controller: tapper(100),
      canvas: slow.target,
      view: () => ({ width: 640, height: 480 }),
      observe: () => ({}),
    });
    for (let tick = 0; tick < 300; tick++) {
      a.step();
      b.step();
    }
    expect(quick.downs.length).toBeGreaterThan(slow.downs.length * 2);
    expect(slow.downs.length).toBe(3);
  });
});

// Spider's player looks two moves ahead over the cards it can see, through the canvas.
describe("a Hex Spider game on autopilot", () => {
  const play = matchPerTest({ gameId: "hex_spider" });

  it("moves runs through the canvas's own pointer events", async () => {
    builtByTheE2EServer();
    vi.stubGlobal(AUTOPILOT_GLOBAL, {});
    const match = await play({ mode: "solo", seed: 4 });

    match.advance(30_000);

    const { clock, score } = match.engines.host.gameState;
    expect(clock.started).toBe(true);
    expect(score).not.toBe(500);
  }, 60_000);
});

// The deal a film names is the deal on the table; no other page can name one.
describe("a deal named by the page", () => {
  const play = matchPerTest({ gameId: "hex_spider" });

  const dealt = async (seed) => {
    const match = await play({ mode: "solo", seed });
    const columns = JSON.stringify(match.engines.host.gameState.table.columns);
    match.stop();
    return columns;
  };

  it("is dealt on the e2e server's pages, whatever else the page draws", async () => {
    builtByTheE2EServer();
    // Unnamed, two pages that draw differently deal differently.
    expect(await dealt(1)).not.toBe(await dealt(2));
    vi.stubGlobal(AUTOPILOT_GLOBAL, { seed: 1234 });
    expect(await dealt(1)).toBe(await dealt(2));
  });
});

// Mines's player opens with the main button and flags with the secondary one.
describe("a Hex Mines game on autopilot", () => {
  const play = matchPerTest({ gameId: "hex_mines" });

  it("opens and flags squares through the canvas, both buttons", async () => {
    builtByTheE2EServer();
    vi.stubGlobal(AUTOPILOT_GLOBAL, { seed: 3 });
    const match = await play({ mode: "solo" });

    match.advance(40_000);

    const { won, lost, board } = match.engines.host.gameState;
    expect(board.cell.some((cell) => cell === 1)).toBe(true);
    expect(won || lost || board.cell.some((cell) => cell === 2)).toBe(true);
  }, 60_000);
});

// Sudoku's player taps a square, then its digit on the keypad.
describe("a Hex Sudoku grid on autopilot", () => {
  const play = matchPerTest({ gameId: "hex_sudoku" });

  it("is solved through the canvas's own taps", async () => {
    builtByTheE2EServer();
    vi.stubGlobal(AUTOPILOT_GLOBAL, { seed: 3 });
    const match = await play({ mode: "solo" });

    match.advance(240_000);

    const { won, mistakes } = match.engines.host.gameState;
    expect(won).toBe(true);
    expect(mistakes).toBe(0);
  }, 180_000);
});
