/**
 * Director — EP25, "Hex FreeCell: against the clock".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/25-hex-freecell/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (game-hex-freecell.spec.ts: N81, N135).
 *
 * Every card is face up, so the game is the clock. bytebard and lumen found
 * #hex-freecell and post their best games; Pixel plays one deal from the
 * deal to the last card going up — the free cells, the runs, the clock, the
 * finish and the cascade — then the record on the stage, in the channel and
 * at the top of the home's ranking.
 *
 * The taps and drags are made on the canvas by the game's own computer player
 * (`autopilot`, `hex_freecell/player.js`), which works the deal out first and
 * plays it at a person's pace. Where the deal stands is read from it
 * (`cardTableSeen`).
 *
 * Filmed in the order 1, 2, 3, 4, 5, 0, 6, 7.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { Browser, expect, Page, test } from "@playwright/test";
import { TestUser } from "../helpers/chatUsers";
import { waitForView } from "../helpers/liveView";
import { cardTableSeen } from "../helpers/retroGames";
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
const GAME = "hex_freecell";
const CHANNEL = "#hex-freecell";
const HOME = "/games/hex-freecell";

const PIXEL = "Pixel";
const BYTEBARD = "bytebard";
const LUMEN = "lumen";
const REGULARS = [BYTEBARD, LUMEN];
/** The friends' best games, already in the ranking. */
const GAMES: Record<string, number> = { [LUMEN]: 5_100, [BYTEBARD]: 4_200 };

const EARLIER: Line[] = [
  { by: LUMEN, says: "5100 in freecell, every card was right there" },
  { by: BYTEBARD, says: "I can win them, I just can't win them fast" },
];

/** The card table's phases (`core/solo/phases.js`). */
const PLAYING = 1;
const AUTO_FINISH = 2;
const CELEBRATING = 4;
/** How long a deal may take, and some to spare. */
const DEAL = 6 * 60_000;
/** Cards on the foundations when the deal is nearly done. */
const NEARLY = 34;
type Table = { foundations: number[][] };

test.describe.configure({ mode: "serial" });

test.describe("EP25 Hex FreeCell", () => {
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

  const stage = () => {
    if (!game || game.isClosed()) throw new Error("no table: scene 1 deals it");
    return game;
  };
  const result = () => stage().getByTestId("retro-game-result");

  /** Off camera: the deal played on until `ready` says; an error if it ends first. */
  async function until(ready: (table: Table, phase: number) => boolean) {
    await expect
      .poll(
        async () => {
          const seen = await cardTableSeen(stage());
          if (!seen) return false;
          if (ready(JSON.parse(seen.table) as Table, seen.phase)) return true;
          if (seen.phase > CELEBRATING || seen.phase === 3) {
            throw new Error("the deal ended before the scene: retake it");
          }
          return false;
        },
        { timeout: DEAL, intervals: [250] },
      )
      .toBe(true);
  }

  /** A scene during a deal: the table, its lines. */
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
        await cue("Pixel opens Hex FreeCell");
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
        await cue("Fifty-two cards");
        await focus(gameCanvas(game, GAME));
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("02 the free cells", async () => {
    test.setTimeout(2 * 60_000);
    await atTheTable(2, ["Each one holds a single card", "Tap a card"]);
  });

  test("03 runs", async () => {
    test.setTimeout(2 * 60_000);
    await atTheTable(3, ["On the table", "The more cells and columns"]);
  });

  test("04 the clock", async () => {
    test.setTimeout(2 * 60_000);
    await atTheTable(4, ["Every ten seconds", "A win earns a time bonus"]);
  });

  test("05 nearly there", async () => {
    test.setTimeout(DEAL);
    await until(
      (table, phase) =>
        phase === PLAYING &&
        table.foundations.reduce((sum, pile) => sum + pile.length, 0) >= NEARLY,
    );
    await atTheTable(5, [
      "A card no other card",
      "Once every column runs down",
    ]);
  });

  test("00 cold open", async () => {
    test.setTimeout(DEAL);
    // The last cards going up by themselves, then the cascade.
    await until(
      (_table, phase) => phase === AUTO_FINISH || phase === CELEBRATING,
    );
    await atTheTable(0, [
      "Almost every deal can be won",
      "This is Hex FreeCell",
    ]);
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
        await cue("Pixel's points come up");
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
        await cue("Beat the clock yourself");
        await focus(null);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });
});
