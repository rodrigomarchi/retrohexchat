/**
 * Director — the EP60 Short, "Logo's turtle on a DOS PC, from your phone".
 *
 * Films a YouTube Short: the shot list's frame is `phone`, so the browser is a
 * phone held upright (360x640 CSS at 3x, touch — `camera.ts`) and every press
 * is a finger. The script lives in
 * `retro_hex_chat_videos/episodes/60-freedos-programming-first-short/script.md`; its beats
 * are flows dos.spec.ts (AC22, AC23) and dos-programming.spec.ts (AC96) prove.
 *
 * kestrel types /dos and opens the Programming tab; on the PC, Logo draws.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import { openDosPc, screenText } from "../helpers/dosPc";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage } from "../pages/ConnectPage";
import { startArcadeMirror } from "./arcade-mirror";
import { DIRECTOR_FRAME } from "./camera";
import { Cast, Line } from "./cast";
import {
  cameraContext,
  film,
  shotFor,
  turnTipsOff,
  typeOnCamera,
} from "./shots";

const PASSWORD = "retro1998";
const NICK = "kestrel";
const FRIENDS = ["lumen", "bytebard", "orbit"];
const EARLIER: Line[] = [
  { by: "lumen", says: "Logo is on the DOS PC, the turtle still draws" },
  { by: "bytebard", says: "one line of Logo makes a whole flower" },
  { by: "orbit", says: "type /dos, then the Programming tab" },
];

test.describe.configure({ mode: "serial" });

test.describe("EP60 Short Logo on a phone", () => {
  let page: Page;
  let chat: ChatPage;
  let ctx: BrowserContext;
  let cast: Cast;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(4 * 60_000);
    expect(DIRECTOR_FRAME, "a Short is filmed on a phone").toBe("phone");
    // The PC's static host, through this machine's mirror (arcade-mirror.ts).
    await startArcadeMirror();
    // A room that talks before the camera arrives: the cast is in #lobby.
    cast = await Cast.assemble(browser, FRIENDS, PASSWORD);
    await cast.play(EARLIER);
    ctx = await cameraContext(browser, NICK, {
      timezoneId: "America/Sao_Paulo",
    });
    page = await ctx.newPage();
    const connect = new ConnectPage(page);
    chat = new ChatPage(page);
    await connect.open();
    await connect.signIn(NICK, PASSWORD);
    await chat.waitUntilConnected();
    await turnTipsOff(page, NICK);
    await chat.waitUntilConnected();
  });

  test.afterAll(async () => {
    await cast?.dismiss();
    await ctx?.close();
  });

  const dosWindow = () => page.getByTestId("dos-window");

  async function windowClosed() {
    await page.bringToFront();
    if (await dosWindow().count()) {
      await dosWindow().locator('[data-window-control="close"]').tap();
      await expect(dosWindow()).toHaveCount(0);
    }
  }

  test("01 programming", async () => {
    await windowClosed();
    await film(page, shotFor(1), async ({ cue, pace, focus }) => {
      await pace(400);
      await cue("Type slash DOS");
      await typeOnCamera(chat.chatInput, "/dos");
      await chat.chatInput.press("Enter");
      await expect(dosWindow()).toBeVisible();
      const tab = page.getByTestId("dos-tab-programming");
      await tab.scrollIntoViewIfNeeded();
      await tab.tap();
      await expect(page.getByTestId("dos-card-logo")).toBeAttached();
      await cue("Each card names");
      const logo = page.getByTestId("dos-card-logo");
      await logo.scrollIntoViewIfNeeded();
      await focus(logo);
      await focus(null);
    });
  });

  /** Off camera: a PC booted in its tab. */
  async function pcTab(): Promise<Page> {
    const tab = await ctx.newPage();
    await openDosPc(tab);
    await tab.waitForTimeout(800);
    return tab;
  }

  test("02 logo", async () => {
    const tab = await pcTab();
    try {
      await film(tab, shotFor(2), async ({ cue, pace, focus }) => {
        await pace(500);
        await tab.tap("#stage");
        await focus(tab.locator("#screen_container > div"));
        await tab.keyboard.type("logo", { delay: 110 });
        await tab.keyboard.press("Enter");
        await expect
          .poll(
            async () =>
              (await screenText(tab))
                .split("\n")
                .filter((r) => r.trim())
                .pop(),
            { timeout: 20_000 },
          )
          .toMatch(/^\?/);
        await cue("Tell it to repeat");
        await tab.keyboard.type("repeat 36 [rt 10 repeat 4 [fd 90 rt 90]]", {
          delay: 70,
        });
        await tab.keyboard.press("Enter");
        await cue("The turtle draws");
        await focus(tab.locator("#screen_container canvas"));
        await cue("Free, in your browser");
        await focus(null);
      });
    } finally {
      await tab.close();
    }
  });
});
