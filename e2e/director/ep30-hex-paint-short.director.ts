/**
 * Director — the EP30 Short, "Pixel art on your phone".
 *
 * Films a YouTube Short: the shot list's frame is `phone`, so the browser is a
 * phone held upright (360x640 CSS at 3x, touch — `camera.ts`) and every press
 * is a finger. The script lives in
 * `retro_hex_chat_videos/episodes/30-hex-paint-short/script.md`; its beats are
 * flows accessories.spec.ts proves (AC6, AC12).
 *
 * Pixel types /paint in the chat and draws a smiling face with a finger:
 * Mirror on, a circle, Fill, the eyes and the smile.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import {
  BrowserContext,
  CDPSession,
  expect,
  Page,
  test,
} from "@playwright/test";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage } from "../pages/ConnectPage";
import { DIRECTOR_FRAME } from "./camera";
import {
  cameraContext,
  filmCrew,
  shotFor,
  turnTipsOff,
  typeOnCamera,
} from "./shots";

const PASSWORD = "retro1998";
const PIXEL = "Pixel";
const COLOUR = { black: 1, yellow: 8 };

test.describe.configure({ mode: "serial" });

test.describe("EP30 Short Hex Paint on a phone", () => {
  let page: Page;
  let chat: ChatPage;
  let ctx: BrowserContext;
  let cdp: CDPSession;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(4 * 60_000);
    expect(DIRECTOR_FRAME, "a Short is filmed on a phone").toBe("phone");
    ctx = await cameraContext(browser, PIXEL, { timezoneId: "Europe/Lisbon" });
    page = await ctx.newPage();
    const connect = new ConnectPage(page);
    chat = new ChatPage(page);
    await connect.open();
    await connect.signIn(PIXEL, PASSWORD);
    await chat.waitUntilConnected();
    await turnTipsOff(page, PIXEL);
    await chat.waitUntilConnected();
    // A clean grid: no drawing kept from another take.
    await page.evaluate(() =>
      window.localStorage.removeItem("retrohex.paint.draft"),
    );
    cdp = await ctx.newCDPSession(page);
  });

  test.afterAll(async () => {
    await ctx?.close();
  });

  const canvas = () => page.getByTestId("hex-paint-canvas");

  const touch = (
    type: "touchStart" | "touchMove" | "touchEnd",
    at?: { x: number; y: number },
  ) =>
    cdp.send("Input.dispatchTouchEvent", {
      type,
      touchPoints: at ? [{ x: at.x, y: at.y, id: 1 }] : [],
    });

  /** A finger from one pixel to another, a step at a time, as a hand moves. */
  async function finger(from: [number, number], to: [number, number]) {
    const box = await canvas().boundingBox();
    if (!box) throw new Error("Hex Paint has no canvas");
    const at = (x: number, y: number) => ({
      x: box.x + (box.width * (x + 0.5)) / 32,
      y: box.y + (box.height * (y + 0.5)) / 32,
    });
    const steps = from[0] === to[0] && from[1] === to[1] ? 0 : 10;
    await touch("touchStart", at(...from));
    for (let i = 1; i <= steps; i++) {
      await touch(
        "touchMove",
        at(
          from[0] + ((to[0] - from[0]) * i) / steps,
          from[1] + ((to[1] - from[1]) * i) / steps,
        ),
      );
      await page.waitForTimeout(16);
    }
    await touch("touchEnd");
    await page.waitForTimeout(200);
  }

  const tapPixel = (x: number, y: number) => finger([x, y], [x, y]);

  async function tap(testid: string) {
    await page.getByTestId(testid).tap();
    await page.waitForTimeout(200);
  }

  async function colour(index: number) {
    await page.locator("#hex-paint-palette-colours label").nth(index).tap();
    await page.waitForTimeout(200);
  }

  test("01 your finger is the brush", async () => {
    await page.bringToFront();
    await filmCrew(
      { [PIXEL]: page },
      shotFor(1),
      async ({ cue, focus, pace }) => {
        await pace(400);
        await typeOnCamera(chat.chatInput, "/paint");
        await chat.chatInput.press("Enter");
        await expect(canvas()).toBeVisible();
        await cue("On a phone");
        await focus(page.getByTestId("paint-window"));
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("02 mirror and fill", async () => {
    await page.bringToFront();
    await filmCrew(
      { [PIXEL]: page },
      shotFor(2),
      async ({ cue, focus, pace }) => {
        await pace(300);
        await focus(page.getByTestId("paint-window"));
        await tap("hex-paint-mirror");
        await colour(COLOUR.black);
        await tap("hex-paint-tool-ellipse");
        await finger([5, 5], [26, 26]);
        await cue("One tap with Fill");
        await colour(COLOUR.yellow);
        await tap("hex-paint-tool-bucket");
        await tapPixel(15, 15);
        await colour(COLOUR.black);
        await tap("hex-paint-tool-rect_fill");
        await finger([11, 11], [13, 14]);
        await tap("hex-paint-tool-line");
        await finger([10, 19], [15, 21]);
        await cue("Draw for free");
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });
});
