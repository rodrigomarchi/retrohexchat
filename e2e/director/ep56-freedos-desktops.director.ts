/**
 * Director — EP56, "Four desktops for DOS".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/56-freedos-desktops/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (dos.spec.ts: AC23; dos-desktops.spec.ts: AC59–AC62).
 *
 * kestrel's screen is the only camera: the chat's desktop, then the PC's own
 * tab. Every scene is filmable alone: each opens, off camera, what it needs —
 * the DOS Prompt's window, or a PC freshly booted in its tab.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import {
  clickCellOnPc,
  clickOnPc,
  findOnPc,
  GEM,
  openDosPc,
  pointAtPixel,
  pressOnPc,
  redPixelsOnPc,
  screenText,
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
  {
    by: "lumen",
    says: "OpenGEM on the DOS PC feels like 1985 in the best way",
  },
  { by: "bytebard", says: "DOS Shell is my pick, all keyboard" },
  { by: "orbit", says: "I just type MENU and pick a game" },
];

// Typing on camera: a person's pace, slower than the proof's.
const TYPING_MS = 90;

test.describe.configure({ mode: "serial" });

test.describe("EP56 four desktops for DOS", () => {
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

  /** GEM typed and its desktop drawn; then the first click GEM misses. */
  async function gemUp(tab: Page) {
    await expect.poll(() => graphical(tab), { timeout: 30_000 }).toBe(true);
    await tab.waitForTimeout(12_000);
  }

  async function wakeGem(tab: Page) {
    await pointAtPixel(tab, ...GEM.empty);
    await clickOnPc(tab);
  }

  async function openDriveC(tab: Page) {
    await pointAtPixel(tab, ...GEM.driveC);
    await clickOnPc(tab, { double: true });
    await expect.poll(() => redPixelsOnPc(tab)).toBeGreaterThan(1_000);
  }

  async function fillScreen(tab: Page) {
    await pointAtPixel(tab, ...GEM.fullBox);
    await clickOnPc(tab);
  }

  const lastRow = async (tab: Page) =>
    (await screenText(tab))
      .split("\n")
      .filter((r) => r.trim())
      .pop();

  test("00 cold open", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await typeOnPc(tab, "GEM\n");
      await gemUp(tab);
      await film(tab, shotFor(0), async ({ cue, pace }) => {
        await pace(800);
        await wakeGem(tab);
        await cue("This PC in a chat app");
        await openDriveC(tab);
        await cue("Windows and icons");
        await fillScreen(tab);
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
      const tab = viewer.getByTestId("dos-tab-desktops");
      await pointAt(viewer, tab);
      await tab.click();
      await expect(viewer.getByTestId("dos-card-opengem")).toBeVisible();
      await cue("Each card opens a sheet");
      const card = viewer.getByTestId("dos-card-opengem");
      await pointAt(viewer, card);
      await card.click();
      await expect(viewer.getByTestId("dos-sheet-opengem")).toBeVisible();
      await focus(viewer.getByTestId("dos-command"));
      await cue("The sheet shows its keys");
      await focus(null);
    });
  });

  test("02 opengem", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(2), async ({ cue, pace }) => {
        await pace(500);
        await typed(tab, "GEM\n");
        await cue("It takes a few seconds");
        await expect.poll(() => graphical(tab), { timeout: 30_000 }).toBe(true);
        await cue("Then the drives sit");
        await wakeGem(tab);
        await pointAtPixel(tab, ...GEM.driveC);
      });
    } finally {
      await tab.close();
    }
  });

  test("03 windows and files", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await typeOnPc(tab, "GEM\n");
      await gemUp(tab);
      await wakeGem(tab);
      await film(tab, shotFor(3), async ({ cue, pace }) => {
        await pace(1500);
        await openDriveC(tab);
        await cue("The box in the corner");
        await fillScreen(tab);
        await cue("Double-click a text file");
        await pointAtPixel(tab, ...GEM.readme);
        await clickOnPc(tab, { double: true });
        await cue("The close box");
        await pointAtPixel(tab, ...GEM.viewerClose);
        await clickOnPc(tab);
        await cue("To leave, use the File menu");
        await pointAtPixel(tab, ...GEM.fileMenu);
        await pace(900);
        await pointAtPixel(tab, ...GEM.quit);
        await pace(500);
        await clickOnPc(tab);
        await expect
          .poll(() => graphical(tab), { timeout: 30_000 })
          .toBe(false);
      });
    } finally {
      await tab.close();
    }
  });

  test("04 dos shell", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(4), async ({ cue, pace }) => {
        await pace(400);
        await typed(tab, "DOSSHELL\n");
        await expect
          .poll(() => screenText(tab), { timeout: 30_000 })
          .toContain("README.TXT");
        await cue("Click a folder and press Enter");
        const games = await findOnPc(tab, "GAMES");
        await clickCellOnPc(tab, games.column + 1, games.row);
        await pace(250);
        await pressOnPc(tab, "Enter");
        await expect.poll(() => screenText(tab)).toContain("C:\\GAMES\\*.*");
        await pace(300);
        const zork = await findOnPc(tab, "ZORK");
        await clickCellOnPc(tab, zork.column + 1, zork.row);
        await pace(250);
        await pressOnPc(tab, "Enter");
        await cue("Press Alt for the menus");
        await pressOnPc(tab, "Alt");
        await pace(400);
        await pressOnPc(tab, "Enter");
        await cue("Control and Q leave it");
        await pressOnPc(tab, "Escape");
        await pace(500);
        await pressOnPc(tab, "Ctrl+Q");
        await expect
          .poll(() => lastRow(tab), { timeout: 20_000 })
          .toBe("C:\\GAMES\\ZORK>");
      });
    } finally {
      await tab.close();
    }
  });

  test("05 freedos tui", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(5), async ({ cue, pace }) => {
        await pace(400);
        await typed(tab, "FDTUI\n");
        await cue("Click Internal Applications");
        await expect
          .poll(() => screenText(tab), { timeout: 30_000 })
          .toContain("Internal Applications");
        const bar = await findOnPc(tab, "Internal Applications");
        await clickCellOnPc(tab, bar.column + 2, bar.row);
        await pace(1200);
        await pressOnPc(tab, "Enter");
        await cue("F6 moves the keys");
        await pressOnPc(tab, "F6");
        await pace(500);
        await typeOnPc(tab, "g");
        await cue("F6 again");
        await pressOnPc(tab, "Escape");
        await pace(300);
        await pressOnPc(tab, "F6");
        await pace(500);
        await typeOnPc(tab, "e");
        await pace(900);
        await pressOnPc(tab, "Enter");
        await expect
          .poll(() => lastRow(tab), { timeout: 20_000 })
          .toBe("C:\\>");
      });
    } finally {
      await tab.close();
    }
  });

  test("06 program manager eternity", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(6), async ({ cue, pace }) => {
        await pace(400);
        await typed(tab, "MENU\n");
        await cue("The Eternal Menu");
        await expect
          .poll(() => screenText(tab), { timeout: 30_000 })
          .toContain("Eternal Menu");
        const eternal = await findOnPc(tab, "Eternal Menu");
        await clickCellOnPc(tab, eternal.column + 3, eternal.row);
        await cue("Alt and F search");
        await pressOnPc(tab, "Alt+F");
        await pace(400);
        await cue("Type chess");
        await typed(tab, "chess");
        await pace(300);
        await pressOnPc(tab, "Enter");
        await cue("Alt and Q leave it");
        await pressOnPc(tab, "Alt+Q");
      });
    } finally {
      await tab.close();
    }
  });

  test("07 which one", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await typeOnPc(tab, "GEM\n");
      await gemUp(tab);
      await wakeGem(tab);
      await film(tab, shotFor(7), async ({ cue, pace }) => {
        await pace(1200);
        await openDriveC(tab);
        await cue("Like menus and the keyboard");
        await fillScreen(tab);
      });
    } finally {
      await tab.close();
    }
  });
});
