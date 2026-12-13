/**
 * Director — the EP64 Short, "Play NetHack on a real DOS PC, from your phone".
 *
 * Films a YouTube Short: the shot list's frame is `phone`, so the browser is a
 * phone held upright (360x640 CSS at 3x, touch — `camera.ts`) and every press
 * is a finger. The script lives in
 * `retro_hex_chat_videos/episodes/64-freedos-roguelikes-short/script.md`; its
 * beats are flows dos.spec.ts (AC22, AC23) and dos-roguelikes.spec.ts (AC124)
 * prove.
 *
 * kestrel types /dos and opens the Adventures tab; on the PC, NetHack's first
 * level, walked with the letter keys.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import { openDosPc, screenText, typeOnPhone } from "../helpers/dosPc";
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
  { by: "lumen", says: "NetHack is on the DOS PC, I play it on my phone" },
  { by: "bytebard", says: "the number keys walk, no arrows needed" },
  { by: "orbit", says: "type /dos, then the Programming tab" },
];

test.describe.configure({ mode: "serial" });

test.describe("EP64 Short NetHack on a phone", () => {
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
      const tab = page.getByTestId("dos-tab-adventures");
      await tab.scrollIntoViewIfNeeded();
      await tab.tap();
      await expect(page.getByTestId("dos-card-nethack")).toBeAttached();
      await cue("NetHack's card names");
      const card = page.getByTestId("dos-card-nethack");
      await card.scrollIntoViewIfNeeded();
      await focus(card);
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

  test("02 nethack", async () => {
    const tab = await pcTab();
    try {
      await film(tab, shotFor(2), async ({ cue, pace, focus }) => {
        await pace(500);
        await tab.tap("#stage");
        await focus(tab.locator("#screen_container > div"));
        await typeOnPhone(tab, "nethack\n", 60);
        // NetHack loads while the next sentence is said.
        await cue("Give your name");
        await expect
          .poll(() => screenText(tab), { timeout: 20_000 })
          .toContain("Who are you?");
        await typeOnPhone(tab, "kestrel\n", 40);
        await expect
          .poll(() => screenText(tab), { timeout: 15_000 })
          .toContain("Shall I pick");
        await typeOnPhone(tab, "y", 70);
        await expect
          .poll(() => screenText(tab), { timeout: 15_000 })
          .toContain("Is this ok?");
        await typeOnPhone(tab, "y", 70);
        await expect
          .poll(() => screenText(tab), { timeout: 15_000 })
          .toContain("--More--");
        for (let more = 0; more < 6; more++) {
          if (!(await screenText(tab)).includes("--More--")) break;
          await typeOnPhone(tab, "\n");
          await tab.waitForTimeout(600);
        }
        await cue("You are the at sign");
        // The number pad is on: a phone's digits walk.
        for (const key of ["6", "6", "2", "4", "8"]) {
          await typeOnPhone(tab, key);
          await tab.waitForTimeout(450);
        }
        await cue("Free, in your browser");
        await focus(null);
      });
    } finally {
      await tab.close();
    }
  });
});
