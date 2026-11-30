/**
 * Director — EP26, "Hex Spider: suit by suit".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/26-hex-spider/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (game-hex-spider.spec.ts: N83, N136).
 *
 * One game of Spider with one suit, told by its suits. bytebard and lumen
 * found #hex-spider and post their best games; Pixel plays a deal the page
 * names — one the player wins, found by simulating it — and the scenes come
 * as the game gets to them: a row dealt from the deck, the first suit put
 * away, more, the last and the cascade; then the record on the stage, in
 * the channel and at the top of the home's ranking.
 *
 * The taps and drags are made on the canvas by the game's own computer player
 * (`autopilot`, `hex_spider/player.js`), which sees only the cards face up.
 * Where the game stands is read from it (`cardTableSeen`).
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
const GAME = "hex_spider";
const CHANNEL = "#hex-spider";
const HOME = "/games/hex-spider";
/** A deal the player wins, found by simulating it over the game's own rules. */
const WINNING_DEAL = 4;

const PIXEL = "Pixel";
const BYTEBARD = "bytebard";
const LUMEN = "lumen";
const REGULARS = [BYTEBARD, LUMEN];
/** The friends' best games, already in the ranking. */
const GAMES: Record<string, number> = { [LUMEN]: 900, [BYTEBARD]: 700 };

const EARLIER: Line[] = [
  {
    by: LUMEN,
    says: "900 in spider, one suit, and I still ran out of moves twice",
  },
  { by: BYTEBARD, says: "four suits is another game entirely" },
];

/** The card table's phases (`core/solo/phases.js`). */
const PLAYING = 1;
const CELEBRATING = 4;
/** How long a deal may take, and some to spare. */
const DEAL = 6 * 60_000;
/** The deck's cards before its first row is dealt. */
const STOCK = 50;
type Table = { stock: number[]; foundations: number[][] };

test.describe.configure({ mode: "serial" });

test.describe("EP26 Hex Spider", () => {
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
    await autopilot(pixel.ctx, "hard", WINNING_DEAL);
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
        await cue("Pixel opens Hex Spider");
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
        await cue("A hundred and four cards");
        await focus(gameCanvas(game, GAME));
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("02 building down", async () => {
    test.setTimeout(2 * 60_000);
    await atTheTable(2, ["But only cards", "Tap a run"]);
  });

  test("03 the deck", async () => {
    test.setTimeout(DEAL);
    await until((table) => table.stock.length < STOCK);
    await atTheTable(3, ["It deals one card", "The deck only deals"]);
  });

  test("04 the first suit", async () => {
    test.setTimeout(DEAL);
    await until((table) => table.foundations.length >= 1);
    await atTheTable(4, ["That is a hundred points", "Every move costs one"]);
  });

  test("05 suit by suit", async () => {
    test.setTimeout(DEAL);
    await until((table) => table.foundations.length >= 3);
    await atTheTable(5, ["Every suit put away", "The columns thin out"]);
  });

  test("00 cold open", async () => {
    test.setTimeout(DEAL);
    // The last suits going, then the cascade.
    await until(
      (table, phase) => table.foundations.length >= 7 || phase === CELEBRATING,
    );
    await atTheTable(0, ["Build it from the king", "This is Hex Spider"]);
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
        await cue("With two suits");
        await focus(null);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });
});
