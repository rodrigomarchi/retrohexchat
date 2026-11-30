/**
 * Director — the EP27 Short, "Hex Mines, read the numbers".
 *
 * Films a YouTube Short: the shot list's frame is `phone`, so the browser is a
 * phone held upright (360x640 CSS at 3x, touch — `camera.ts`) and every press
 * is a tap. The script lives in
 * `retro_hex_chat_videos/episodes/27-hex-mines-short/script.md`; its beats are
 * flows game-hex-mines.spec.ts (N137) and game-stage.spec.ts (N92) prove.
 *
 * Pixel opens Hex Mines from its home and plays a deal on the table
 * standing up; the taps are made on the canvas by the game's own computer
 * player (`autopilot`).
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import { waitForView } from "../helpers/liveView";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage } from "../pages/ConnectPage";
import { DIRECTOR_FRAME } from "./camera";
import { cameraContext, filmCrew, shotFor, turnTipsOff } from "./shots";
import {
  autopilot,
  gameCanvas,
  playFromHome,
  stageMenu,
  startAgainstComputer,
} from "./retro_games";

const PASSWORD = "retro1998";
const GAME = "hex_mines";
const PIXEL = "Pixel";

test.describe.configure({ mode: "serial" });

test.describe("EP27 Short Hex Mines against the computer", () => {
  let page: Page;
  let chat: ChatPage;
  let ctx: BrowserContext;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(4 * 60_000);
    expect(DIRECTOR_FRAME, "a Short is filmed on a phone").toBe("phone");
    ctx = await cameraContext(browser, PIXEL, { timezoneId: "Europe/Lisbon" });
    // A deal the player wins (found by simulating it).
    await autopilot(ctx, "hard", 2);
    page = await ctx.newPage();
    const connect = new ConnectPage(page);
    chat = new ChatPage(page);
    await connect.open();
    await connect.signIn(PIXEL, PASSWORD);
    await chat.waitUntilConnected();
    await turnTipsOff(page, PIXEL);
    await chat.waitUntilConnected();
  });

  test.afterAll(async () => {
    await ctx?.close();
  });

  /** Off camera: only the chat's tab, the game's home over it. */
  async function homeOpen() {
    for (const tab of ctx.pages()) if (tab !== page) await tab.close();
    await page.bringToFront();
    await page.goto("/games/hex-mines");
    await expect(page.getByTestId("game-home")).toBeVisible();
    await waitForView(page);
    await page.waitForTimeout(1500);
  }

  /** Off camera: the game on its stage, the menu over it. */
  async function stageOpen(): Promise<Page> {
    const open = ctx.pages().find((tab) => tab.url().endsWith(`/play/${GAME}`));
    if (open && (await stageMenu(open).isVisible())) return open;
    await homeOpen();
    return playFromHome(page, GAME, { touch: true });
  }

  test("01 a minefield in your pocket", async () => {
    const shot = shotFor(1);
    await homeOpen();
    await filmCrew(
      { [PIXEL]: page },
      shot,
      async ({ cue, follow, focus, pace }) => {
        await pace(500);
        await focus(page.getByTestId("game-ways"));
        await cue("Hex Mines puts the classic minefield");
        await focus(null);
        const game = await playFromHome(page, GAME, { touch: true });
        await follow(game);
        await cue("Every number tells you");
        await focus(stageMenu(game).getByTestId("retro-game-goal"));
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("02 clear the field", async () => {
    const shot = shotFor(2);
    const game = await stageOpen();
    await game.bringToFront();
    await filmCrew(
      { [PIXEL]: game },
      shot,
      async ({ cue, focus, pace }) => {
        await pace(300);
        await startAgainstComputer(game, { touch: true });
        await cue("Tap to open a square");
        await focus(gameCanvas(game, GAME));
        await cue("Play it free");
        await focus(null);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });
});
