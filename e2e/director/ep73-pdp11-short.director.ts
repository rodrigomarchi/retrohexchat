/**
 * Director — EP73 Short, "Unix on a PDP-11, on your phone".
 *
 * Films the Short's scenes for the YouTube channel on a phone held upright
 * (DIRECTOR_FRAME=phone), laid out as a phone's browser lays a page out. Not
 * a test: nothing here guards a behaviour. The script lives in
 * `retro_hex_chat_videos/episodes/73-pdp11-short/script.md`; every beat is a
 * flow a spec already proves (pdp11.spec.ts: AC50, AC52; pdp11-pc.spec.ts:
 * AC178, AC179, AC183). The boot starts on camera; the console, booted off
 * camera, is then typed on with the phone's keyboard.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import { clearConsole, openPdp11Pc, waitForText } from "../helpers/pdp11Pc";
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
const ROOM = "#pdp11";
const FRIENDS = ["lumen", "bytebard", "orbit"];
const EARLIER: Line[] = [
  { by: "lumen", says: "Unix on a PDP-11, on my phone" },
  { by: "bytebard", says: "tap the console and the keyboard comes up" },
  { by: "orbit", says: "type /pdp11 and see" },
];

test.describe.configure({ mode: "serial" });

test.describe("EP73 Short The PDP-11 on a phone", () => {
  let page: Page;
  let chat: ChatPage;
  let ctx: BrowserContext;
  let cast: Cast;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(4 * 60_000);
    expect(DIRECTOR_FRAME, "a Short is filmed on a phone").toBe("phone");
    // The PDP-11's static host, through this machine's mirror (arcade-mirror.ts).
    await startArcadeMirror();
    cast = await Cast.assemble(browser, FRIENDS, PASSWORD);
    for (const nick of FRIENDS)
      await cast.member(nick).chat.sendMessage(`/join ${ROOM}`);
    await cast.play(EARLIER);
    ctx = await cameraContext(browser, NICK, {
      timezoneId: "America/Sao_Paulo",
      mobile: true,
    });
    page = await ctx.newPage();
    const connect = new ConnectPage(page);
    chat = new ChatPage(page);
    await connect.open();
    await connect.signIn(NICK, PASSWORD);
    await chat.waitUntilConnected();
    await turnTipsOff(page, NICK);
    await chat.waitUntilConnected();
    await chat.sendMessage(`/join ${ROOM}`);
    await expect(chat.chatInput).toHaveAttribute(
      "placeholder",
      new RegExp(ROOM),
    );
    // Off camera: 2.11BSD booted once, so the mirror holds its 174 MB disk
    // before the boot is filmed.
    const warm = await ctx.newPage();
    await openPdp11Pc(warm, "bsd211");
    await warm.close();
  });

  test.afterAll(async () => {
    await cast?.dismiss();
    await ctx?.close();
  });

  const pdp11Window = () => page.getByTestId("pdp11-window");

  async function windowClosed() {
    await page.bringToFront();
    if (await pdp11Window().count()) {
      await pdp11Window().locator('[data-window-control="close"]').tap();
      await expect(pdp11Window()).toHaveCount(0);
    }
  }

  test("01 a pdp-11 in the chat", async () => {
    // Skipped before any setup when the shot list leaves it out.
    const shot = shotFor(1);
    await windowClosed();
    await film(page, shot, async ({ cue, pace, focus }) => {
      await pace(600);
      await cue("Type slash PDP-11");
      await typeOnCamera(chat.chatInput, "/pdp11");
      await chat.chatInput.press("Enter");
      await expect(pdp11Window()).toBeVisible();
      await expect(page.getByTestId("pdp11-open-pc")).toBeInViewport();
      await focus(pdp11Window());
    });
  });

  test("02 the boot", async () => {
    // Skipped before any setup when the shot list leaves it out.
    const shot = shotFor(2);
    test.setTimeout(4 * 60_000);
    if (!(await pdp11Window().count())) {
      await chat.sendMessage("/pdp11");
      await expect(pdp11Window()).toBeVisible();
    }
    let tab: Page | undefined;
    try {
      await film(page, shot, async ({ cue, follow }) => {
        const opened = ctx.waitForEvent("page");
        await page.getByTestId("pdp11-open-pc").tap();
        tab = await opened;
        await follow(tab);
        // The boot loader, then the kernel's messages, on the console; the
        // login itself comes after the scene (the next one opens logged in).
        await cue("It logs you in as root");
      });
    } finally {
      if (tab) await tab.close();
      await page.bringToFront();
    }
  });

  test("03 a terminal", async () => {
    // Skipped before any setup when the shot list leaves it out.
    const shot = shotFor(3);
    test.setTimeout(5 * 60_000);
    const tab = await ctx.newPage();
    await openPdp11Pc(tab, "bsd211");
    await clearConsole(tab);
    try {
      await film(tab, shot, async ({ cue, pace }) => {
        await pace(500);
        await tab.locator("#tty0_textarea").tap();
        await expect(tab.locator("#phone_keys")).toBeFocused();
        await tab.keyboard.type("/usr/games/adventure", { delay: 80 });
        await tab.keyboard.press("Enter");
        await waitForText(tab, "Would you like instructions?");
        await cue("Here's Adventure");
        await tab.keyboard.type("no", { delay: 120 });
        await tab.keyboard.press("Enter");
        await waitForText(tab, "small brick building");
        await cue("Free, open source");
        await clearConsole(tab);
        await tab.keyboard.type("e", { delay: 120 });
        await tab.keyboard.press("Enter");
        await waitForText(tab, "brass lamp");
        await pace(1200);
      });
    } finally {
      await tab.close();
    }
  });
});
