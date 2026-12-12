/**
 * Director — EP57, "Tools for a DOS PC".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/57-freedos-tools/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (dos.spec.ts: AC23; dos-tools.spec.ts: AC64–AC70).
 *
 * kestrel's screen is the only camera: the chat's desktop, then the PC's own
 * tab. Every scene is filmable alone: each opens, off camera, what it needs —
 * the DOS Prompt's window, or a PC freshly booted in its tab.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import {
  aimInGraphics,
  buttonOnPc,
  clickOnPc,
  GRAFX2_MICKEYS,
  mouseDelta,
  openDosPc,
  pressOnPc,
  screenText,
  slowMouseDelta,
  typeOnPc,
} from "../helpers/dosPc";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage } from "../pages/ConnectPage";
import { startArcadeMirror } from "./arcade-mirror";
import { Cast, Line } from "./cast";
import {
  cameraContext,
  film,
  pointAt,
  restCursor,
  shotFor,
  turnTipsOff,
} from "./shots";

const PASSWORD = "retro1998";
const NICK = "kestrel";
const ROOM = "#dos";
const FRIENDS = ["lumen", "bytebard", "orbit"];

const EARLIER: Line[] = [
  { by: "lumen", says: "drew a tiny spaceship in GrafX2 on the DOS PC" },
  { by: "bytebard", says: "Doszip Commander is two panels of joy" },
  { by: "orbit", says: "FoxCalc does sixty digits, I checked" },
];

// Typing on camera: a person's pace, slower than the proof's.
const TYPING_MS = 90;

test.describe.configure({ mode: "serial" });

test.describe("EP57 tools for a DOS PC", () => {
  let cast: Cast;
  let ctx: BrowserContext;
  let viewer: Page;
  let chat: ChatPage;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(8 * 60_000);
    // The PC's static host, through this machine's mirror (arcade-mirror.ts).
    await startArcadeMirror();
    cast = await Cast.assemble(browser, FRIENDS, PASSWORD);
    for (const nick of FRIENDS)
      await cast.member(nick).chat.sendMessage(`/join ${ROOM}`);
    await cast.play(EARLIER);

    ctx = await cameraContext(browser, NICK, {
      timezoneId: "America/Sao_Paulo",
    });
    viewer = await ctx.newPage();
    const connect = new ConnectPage(viewer);
    chat = new ChatPage(viewer);
    await connect.open();
    await connect.signIn(NICK, PASSWORD);
    await chat.waitUntilConnected();
    await turnTipsOff(viewer, NICK);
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

  const dosWindow = () => viewer.getByTestId("dos-window");

  /** Off camera: the DOS Prompt's window closed, so a scene opens it itself. */
  async function windowClosed() {
    await viewer.bringToFront();
    if (await dosWindow().count()) {
      await dosWindow().locator('[data-window-control="close"]').click();
      await expect(dosWindow()).toHaveCount(0);
    }
  }

  /** Off camera: the DOS Prompt's window open, on its first tab. */
  async function windowOpen() {
    await windowClosed();
    await chat.sendMessage("/dos");
    await expect(dosWindow()).toBeVisible();
    await expect(viewer.getByTestId("dos-page-freedos")).toBeVisible();
  }

  /** Off camera: a PC freshly booted in a tab of its own, at its prompt. */
  async function freshPc(): Promise<Page> {
    const tab = await ctx.newPage();
    await openDosPc(tab);
    await tab.waitForTimeout(800);
    return tab;
  }

  async function typed(tab: Page, line: string) {
    await typeOnPc(tab, line, TYPING_MS);
  }

  const graphical = (tab: Page) =>
    tab.evaluate(
      () =>
        getComputedStyle(
          document.querySelector("#screen_container canvas") as HTMLElement,
        ).display !== "none",
    );

  const lastRow = async (tab: Page) =>
    (await screenText(tab))
      .split("\n")
      .filter((r) => r.trim())
      .pop();

  const scancodes = (tab: Page, codes: number[]) =>
    tab.evaluate(
      (c) => (window as any).rhcDos.emulator.keyboard_send_scancodes(c, 30),
      codes,
    );
  const ALT_X = [0x38, 0x2d, 0xad, 0xb8];

  test("00 cold open", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await typeOnPc(tab, "FOXCALC\n");
      await tab.waitForTimeout(4_000);
      await film(tab, shotFor(0), async ({ cue, pace }) => {
        await pace(1500);
        await typed(tab, "1234*5678");
        await cue("A file manager");
        await pressOnPc(tab, "Enter");
        await expect.poll(() => screenText(tab)).toContain("7,006,652");
      });
    } finally {
      await tab.close();
    }
  });

  test("01 where they are", async () => {
    test.setTimeout(3 * 60_000);
    await windowOpen();
    await restCursor(viewer);
    await film(viewer, shotFor(1), async ({ cue, pace, focus }) => {
      await pace(400);
      const tab = viewer.getByTestId("dos-tab-tools");
      await pointAt(viewer, tab);
      await tab.click();
      await expect(viewer.getByTestId("dos-card-doszip")).toBeVisible();
      await cue("Each card opens a sheet");
      const card = viewer.getByTestId("dos-card-doszip");
      await pointAt(viewer, card);
      await card.click();
      await expect(viewer.getByTestId("dos-sheet-doszip")).toBeVisible();
      await focus(viewer.getByTestId("dos-command"));
      await cue("It lists the keys");
      await focus(null);
    });
  });

  test("02 doszip", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(2), async ({ cue, pace }) => {
        await pace(400);
        await typed(tab, "DZ\n");
        await expect
          .poll(() => screenText(tab), { timeout: 30_000 })
          .toContain("F10 Exit");
        await cue("Arrows and Enter");
        for (let n = 0; n < 3; n++) {
          await pressOnPc(tab, "ArrowDown");
          await pace(350);
        }
        await pressOnPc(tab, "Enter");
        await cue("Tab jumps");
        await pressOnPc(tab, "Tab");
        await cue("Alt and X");
        await scancodes(tab, ALT_X);
        await pace(800);
        await pressOnPc(tab, "Enter");
        await expect
          .poll(() => lastRow(tab), { timeout: 20_000 })
          .toMatch(/^C:\\[^>]*>$/);
      });
    } finally {
      await tab.close();
    }
  });

  test("03 grafx2", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      // GrafX2 loads for half a minute: off camera, up to its title picture.
      await typeOnPc(tab, "GRAFX2\n");
      await expect.poll(() => graphical(tab), { timeout: 40_000 }).toBe(true);
      await tab.waitForTimeout(20_000);
      // The pointer near the palette before the tool bar shows: the long way
      // there, at the pace GrafX2 follows, takes seconds.
      await mouseDelta(tab, -3000, 0, 80);
      await mouseDelta(tab, 0, 3000, 80);
      await slowMouseDelta(
        tab,
        265 * GRAFX2_MICKEYS.x,
        -172 * GRAFX2_MICKEYS.y,
      );
      await film(tab, shotFor(3), async ({ cue, pace }) => {
        await pace(300);
        // The tool bar comes up, and the pointer goes to the palette while
        // the first sentences are said.
        await pressOnPc(tab, "Space");
        await pace(600);
        await aimInGraphics(tab, 265, 172, GRAFX2_MICKEYS, 3.5);
        await cue("Pick a colour");
        await clickOnPc(tab);
        await slowMouseDelta(
          tab,
          -220 * GRAFX2_MICKEYS.x,
          90 * GRAFX2_MICKEYS.y,
        );
        await buttonOnPc(tab, true);
        for (let t = 0; t < 30; t++)
          await slowMouseDelta(tab, 14, Math.sin(t / 2) * 18);
        await buttonOnPc(tab, false);
        await cue("Q asks before it quits");
        await typeOnPc(tab, "q");
        await cue("D throws the picture away");
        await typeOnPc(tab, "d");
        await expect
          .poll(() => graphical(tab), { timeout: 20_000 })
          .toBe(false);
      });
    } finally {
      await tab.close();
    }
  });

  test("04 imgedit", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(4), async ({ cue, pace }) => {
        await pace(300);
        await typed(tab, "IMGEDIT\n");
        await expect.poll(() => graphical(tab), { timeout: 30_000 }).toBe(true);
        await cue("Alt and X close it");
        await scancodes(tab, ALT_X);
        await expect
          .poll(() => graphical(tab), { timeout: 20_000 })
          .toBe(false);
      });
    } finally {
      await tab.close();
    }
  });

  test("05 inside a file", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      // BIEW loads and asks its first setup off camera: the scene opens on
      // the file.
      await typeOnPc(tab, "BIEW C:\\KERNEL.SYS\n");
      await expect
        .poll(() => screenText(tab), { timeout: 40_000 })
        .toContain("Accept changes");
      await pressOnPc(tab, "Enter");
      await expect.poll(() => screenText(tab)).toContain("10Quit");
      await film(tab, shotFor(5), async ({ cue, pace }) => {
        await pace(500);
        await cue("F2 picks how to see it");
        await scancodes(tab, [0x3c, 0xbc]);
        await pace(1800);
        await pressOnPc(tab, "ArrowDown");
        await cue("Here is the FreeDOS kernel");
        await pressOnPc(tab, "Enter");
        await cue("F10 closes it");
        await scancodes(tab, [0x44, 0xc4]);
        await cue("uHex is another hex editor");
        await typed(tab, "UHEX C:\\KERNEL.SYS\n");
        await cue("Tab moves between");
        await pressOnPc(tab, "Tab");
        await pace(1500);
        await pressOnPc(tab, "Escape");
      });
    } finally {
      await tab.close();
    }
  });

  test("06 foxcalc", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(6), async ({ cue, pace }) => {
        await pace(300);
        await typed(tab, "FOXCALC\n");
        await cue("Type the sum");
        await typed(tab, "1234*5678");
        await pressOnPc(tab, "Enter");
        await cue("Escape closes it");
        await pressOnPc(tab, "Escape");
      });
    } finally {
      await tab.close();
    }
  });

  test("07 foxtype", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(7), async ({ cue, pace }) => {
        await pace(300);
        await typed(tab, "FOXTYPE C:\\README.TXT\n");
        await cue("Space turns the page");
        await pressOnPc(tab, "Space");
        await pace(1800);
        await pressOnPc(tab, "Escape");
      });
    } finally {
      await tab.close();
    }
  });

  test("08 mysysinf", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(8), async ({ cue, pace }) => {
        await pace(400);
        await typed(tab, "MYSYSINF\n");
        await cue("The DOS version");
        await expect
          .poll(() => screenText(tab), { timeout: 20_000 })
          .toContain("Reported DOS version");
      });
    } finally {
      await tab.close();
    }
  });
});
