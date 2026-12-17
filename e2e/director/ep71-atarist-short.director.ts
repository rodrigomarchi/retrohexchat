/**
 * Director — EP71 Short, "An Atari ST on your phone".
 *
 * Films the Short's scenes for the YouTube channel on a phone held upright
 * (DIRECTOR_FRAME=phone), laid out as a phone's browser lays a page out
 * (`mobile`: the PC's page builds its pad for a coarse pointer). Not a test:
 * nothing here guards a behaviour. The script lives in
 * `retro_hex_chat_videos/episodes/71-atarist-short/script.md`; every beat is
 * a flow a spec already proves (atarist.spec.ts: AC42; atarist-pc.spec.ts:
 * AC168, AC169, AC171). EmuTOS starts on camera, a floppy is picked, then the
 * pad under the ST's screen plays Frank the Frog.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import {
  fingerOnPad,
  openAtaristPc,
  startFrog,
  waitForAtarist,
  waitForDesktop,
  waitForProgram,
} from "../helpers/ataristPc";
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
const ROOM = "#atarist";
const FRIENDS = ["lumen", "bytebard", "orbit"];
const EARLIER: Line[] = [
  { by: "lumen", says: "an Atari ST, on my phone" },
  { by: "bytebard", says: "there's a pad under the screen for the games" },
  { by: "orbit", says: "type /atarist and see" },
];

test.describe.configure({ mode: "serial" });

test.describe("EP71 Short Atari ST on a phone", () => {
  let page: Page;
  let chat: ChatPage;
  let ctx: BrowserContext;
  let cast: Cast;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(4 * 60_000);
    expect(DIRECTOR_FRAME, "a Short is filmed on a phone").toBe("phone");
    // The PC's static host, through this machine's mirror (arcade-mirror.ts).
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
  });

  test.afterAll(async () => {
    await cast?.dismiss();
    await ctx?.close();
  });

  const ataristWindow = () => page.getByTestId("atarist-window");

  async function windowClosed() {
    await page.bringToFront();
    if (await ataristWindow().count()) {
      await ataristWindow().locator('[data-window-control="close"]').tap();
      await expect(ataristWindow()).toHaveCount(0);
    }
  }

  test("01 an atari st in the chat", async () => {
    await windowClosed();
    await film(page, shotFor(1), async ({ cue, pace, focus }) => {
      await pace(600);
      await cue("Type slash Atari ST");
      await typeOnCamera(chat.chatInput, "/atarist");
      await chat.chatInput.press("Enter");
      await expect(ataristWindow()).toBeVisible();
      await expect(page.getByTestId("atarist-open-pc")).toBeInViewport();
      await focus(ataristWindow());
    });
  });

  test("02 the start", async () => {
    test.setTimeout(4 * 60_000);
    if (!(await ataristWindow().count())) {
      await chat.sendMessage("/atarist");
      await expect(ataristWindow()).toBeVisible();
    }
    let tab: Page | undefined;
    try {
      await film(page, shotFor(2), async ({ cue, follow, focus }) => {
        const opened = ctx.waitForEvent("page");
        await page.getByTestId("atarist-open-pc").tap();
        tab = await opened;
        await follow(tab);
        await waitForAtarist(tab);
        await cue("There's nothing to install");
        await waitForDesktop(tab);
        await cue("Pick a floppy in the Disk list");
        await focus(tab.locator("#disk"));
        await tab.locator("#disk").selectOption("frog");
        await expect(tab).toHaveURL(/[?&]disk=frog/);
        await focus(null);
        // The ST starting again with the floppy ends the scene; its title
        // opens the next.
        await waitForAtarist(tab);
      });
    } finally {
      if (tab) await tab.close();
      await page.bringToFront();
    }
  });

  test("03 a pad for its games", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await ctx.newPage();
    await openAtaristPc(tab, "frog");
    await waitForProgram(tab);
    // Its title takes FIRE a few seconds after it is drawn (the game loads on).
    await tab.waitForTimeout(6000);
    const cdp = await ctx.newCDPSession(tab);
    try {
      await film(tab, shotFor(3), async ({ cue, focus, pace }) => {
        await pace(500);
        await focus(tab.locator(".rhc-pad .rhc-dpad"));
        await pace(1200);
        await focus(null);
        await cue("FIRE starts Frank the Frog");
        await startFrog(tab, () => fingerOnPad(tab, cdp, "fire"));
        await cue("Free, open source");
        for (let i = 0; i < 3; i++) {
          await fingerOnPad(tab, cdp, "up", 200);
          await pace(500);
        }
      });
    } finally {
      await tab.close();
    }
  });
});
