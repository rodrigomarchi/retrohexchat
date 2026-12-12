/**
 * Director — the EP55 Short, "A DOS PC on your phone".
 *
 * Films a YouTube Short: the shot list's frame is `phone`, so the browser is a
 * phone held upright (360x640 CSS at 3x, touch — `camera.ts`) and every press
 * is a finger. The script lives in
 * `retro_hex_chat_videos/episodes/55-freedos-basics-short/script.md`; its beats
 * are flows dos.spec.ts (AC20, AC22) and dos-pc.spec.ts (AC58) prove.
 *
 * kestrel types /dos in the chat, opens the PC, taps its screen and types.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import { openDosPc, screenRows, screenText } from "../helpers/dosPc";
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
  { by: "lumen", says: "there's a whole DOS PC in here now" },
  { by: "bytebard", says: "Commander Keen on my phone, on the bus" },
  { by: "orbit", says: "type /dos and see" },
];

test.describe.configure({ mode: "serial" });

test.describe("EP55 Short a DOS PC on a phone", () => {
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

  test("01 a DOS PC in the chat", async () => {
    await windowClosed();
    await film(page, shotFor(1), async ({ cue, pace, focus }) => {
      await pace(400);
      await cue("Type slash DOS");
      await typeOnCamera(chat.chatInput, "/dos");
      await chat.chatInput.press("Enter");
      await expect(dosWindow()).toBeVisible();
      await expect(page.getByTestId("dos-open-pc")).toBeInViewport();
      await focus(dosWindow());
    });
  });

  test("02 open the PC", async () => {
    if (!(await dosWindow().count())) {
      await chat.sendMessage("/dos");
      await expect(dosWindow()).toBeVisible();
    }
    let tab: Page | undefined;
    try {
      await film(page, shotFor(2), async ({ cue, follow, pace }) => {
        await pace(400);
        const opened = ctx.waitForEvent("page");
        await page.getByTestId("dos-open-pc").tap();
        tab = await opened;
        await follow(tab);
        await tab.waitForFunction(() => (window as any).rhcDos, null, {
          timeout: 60_000,
        });
        // The PC boots while the narration goes on; its banner by the end.
        await cue("No install");
        await cue("Its first screen");
        await expect
          .poll(() => screenText(tab!), { timeout: 30_000 })
          .toContain("Type MENU for the programs");
      });
    } finally {
      if (tab) await tab.close();
      await page.bringToFront();
    }
  });

  test("03 type and play", async () => {
    const tab = await ctx.newPage();
    await openDosPc(tab);
    await tab.waitForTimeout(800);
    try {
      await film(tab, shotFor(3), async ({ cue, pace, focus }) => {
        await pace(500);
        await tab.tap("#stage");
        // The text screen is 80 columns on a phone's width: the edit zooms
        // onto it (v86's text layer), then onto Keen's picture (its canvas).
        await focus(tab.locator("#screen_container > div"));
        // Typed as the first sentence says it is; Keen's intro is long, so
        // it starts as soon as the list has been seen.
        await tab.keyboard.type("games", { delay: 110 });
        await tab.keyboard.press("Enter");
        await cue("GAMES lists every game");
        await expect
          .poll(() => screenText(tab))
          .toContain("The games on this PC.");
        await pace(1200);
        await tab.keyboard.type("q");
        await expect
          .poll(async () => (await screenRows(tab)).filter((r) => r).pop())
          .toBe("C:\\>");
        await tab.keyboard.type("keen1", { delay: 110 });
        await tab.keyboard.press("Enter");
        await cue("KEEN1 starts Commander Keen");
        // A key skips Keen's intro to its title and menu.
        await pace(2500);
        await tab.keyboard.press("Enter");
        await cue("Its title menu");
        await focus(tab.locator("#screen_container canvas"));
        await focus(null);
      });
    } finally {
      await tab.close();
    }
  });
});
