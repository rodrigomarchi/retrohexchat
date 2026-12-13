/**
 * Director — the EP61 Short, "Build an invaders game from its source on a DOS
 * PC, from your phone".
 *
 * Films a YouTube Short: the shot list's frame is `phone`, so the browser is a
 * phone held upright (360x640 CSS at 3x, touch — `camera.ts`) and every press
 * is a finger. The script lives in
 * `retro_hex_chat_videos/episodes/61-freedos-programming-tools-short/script.md`;
 * its beats are flows dos.spec.ts (AC22, AC23) and dos-programming.spec.ts
 * (AC108) prove.
 *
 * kestrel types /dos and opens the Programming tab; on the PC, TinyASM
 * assembles an invaders game and it runs.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import {
  openDosPc,
  promptBack,
  screenText,
  typeOnPhone,
} from "../helpers/dosPc";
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
  { by: "lumen", says: "TinyASM is on the DOS PC, with game sources" },
  { by: "bytebard", says: "one line assembles a whole invaders game" },
  { by: "orbit", says: "type /dos, then the Programming tab" },
];

test.describe.configure({ mode: "serial" });

test.describe("EP61 Short TinyASM on a phone", () => {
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
      await expect(page.getByTestId("dos-card-tinyasm")).toBeAttached();
      await cue("TinyASM's card names");
      const card = page.getByTestId("dos-card-tinyasm");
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

  const graphical = (tab: Page) =>
    tab.evaluate(
      () =>
        getComputedStyle(
          document.querySelector("#screen_container canvas") as HTMLElement,
        ).display !== "none",
    );

  test("02 invaders", async () => {
    const tab = await pcTab();
    try {
      await film(tab, shotFor(2), async ({ cue, pace, focus }) => {
        await pace(500);
        await tab.tap("#stage");
        await focus(tab.locator("#screen_container > div"));
        await typeOnPhone(tab, "cd \\devel\\tinyasm\\test\n", 70);
        await promptBack(tab);
        // The long line is typed while the folder is described.
        await typeOnPhone(
          tab,
          "tinyasm -f bin invaders.asm -o inv.com -dcom_file=1\n",
          30,
        );
        await promptBack(tab);
        // The take shows the line as typed: its shifted _ reached the PC.
        expect(await screenText(tab)).toContain("-dcom_file=1\n");
        await cue("Type its name");
        await typeOnPhone(tab, "inv\n", 90);
        await expect.poll(() => graphical(tab), { timeout: 20_000 }).toBe(true);
        await focus(tab.locator("#screen_container canvas"));
        await cue("Free, in your browser");
        await focus(null);
      });
    } finally {
      await tab.close();
    }
  });
});
