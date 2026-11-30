/**
 * Director — EP24, "Hex Solitaire: until it comes out".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/24-hex-solitaire/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (game-hex-solitaire.spec.ts: N79, N134).
 *
 * Not every deal can be won. bytebard and lumen found #hex-solitaire and post
 * their best games; Pixel deals, plays to where nothing moves, ends it with
 * End and deals again — off camera after the first — until a deal comes out:
 * every card on the table face up, the rest going up by themselves, the
 * cascade; then the record on the stage, in the channel and at the top of
 * the home's ranking.
 *
 * The taps and drags are made on the canvas by the game's own computer player
 * (`autopilot`, `hex_solitaire/player.js`). Where a deal stands is read from
 * it (`cardTableSeen`); a deal whose table has not changed for eight seconds
 * has no way on.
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
const GAME = "hex_solitaire";
const CHANNEL = "#hex-solitaire";
const HOME = "/games/hex-solitaire";

const PIXEL = "Pixel";
const BYTEBARD = "bytebard";
const LUMEN = "lumen";
const REGULARS = [BYTEBARD, LUMEN];
/** The friends' best games, already in the ranking. */
const GAMES: Record<string, number> = { [LUMEN]: 3_100, [BYTEBARD]: 2_400 };

const EARLIER: Line[] = [
  { by: LUMEN, says: "3100 in solitaire, and that was a lucky deal" },
  { by: BYTEBARD, says: "half my deals just stop, I keep pressing End" },
];

/** The card table's phases (`core/solo/phases.js`). */
const PLAYING = 1;
const AUTO_FINISH = 2;
const CELEBRATING = 4;
/** Seconds of a table unchanged that mean the deal has no way on. */
const STUCK_SECONDS = 8;
/** How many deals may go by before one comes out. */
const DEALS = 40;

type Table = { tableau: { down: number[] }[] };

test.describe.configure({ mode: "serial" });

test.describe("EP24 Hex Solitaire", () => {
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

  /**
   * Off camera: the deal on the table played on until `ready` says, or until
   * it stops — "stuck" — or is won.
   */
  async function until(
    ready: (table: Table, phase: number) => boolean,
  ): Promise<"ready" | "stuck" | "won"> {
    let last = "";
    let still = 0;
    for (let look = 0; ; look++) {
      await stage().waitForTimeout(250);
      const seen = await cardTableSeen(stage());
      if (!seen) continue;
      if (ready(JSON.parse(seen.table) as Table, seen.phase)) return "ready";
      if (seen.won || seen.phase === CELEBRATING) return "won";
      if (look % 4 !== 0) continue;
      still = seen.phase === PLAYING && seen.table === last ? still + 1 : 0;
      last = seen.table;
      if (still >= STUCK_SECONDS) return "stuck";
    }
  }

  /** Off camera: End, its result, Play again, and the next deal. */
  async function dealAgain() {
    const page = stage();
    await page.getByTestId("game-stage-menu-key").click();
    await page.getByTestId("retro-game-end-match").click();
    await expect(result()).toBeVisible();
    await page.getByTestId("retro-game-play-again").click();
    await page.getByTestId("retro-game-start-ai").click();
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
        await cue("Pixel opens Hex Solitaire");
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
        await cue("The cards fly out");
        await focus(gameCanvas(game, GAME));
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("02 the columns", async () => {
    test.setTimeout(2 * 60_000);
    await atTheTable(2, ["Tap a card", "Every card that goes up"]);
  });

  test("03 the deck", async () => {
    test.setTimeout(2 * 60_000);
    await atTheTable(3, [
      "Hex Solitaire turns one at a time",
      "A hidden card turns over",
    ]);
  });

  test("04 no way on", async () => {
    const shot = shotFor(4);
    test.setTimeout(10 * 60_000);
    const end = await until(() => false);
    if (end !== "stuck")
      throw new Error("the first deal came out before it stopped: retake it");
    const page = stage();
    await restCursor(page);
    await filmCrew(
      { [PIXEL]: page },
      shot,
      async ({ cue, focus }) => {
        await focus(gameCanvas(page, GAME));
        await cue("Some deals simply stop");
        await pointAt(page, page.getByTestId("game-stage-menu-key"));
        await page.getByTestId("game-stage-menu-key").click();
        await pointAt(page, page.getByTestId("retro-game-end-match"));
        await page.getByTestId("retro-game-end-match").click();
        await expect(result()).toBeVisible();
        await focus(result().getByTestId("retro-game-ended-early"));
        await cue("End writes the deal down");
        await pointAt(page, page.getByTestId("retro-game-play-again"));
        await page.getByTestId("retro-game-play-again").click();
        await expect(page.getByTestId("retro-game-start-ai")).toBeVisible();
        await focus(null);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("05 this one comes out", async () => {
    test.setTimeout(DEALS * 3 * 60_000);
    await stage().getByTestId("retro-game-start-ai").click();
    // Off camera: deals until one has every card on the table face up.
    let found = false;
    for (let deal = 0; deal < DEALS && !found; deal++) {
      // Every card on the table face up — or, the deck already empty, the
      // cards already going up by themselves.
      const end = await until(
        (table, phase) =>
          phase === AUTO_FINISH ||
          (phase === PLAYING &&
            table.tableau.every((column) => column.down.length === 0)),
      );
      if (end === "ready") found = true;
      else if (end === "stuck") await dealAgain();
      else
        throw new Error(
          "a deal came out before its last card turned over: retake it",
        );
    }
    if (!found) throw new Error(`no deal came out in ${DEALS}: retake it`);
    await atTheTable(5, ["Once nothing is hidden"]);
  });

  test("00 cold open", async () => {
    test.setTimeout(4 * 60_000);
    // The cards going up by themselves, then the cascade: the cold open is
    // both, from the first card up.
    const end = await until(
      (_table, phase) => phase === AUTO_FINISH || phase === CELEBRATING,
    );
    if (end !== "ready")
      throw new Error("the deal stopped with every card face up: retake it");
    await atTheTable(0, ["Not every deal can be won", "This is Hex Solitaire"]);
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
        await cue("Hex Solitaire is free to play");
        await focus(null);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });
});
