/**
 * Director — EP23, "Hex Jungle: the record".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/23-hex-jungle/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (game-hex-jungle.spec.ts: N133; game-solo-only.spec.ts: N75).
 *
 * A game for one player: its story is the record. bytebard and lumen found
 * #hex-jungle and post their best runs; Pixel sets out on one expedition,
 * filmed as it reaches each thing a scene shows — the jungle's floor, a pit,
 * a tunnel, a treasure — and, once it ends on its own, its personal best on
 * the stage, in the channel and at the top of the home's ranking.
 *
 * The explorer's keys are pressed by the game's own computer player
 * (`autopilot`, `hex_jungle/player.js`). Where the expedition stands is read
 * from it (`jungleSeen`).
 *
 * Filmed in the order 1, 2, 3, 4, 5, 0, 6, 7: one expedition from its start
 * to its end — the cold open from the middle of it — then the record.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { Browser, expect, Page, test } from "@playwright/test";
import { TestUser } from "../helpers/chatUsers";
import { waitForView } from "../helpers/liveView";
import { jungleSeen } from "../helpers/retroGames";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage } from "../pages/ConnectPage";
import { Cast, Line } from "./cast";
import {
  cameraContext,
  filmCrew,
  pointAt,
  restCursor,
  shotFor,
  turnTipsOff,
} from "./shots";
import {
  autopilot,
  gameCanvas,
  playFromHome,
  provisionGameChannel,
  way,
} from "./retro_games";

const PASSWORD = "retro1998";
const GAME = "hex_jungle";
const CHANNEL = "#hex-jungle";
const HOME = "/games/hex-jungle";

const PIXEL = "Pixel";
const BYTEBARD = "bytebard";
const LUMEN = "lumen";
const REGULARS = [BYTEBARD, LUMEN];
/** The friends' best runs, already in the ranking. */
const RUNS: Record<string, number> = { [LUMEN]: 68_000, [BYTEBARD]: 41_000 };

const EARLIER: Line[] = [
  { by: LUMEN, says: "68k in the jungle tonight, the tunnels are the trick" },
  { by: BYTEBARD, says: "41k for me, that scorpion keeps getting me" },
];

/** Twenty minutes of jungle, and some to spare. */
const EXPEDITION = 24 * 60_000;
/** The expedition's phases (`hex_jungle/protocol.js` PHASE). */
const PLAYING = 1;

/** What a screen's ground holds: bits 3–5 of its byte (`hex_jungle/protocol.js` SCENE). */
const groundOf = (screen: number) => (screen >> 3) & 7;
const LADDERS = [0, 1];
const PITS = [2, 3, 4, 6];
const TREASURE = 5;
const CROCODILES = 4;

/**
 * Whether this screen's treasure has been taken: its bit in the record, at
 * the slot its byte names (`hex_jungle/world.js` treasureSlot).
 */
const treasureTaken = ({ screen, taken }: { screen: number; taken: number }) =>
  ((taken >>> (((screen >> 6) & 3) * 8 + (screen & 7))) & 1) === 1;
/** Whether a screen holds a treasure still lying there. */
const lyingAt = (screen: number, taken: number) =>
  groundOf(screen) === TREASURE && !treasureTaken({ screen, taken });

const bit = (r: number, n: number) => (r >> n) & 1;
/** The screens either side, as the world steps them (`hex_jungle/world.js`). */
const stepRight = (r: number) =>
  ((r << 1) | (bit(r, 3) ^ bit(r, 4) ^ bit(r, 5) ^ bit(r, 7))) & 0xff;
const stepLeft = (r: number) =>
  (r >> 1) | ((bit(r, 4) ^ bit(r, 5) ^ bit(r, 6) ^ bit(r, 0)) << 7);

type Seen = NonNullable<Awaited<ReturnType<typeof jungleSeen>>>;

test.describe.configure({ mode: "serial" });

