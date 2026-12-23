/**
 * Director — EP70 Short, "RISC OS on your phone".
 *
 * Films the Short's scenes for the YouTube channel on a phone held upright
 * (DIRECTOR_FRAME=phone), laid out as a phone's browser lays a page out
 * (`mobile`: the Risc PC's page asks for a layout wide enough for its screen). Not
 * a test: nothing here guards a behaviour. The script lives in
 * `retro_hex_chat_videos/episodes/70-riscos-short/script.md`; every beat is a
 * flow a spec already proves (riscos.spec.ts: AC37; riscos-pc.spec.ts:
 * AC166). RISC OS starts from its ROM on camera, then a finger drives it:
 * a tap clicks, two taps open, a finger held still opens a menu.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import {
  changes,
  DESKTOP,
  fingerOn,
  fingerTwiceOn,
  openRiscosPc,
  pixelsOn,
  RISC,
  waitForRiscos,
} from "../helpers/riscosPc";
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
const ROOM = "#riscos";
const FRIENDS = ["lumen", "bytebard", "orbit"];
const EARLIER: Line[] = [
  { by: "lumen", says: "the Acorn desktop, on my phone" },
  { by: "bytebard", says: "hold a finger still and the menu opens" },
  { by: "orbit", says: "type /riscos and see" },
];

test.describe.configure({ mode: "serial" });

test.describe("EP70 Short RISC OS on a phone", () => {
  let page: Page;
  let chat: ChatPage;
  let ctx: BrowserContext;
  let cast: Cast;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(4 * 60_000);
    expect(DIRECTOR_FRAME, "a Short is filmed on a phone").toBe("phone");
    // The Risc PC's static host, through this machine's mirror (arcade-mirror.ts).
    await startArcadeMirror();
    cast = await Cast.assemble(browser, FRIENDS, PASSWORD);
    await cast.join(FRIENDS, ROOM);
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
    // Off camera: RISC OS started once on this phone, so the mirror holds its
    // 19 MB and the start the viewer sees never waits for the network.
    const warm = await ctx.newPage();
    await openRiscosPc(warm);
    await warm.close();
    await page.bringToFront();
  });

  test.afterAll(async () => {
    await cast?.dismiss();
    await ctx?.close();
  });

  const riscosWindow = () => page.getByTestId("riscos-window");

  async function windowClosed() {
    await page.bringToFront();
    if (await riscosWindow().count()) {
      await riscosWindow().locator('[data-window-control="close"]').tap();
      await expect(riscosWindow()).toHaveCount(0);
    }
  }

  test("01 an acorn desktop in the chat", async () => {
    await windowClosed();
    await film(page, shotFor(1), async ({ cue, pace, focus }) => {
      await pace(600);
      await cue("Type slash RISC OS");
      await typeOnCamera(chat.chatInput, "/riscos");
      await chat.chatInput.press("Enter");
      await expect(riscosWindow()).toBeVisible();
      await expect(page.getByTestId("riscos-open-pc")).toBeInViewport();
      await focus(riscosWindow());
    });
  });

  test("02 the start", async () => {
    if (!(await riscosWindow().count())) {
      await chat.sendMessage("/riscos");
      await expect(riscosWindow()).toBeVisible();
    }
    let tab: Page | undefined;
    try {
      await film(page, shotFor(2), async ({ cue, follow, pace, focus }) => {
        await pace(400);
        const opened = ctx.waitForEvent("page");
        await page.getByTestId("riscos-open-pc").tap();
        tab = await opened;
        await follow(tab);
        await cue("A few lines of text");
        await cue("The whole screen fits");
        await waitForRiscos(tab, 0);
        await focus(tab.locator(".hint-touch"));
      });
    } finally {
      if (tab) await tab.close();
      await page.bringToFront();
    }
  });

  test("03 a finger for a mouse", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await ctx.newPage();
    await openRiscosPc(tab);
    try {
      await film(tab, shotFor(3), async ({ cue, pace }) => {
        await pace(500);
        const desktop = await pixelsOn(tab, DESKTOP);
        await fingerOn(tab, RISC.bar.hostfs);
        await changes(tab, desktop, DESKTOP);
        await pace(500);
        const root = await pixelsOn(tab, DESKTOP);
        await fingerTwiceOn(tab, RISC.root.diversions);
        await changes(tab, root, DESKTOP, 0.02);
        await cue("A finger held still");
        await fingerOn(tab, { x: 600, y: 400 }, 900);
      });
    } finally {
      await tab.close();
    }
  });
});
