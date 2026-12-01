/**
 * Director — EP29, "Hex Blocks: forty rows against the clock".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/29-hex-blocks/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (game-hex-blocks.spec.ts: N89, N139).
 *
 * One Sprint, forty rows against the clock. bytebard and lumen found
 * #hex-blocks and post their best Sprints; Pixel plays one — the scenes come
 * as the rows clear — and the win is the record on the stage, in the channel
 * and at the top of the home's ranking.
 *
 * The keys are pressed by the game's own computer player (`autopilot`,
 * `hex_blocks/player.js`) at a quick hand's pace ("normal"). How many rows
 * have gone is read from it (`blocksSeen`).
 *
 * Filmed in the order 1, 2, 3, 4, 5, 0, 6, 7.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { Browser, expect, Page, test } from "@playwright/test";
import { TestUser } from "../helpers/chatUsers";
import { waitForView } from "../helpers/liveView";
import { blocksSeen } from "../helpers/retroGames";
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
const GAME = "hex_blocks_sprint";
const CHANNEL = "#hex-blocks";
const HOME = "/games/hex-blocks";
/** A deal the page names: the same pieces every take (won in 75 s, simulated). */
const DEAL_SEED = 2;

const PIXEL = "Pixel";
const BYTEBARD = "bytebard";
const LUMEN = "lumen";
const REGULARS = [BYTEBARD, LUMEN];
/** The friends' best games, already in the ranking. */
const GAMES: Record<string, number> = { [LUMEN]: 3_300, [BYTEBARD]: 2_700 };

const EARLIER: Line[] = [
  { by: LUMEN, says: "3300 on the sprint, the zigzag rows still trick me" },
  { by: BYTEBARD, says: "I keep piling up one side, then panic" },
];

/** A solo match's phases (`core/solo/phases.js`). */
const PLAYING = 1;
const CELEBRATING = 4;
const FINISHED = 3;
/** How long a Sprint may take, and some to spare. */
const DEAL = 4 * 60_000;

test.describe.configure({ mode: "serial" });

test.describe("EP29 Hex Blocks", () => {
  let cast: Cast;
  let pixel: TestUser;
  let game: Page | null = null;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(8 * 60_000);
    cast = await Cast.assemble(browser, REGULARS, PASSWORD);
    for (const nick of REGULARS) {
      await provisionGameChannel(cast.member(nick).page.request, GAME, nick, {
        p1: GAMES[nick],
        p2: 0,
      });
    }
    pixel = await person(browser, PIXEL, "Europe/Lisbon");
    await autopilot(pixel.ctx, "normal", DEAL_SEED);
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

  const stage = () => {
    if (!game || game.isClosed()) throw new Error("no table: scene 1 deals it");
    return game;
  };
  const result = () => stage().getByTestId("retro-game-result");

  /** Off camera: the Sprint played on until `ready` says; an error if it ends first. */
  async function until(ready: (lines: number, phase: number) => boolean) {
    await expect
      .poll(
        async () => {
          const seen = await blocksSeen(stage());
          if (!seen) return false;
          if (ready(seen.lines, seen.phase)) return true;
          if (seen.phase === FINISHED) {
            throw new Error("the Sprint ended before the scene: retake it");
          }
          return false;
        },
        { timeout: DEAL, intervals: [250] },
      )
      .toBe(true);
  }

  /** A scene during the Sprint: the well, its lines. */
  async function atTheTable(scene: number, cues: string[]) {
    const page = stage();
    await page.bringToFront();
    await restCursor(page);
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

  test("01 dealing", async () => {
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
        await cue("Pixel opens Hex Blocks");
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
        await pointAt(game, game.getByTestId("retro-game-start-ai"));
        await game.getByTestId("retro-game-start-ai").click();
        await restCursor(game);
        await focus(gameCanvas(game, GAME));
        await cue("Three, two, one");
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("02 slide, turn, drop", async () => {
    test.setTimeout(2 * 60_000);
    await atTheTable(2, ["The arrows slide it", "The space bar drops it"]);
  });

  test("03 zigzag rows", async () => {
    test.setTimeout(DEAL);
    await until((lines, phase) => phase === PLAYING && lines >= 9);
    await atTheTable(3, [
      "Fill one from wall to wall",
      "The counter beside the well",
    ]);
  });

  test("04 what comes next", async () => {
    test.setTimeout(DEAL);
    await until((lines, phase) => phase === PLAYING && lines >= 17);
    await atTheTable(4, ["The next three pieces", "C or Shift saves"]);
  });

  test("05 the clock", async () => {
    test.setTimeout(DEAL);
    await until((lines, phase) => phase === PLAYING && lines >= 25);
    await atTheTable(5, [
      "Forty rows in thirty seconds",
      "Pixel keeps the well low",
    ]);
  });

  test("00 cold open", async () => {
    test.setTimeout(DEAL);
    // The last rows, the counter at zero, then the well lighting up.
    await until((lines, phase) => lines >= 35 || phase === CELEBRATING);
    await atTheTable(0, ["Pieces of four hexagons", "This is Hex Blocks"]);
  });

  test("06 the record", async () => {
    const shot = shotFor(6);
    test.setTimeout(4 * 60_000);
    const page = stage();
    await expect(result()).toBeVisible({ timeout: 60_000 });
    await restCursor(page);
    // Scoreboard's card for this game: Pixel's, with the points on the result.
    const points = (await result().innerText()).match(/(\d+) points/)?.[1];
    if (!points) throw new Error("the result shows no points");
    const card = pixel.page
      .getByTestId("chat-message-list")
      .locator('[data-testid^="game-result-card-"]')
      .filter({ hasText: `${PIXEL}: ${points} points` });
    // Off camera, behind the stage: the channel, with Scoreboard's card in.
    await pixel.page.goto(`/c/${CHANNEL.slice(1)}`);
    await pixel.chat.waitUntilConnected();
    await expect(card).toBeVisible({ timeout: 90_000 });
    await card.scrollIntoViewIfNeeded();
    await page.bringToFront();
    await filmCrew(
      { [PIXEL]: page },
      shot,
      async ({ cue, focus, follow }) => {
        await focus(result());
        await cue("The time comes up as points");
        await pixel.page.bringToFront();
        await follow(pixel.page);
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
        await cue("This week's challenge");
        await focus(pixel.page.getByTestId("game-community-challenge"));
        await cue("A faster Sprint from lumen");
        await focus(pixel.page.getByTestId("game-community-best"));
        await cue("Hex Blocks is free to play");
        await focus(null);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });
});