test.describe("EP23 Hex Jungle", () => {
  let cast: Cast;
  let pixel: TestUser;
  let game: Page | null = null;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(8 * 60_000);
    cast = await Cast.assemble(browser, REGULARS, PASSWORD);
    for (const nick of REGULARS) {
      await provisionGameChannel(cast.member(nick).page.request, GAME, nick, {
        p1: RUNS[nick],
        p2: 0,
      });
    }
    pixel = await person(browser, PIXEL, "Europe/Lisbon");
    await autopilot(pixel.ctx, "hard");
    cast.adopt(pixel);
    for (const who of [...REGULARS.map((n) => cast.member(n)), pixel]) {
      await inTheChannel(who);
    }
    await cast.play(EARLIER);
  });

  test.afterAll(async () => {
    await cast?.dismiss();
  });

  async function inTheChannel(who: TestUser) {
    await who.page.goto(`/c/${CHANNEL.slice(1)}`);
    await who.chat.waitUntilConnected();
    await who.page.waitForTimeout(1500);
    await expect(who.chat.chatInput).toHaveAttribute(
      "placeholder",
      new RegExp(CHANNEL),
    );
  }

  async function person(
    browser: Browser,
    nick: string,
    timezoneId: string,
  ): Promise<TestUser> {
    const ctx = await cameraContext(browser, nick, { timezoneId });
    const page = await ctx.newPage();
    const connect = new ConnectPage(page);
    const chat = new ChatPage(page);
    await connect.open();
    await connect.signIn(nick, PASSWORD);
    await chat.waitUntilConnected();
    await turnTipsOff(page, nick);
    await chat.waitUntilConnected();
    return { nick, chat, connect, page, ctx, password: PASSWORD };
  }

  /** Off camera: the expedition's tab in front, at least as far as `ready` says. */
  async function expeditionAt(ready: (seen: Seen) => boolean): Promise<Page> {
    if (!game || game.isClosed())
      throw new Error("no expedition: scene 1 sets it out");
    await game.bringToFront();
    await expect
      .poll(
        async () => {
          const seen = await jungleSeen(game!);
          if (
            seen &&
            seen.phase !== PLAYING &&
            seen.phase !== 2 &&
            seen.phase !== 3
          ) {
            throw new Error("the expedition ended before the scene: retake it");
          }
          return !!seen && seen.phase === PLAYING && ready(seen);
        },
        { timeout: EXPEDITION, intervals: [100] },
      )
      .toBe(true);
    await restCursor(game);
    return game;
  }

  /** A scene during the expedition: the canvas, its lines, the run still on. */
  async function onTheRun(scene: number, page: Page, cues: string[]) {
    await filmCrew(
      { [PIXEL]: page },
      shotFor(scene),
      async ({ cue, focus }) => {
        await focus(gameCanvas(page, GAME));
        for (const line of cues) await cue(line);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  }

  test("01 setting out", async () => {
    const shot = shotFor(1);
    test.setTimeout(4 * 60_000);
    await pixel.page.bringToFront();
    await restCursor(pixel.page);
    await filmCrew(
      { [PIXEL]: pixel.page },
      shot,
      async ({ cue, focus, follow, pace }) => {
        await pace(300);
        await focus(pixel.page.getByTestId("chat-message-list"));
        await cue("Pixel opens the game's home");
        await pixel.page.goto(HOME);
        await expect(pixel.page.getByTestId("game-home")).toBeVisible();
        await waitForView(pixel.page);
        await focus(way(pixel.page, GAME));
        await pointAt(
          pixel.page,
          way(pixel.page, GAME).getByTestId("game-play"),
        );
        game = await playFromHome(pixel.page, GAME);
        await follow(game);
        await cue("One player, one expedition");
        await pointAt(game, game.getByTestId("retro-game-start-ai"));
        await game.getByTestId("retro-game-start-ai").click();
        await restCursor(game);
        await focus(gameCanvas(game, GAME));
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("02 the jungle", async () => {
    test.setTimeout(4 * 60_000);
    const page = await expeditionAt((seen) => !seen.underground);
    await onTheRun(2, page, [
      "Tree trunks lie on the ground",
      "Fire and snakes are worse",
    ]);
  });

  test("03 pits and vines", async () => {
    test.setTimeout(EXPEDITION);
    // A pit's screen, just come in at one edge: its crossing is the scene.
    const page = await expeditionAt(
      (seen) =>
        !seen.underground &&
        PITS.includes(groundOf(seen.screen)) &&
        (seen.x < 24 || seen.x > 136),
    );
    await onTheRun(3, page, ["Jump to catch the vine", "Over crocodiles"]);
  });

  test("04 the tunnels", async () => {
    test.setTimeout(EXPEDITION);
    // On a ladder's top rungs, going down: lower than a look before (on the
    // way up, the same rungs are climbed the other way).
    let above = Infinity;
    const page = await expeditionAt((seen) => {
      const down = seen.climbing && seen.y > above && seen.y < 50;
      above = seen.climbing ? seen.y : Infinity;
      return LADDERS.includes(groundOf(seen.screen)) && down;
    });
    await onTheRun(4, page, [
      "Every screen down there",
      "Jump over the scorpion",
    ]);
  });

  test("05 treasure", async () => {
    test.setTimeout(EXPEDITION);
    // At the edge of a screen, the next one along an untaken treasure's:
    // the scene walks in and takes it.
    const page = await expeditionAt(
      (seen) =>
        !seen.underground &&
        ((seen.x < 40 && lyingAt(stepLeft(seen.screen), seen.taken)) ||
          (seen.x > 120 && lyingAt(stepRight(seen.screen), seen.taken))),
    );
    await onTheRun(5, page, [
      "Money, silver, gold and rings",
      "A treasure taken stays taken",
    ]);
  });

  test("00 cold open", async () => {
    test.setTimeout(EXPEDITION);
    const page = await expeditionAt(
      (seen) =>
        !seen.underground &&
        groundOf(seen.screen) === CROCODILES &&
        (seen.x < 24 || seen.x > 136),
    );
    await onTheRun(0, page, ["Thirty-two treasures", "This is Hex Jungle"]);
  });

  test("06 the record", async () => {
    const shot = shotFor(6);
    test.setTimeout(EXPEDITION + 4 * 60_000);
    if (!game || game.isClosed())
      throw new Error("no expedition: scene 1 sets it out");
    // Off camera: the rest of the expedition, to its end.
    await game.bringToFront();
    const result = game.getByTestId("retro-game-result");
    await expect(result).toBeVisible({ timeout: EXPEDITION });
    await restCursor(game);
    const card = pixel.page
      .getByTestId("chat-message-list")
      .locator('[data-testid^="game-result-card-"]')
      .filter({ hasText: `${PIXEL}: ` });
    await filmCrew(
      { [PIXEL]: game },
      shot,
      async ({ cue, focus, follow }) => {
        await focus(result);
        await cue("Pixel's points come up");
        await focus(result.getByTestId("retro-game-personal-best"));
        await cue("In the channel, Scoreboard posts it");
        await pixel.page.bringToFront();
        await pixel.page.goto(`/c/${CHANNEL.slice(1)}`);
        await pixel.chat.waitUntilConnected();
        await follow(pixel.page);
        await expect(card).toBeVisible({ timeout: 15_000 });
        await card.scrollIntoViewIfNeeded();
        await restCursor(pixel.page);
        await focus(card);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("07 the ranking", async () => {
    const shot = shotFor(7);
    test.setTimeout(4 * 60_000);
    await pixel.page.bringToFront();
    await pixel.page.goto(HOME);
    await expect(pixel.page.getByTestId("game-home")).toBeVisible();
    await waitForView(pixel.page);
    await restCursor(pixel.page);
    await filmCrew(
      { [PIXEL]: pixel.page },
      shot,
      async ({ cue, focus, pace }) => {
        await pace(300);
        await pointAt(
          pixel.page,
          pixel.page.getByTestId("game-home-tab-ranking"),
        );
        await pixel.page.getByTestId("game-home-tab-ranking").click();
        await expect(
          pixel.page.getByTestId("game-community-best"),
        ).toBeVisible();
        await restCursor(pixel.page);
        await focus(pixel.page.getByTestId("game-community-best"));
        await cue("Hex Jungle is free to play");
        await focus(null);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });
});
