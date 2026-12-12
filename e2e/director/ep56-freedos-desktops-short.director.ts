/**
 * Director — the EP56 Short, "Desktops for DOS, on your phone".
 *
 * Films a YouTube Short: the shot list's frame is `phone`, so the browser is a
 * phone held upright (360x640 CSS at 3x, touch — `camera.ts`) and every press
 * is a finger. The script lives in
 * `retro_hex_chat_videos/episodes/56-freedos-desktops-short/script.md`; its beats
 * are flows dos.spec.ts (AC22, AC23) and dos-desktops.spec.ts (AC63) prove.
 *
 * kestrel types /dos and opens the Desktops tab; on the PC, types FDTUI and GEM.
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
  { by: "lumen", says: "the DOS PC has four desktops, did you know?" },
  { by: "bytebard", says: "OpenGEM looks exactly like 1985" },
  { by: "orbit", says: "type /dos, the Desktops tab lists them" },
];

test.describe.configure({ mode: "serial" });

test.describe("EP56 Short desktops for DOS on a phone", () => {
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

  const graphical = (tab: Page) =>
    tab.evaluate(
      () =>
        getComputedStyle(
          document.querySelector("#screen_container canvas") as HTMLElement,
        ).display !== "none",
    );
  const lastRow = async (tab: Page) =>
    (await screenRows(tab)).filter((r) => r).pop();

  test("01 four desktops", async () => {
    await windowClosed();
    await film(page, shotFor(1), async ({ cue, pace, focus }) => {
      await pace(400);
      await cue("Type slash DOS");
      await typeOnCamera(chat.chatInput, "/dos");
      await chat.chatInput.press("Enter");
      await expect(dosWindow()).toBeVisible();
      const tab = page.getByTestId("dos-tab-desktops");
      await tab.scrollIntoViewIfNeeded();
      await tab.tap();
      await expect(page.getByTestId("dos-card-opengem")).toBeVisible();
      await cue("Each card names");
      await focus(page.getByTestId("dos-card-opengem"));
      await focus(null);
    });
  });

  /** Off camera: a PC booted in its tab, its screen tapped for the keyboard. */
  async function pcTab(): Promise<Page> {
    const tab = await ctx.newPage();
    await openDosPc(tab);
    await tab.waitForTimeout(800);
    return tab;
  }

  test("02 freedos tui", async () => {
    const tab = await pcTab();
    try {
      await film(tab, shotFor(2), async ({ cue, pace, focus }) => {
        await pace(500);
        await tab.tap("#stage");
        await focus(tab.locator("#screen_container > div"));
        await tab.keyboard.type("fdtui", { delay: 110 });
        await tab.keyboard.press("Enter");
        await cue("I opens its menu");
        await expect
          .poll(() => screenText(tab), { timeout: 30_000 })
          .toContain("Internal Applications");
        await pace(400);
        await tab.keyboard.type("i");
        await pace(1200);
        await tab.keyboard.press("Enter");
        await cue("E, then Enter");
        await tab.keyboard.type("e");
        await pace(900);
        await tab.keyboard.press("Enter");
        await expect
          .poll(() => lastRow(tab), { timeout: 20_000 })
          .toBe("C:\\>");
        await focus(null);
      });
    } finally {
      await tab.close();
    }
  });

  test("03 opengem", async () => {
    const tab = await pcTab();
    try {
      await tab.tap("#stage");
      await film(tab, shotFor(3), async ({ cue, pace, focus }) => {
        await pace(300);
        await tab.keyboard.type("gem", { delay: 110 });
        await tab.keyboard.press("Enter");
        await expect.poll(() => graphical(tab), { timeout: 30_000 }).toBe(true);
        await cue("Drives, folders");
        await focus(tab.locator("#screen_container canvas"));
        await cue("Free, with nothing");
        await focus(null);
      });
    } finally {
      await tab.close();
    }
  });
});
