/**
 * Director — the EP59 Short, "Vim on a DOS PC, from your phone".
 *
 * Films a YouTube Short: the shot list's frame is `phone`, so the browser is a
 * phone held upright (360x640 CSS at 3x, touch — `camera.ts`) and every press
 * is a finger. The script lives in
 * `retro_hex_chat_videos/episodes/59-freedos-editors-power-short/script.md`; its beats
 * are flows dos.spec.ts (AC22, AC23) and dos-editors.spec.ts (AC87) prove.
 *
 * kestrel types /dos and opens the Editors tab; on the PC, writes in Vim.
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
  { by: "lumen", says: "there is Vim on the DOS PC" },
  { by: "bytebard", says: "Vim on a phone, inside a DOS PC, inside a chat" },
  { by: "orbit", says: "type /dos, then the Editors tab" },
];

test.describe.configure({ mode: "serial" });

test.describe("EP59 Short Vim on a phone", () => {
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

  test("01 editors", async () => {
    await windowClosed();
    await film(page, shotFor(1), async ({ cue, pace, focus }) => {
      await pace(400);
      await cue("Type slash DOS");
      await typeOnCamera(chat.chatInput, "/dos");
      await chat.chatInput.press("Enter");
      await expect(dosWindow()).toBeVisible();
      const tab = page.getByTestId("dos-tab-editors");
      await tab.scrollIntoViewIfNeeded();
      await tab.tap();
      await expect(page.getByTestId("dos-card-edit")).toBeAttached();
      await cue("Vim's card has");
      const vim = page.getByTestId("dos-card-vim");
      await vim.scrollIntoViewIfNeeded();
      await focus(vim);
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

  test("02 vim", async () => {
    const tab = await pcTab();
    try {
      await film(tab, shotFor(2), async ({ cue, pace, focus }) => {
        await pace(500);
        await tab.tap("#stage");
        await focus(tab.locator("#screen_container > div"));
        await tab.keyboard.type("vim", { delay: 110 });
        await tab.keyboard.press("Enter");
        await expect
          .poll(() => screenText(tab), { timeout: 20_000 })
          .toMatch(/^~/m);
        await cue("Press i to insert");
        await tab.keyboard.type("i", { delay: 60 });
        await tab.keyboard.type("vim on my phone", { delay: 110 });
        await cue("Free, in your browser");
        await focus(null);
      });
    } finally {
      await tab.close();
    }
  });
});
