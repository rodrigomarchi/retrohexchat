/**
 * Director — EP27, "Hex Mines: level by level".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/27-hex-mines/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (game-hex-mines.spec.ts: N85, N137).
 *
 * Minesweeper, one field after another. bytebard and lumen found #hex-mines
 * and post their best games; Pixel clears the beginner field, then
 * Intermediate, then Expert — on a deal the page names, found beforehand to
 * be won on all three — and the Expert win is the record on the stage, in
 * the channel and at the top of the home's ranking.
 *
 * The clicks are made on the canvas by the game's own computer player
 * (`autopilot`, `hex_mines/player.js`): a left click opens, a right click
 * flags.
 *
 * Filmed in the order 1, 2, 3, 4, 5, 0, 6, 7.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { Browser, expect, Locator, Page, test } from "@playwright/test";
import { TestUser } from "../helpers/chatUsers";
import { waitForView } from "../helpers/liveView";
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
const BEGINNER = "hex_mines";
const INTERMEDIATE = "hex_mines_intermediate";
const EXPERT = "hex_mines_expert";
const CHANNEL = "#hex-mines";
const HOME = "/games/hex-mines";
/** A deal the player wins on all three fields, found by simulating it. */
const WINNING_DEAL = 2;

const PIXEL = "Pixel";
const BYTEBARD = "bytebard";
const LUMEN = "lumen";
const REGULARS = [BYTEBARD, LUMEN];
/** The friends' best games, already in the ranking. */
const GAMES: Record<string, number> = { [LUMEN]: 1_800, [BYTEBARD]: 1_200 };

const EARLIER: Line[] = [
  { by: LUMEN, says: "cleared expert in a bit over two minutes, 1800" },
  { by: BYTEBARD, says: "I keep guessing wrong on the last ten squares" },
];

/** How long a field may take, and some to spare. */
const FIELD = 5 * 60_000;

test.describe.configure({ mode: "serial" });

test.describe("EP27 Hex Mines", () => {
  let cast: Cast;
  let pixel: TestUser;
  let game: Page | null = null;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(8 * 60_000);
    cast = await Cast.assemble(browser, REGULARS, PASSWORD);
    for (const nick of REGULARS) {
      await provisionGameChannel(cast.member(nick).page.request, EXPERT, nick, {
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
    if (!game || game.isClosed())
      throw new Error("no field: an earlier scene opens it");
    return game;
  };
  const result = () => stage().getByTestId("retro-game-result");
  const canvas = (level: string) => gameCanvas(stage(), level);

  /** Off camera: the home over the chat. */
  async function homeOpen() {
    await pixel.page.bringToFront();
    await pixel.page.goto(HOME);
    await expect(pixel.page.getByTestId("game-home")).toBeVisible();
    await waitForView(pixel.page);
    await restCursor(pixel.page);
  }

  /** On camera: a level's Play on the home, its stage, Play. */
  async function startField(
    level: string,
    crew: {
      focus: (l: Locator | null) => Promise<void>;
      follow: (p: Page) => Promise<void>;
    },
  ) {
    if (game && !game.isClosed()) await game.close();
    await crew.focus(way(pixel.page, level));
    await pointAt(pixel.page, way(pixel.page, level).getByTestId("game-play"));
    game = await playFromHome(pixel.page, level);
    await crew.follow(game);
    await pointAt(game, game.getByTestId("retro-game-start-ai"));
    await game.getByTestId("retro-game-start-ai").click();
    await restCursor(game);
    await crew.focus(canvas(level));
  }

  /** A scene during a field: the board, its lines. */
  async function onTheField(scene: number, level: string, cues: string[]) {
    const page = stage();
    await page.bringToFront();
    await restCursor(page);
    await filmCrew(
      { [PIXEL]: page },
      shotFor(scene),
      async ({ cue, focus }) => {
        await focus(canvas(level));
        for (const line of cues) await cue(line);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  }

  test("01 the beginner field", async () => {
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
        await cue("Pixel opens Hex Mines");
        await pixel.page.goto(HOME);
        await expect(pixel.page.getByTestId("game-home")).toBeVisible();
        await waitForView(pixel.page);
        await startField(BEGINNER, { focus, follow });
        await cue("The first click is always safe");
        await expect(result()).toBeVisible({ timeout: FIELD });
        await focus(result());
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("02 reading the numbers", async () => {
    const shot = shotFor(2);
    test.setTimeout(4 * 60_000);
    await homeOpen();
    await filmCrew(
      { [PIXEL]: pixel.page },
      shot,
      async ({ cue, focus, follow }) => {
        await startField(INTERMEDIATE, { focus, follow });
        await cue("A one touching");
        await cue("A number with all its mines found");
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("03 flags", async () => {
    test.setTimeout(4 * 60_000);
    await onTheField(3, INTERMEDIATE, [
      "Flags keep a square",
      "Click a number",
    ]);
  });

  test("04 expert", async () => {
    const shot = shotFor(4);
    test.setTimeout(FIELD + 4 * 60_000);
    // Off camera: Intermediate to its end.
    await expect(result()).toBeVisible({ timeout: FIELD });
    await homeOpen();
    await filmCrew(
      { [PIXEL]: pixel.page },
      shot,
      async ({ cue, focus, follow }) => {
        await startField(EXPERT, { focus, follow });
        await cue("Only a win scores");
        await cue("A bigger field counts for more");
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("05 the guess", async () => {
    test.setTimeout(4 * 60_000);
    await onTheField(5, EXPERT, ["Then you guess", "One wrong square"]);
  });

  test("00 cold open", async () => {
    test.setTimeout(FIELD);
    // The field's last stretch, every number read.
    await stage().waitForTimeout(25_000);
    if (await result().isVisible())
      throw new Error("the field ended before the scene: retake it");
    await onTheField(0, EXPERT, [
      "Every number tells you",
      "This is Hex Mines",
    ]);
  });

  test("06 the record", async () => {
    const shot = shotFor(6);
    test.setTimeout(FIELD);
    const page = stage();
    await expect(result()).toBeVisible({ timeout: FIELD });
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
    await restCursor(page);
    await filmCrew(
      { [PIXEL]: page },
      shot,
      async ({ cue, focus, follow }) => {
        await focus(result());
        await cue("Its points come up");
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
        await cue("A faster clear beats it");
        await focus(null);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });
});
