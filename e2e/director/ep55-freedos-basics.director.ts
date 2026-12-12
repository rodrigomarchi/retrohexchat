/**
 * Director — EP55, "A DOS PC in your browser: FreeDOS, the basics".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/55-freedos-basics/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (dos.spec.ts: AC17, AC20, AC23; dos-pc.spec.ts: AC54–AC57).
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
  findOnPc,
  openDosPc,
  pressOnPc,
  promptBack,
  screenRows,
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
const FRIENDS = ["lumen", "bytebard", "orbit", "vesper"];

const EARLIER: Line[] = [
  { by: "lumen", says: "booted the DOS Prompt at lunch, it took five seconds" },
  { by: "bytebard", says: "typed GAMES and lost an hour to Commander Keen" },
  { by: "orbit", says: "MENU is easier if you forget the commands" },
];

// Typing on camera: a person's pace, slower than the proof's.
const TYPING_MS = 90;

test.describe.configure({ mode: "serial" });

test.describe("EP55 FreeDOS, the basics", () => {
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

  async function command(tab: Page, line: string) {
    await typed(tab, line);
    await promptBack(tab);
  }

  test("00 cold open", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(0), async ({ cue, pace }) => {
        await pace(1200);
        await typed(tab, "DIR /W\n");
        // The menu takes seconds to draw: it starts a sentence early.
        await cue("It boots in seconds");
        await typed(tab, "MENU\n");
      });
    } finally {
      await tab.close();
    }
  });

  test("01 what it is", async () => {
    test.setTimeout(3 * 60_000);
    await windowClosed();
    await restCursor(viewer);
    await film(viewer, shotFor(1), async ({ cue, pace, focus }) => {
      await pace(400);
      const trigger = viewer.getByTestId("start-menu-accessories-submenu");
      const entry = viewer.getByTestId("start-menu-item-open_dos");
      await chat.openStartGroup(trigger, entry);
      await entry.click();
      await expect(dosWindow()).toBeVisible();
      await cue("DOS was the system");
      await focus(viewer.getByTestId("dos-sheet-screen"));
      await cue("This PC runs FreeDOS");
      await focus(viewer.getByTestId("dos-page-freedos"));
      await cue("How it works explains");
      await focus(null);
      const tab = viewer.getByTestId("dos-tab-safety");
      await pointAt(viewer, tab);
      await tab.click();
      await expect(viewer.getByTestId("dos-page-safety")).toBeVisible();
    });
  });

  test("02 open the PC", async () => {
    test.setTimeout(3 * 60_000);
    await windowOpen();
    await restCursor(viewer);
    let tab: Page | undefined;
    try {
      await film(viewer, shotFor(2), async ({ cue, follow, pace }) => {
        await pace(500);
        const open = viewer.getByTestId("dos-open-pc");
        await pointAt(viewer, open);
        const opened = ctx.waitForEvent("page");
        await open.click();
        tab = await opened;
        await follow(tab);
        await tab.waitForFunction(() => (window as any).rhcDos, null, {
          timeout: 60_000,
        });
        await cue("In a few seconds");
        await tab.evaluate(() => (window as any).rhcDos.ready);
        await cue("The first screen tells you");
        await expect
          .poll(() => screenText(tab!))
          .toContain("Type MENU for the programs");
      });
    } finally {
      if (tab) await tab.close();
      await viewer.bringToFront();
    }
  });

  test("03 getting around", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(3), async ({ cue, pace }) => {
        await pace(600);
        await command(tab, "DIR /W\n");
        await cue("Names in brackets are folders");
        await cue("CD moves into a folder");
        await command(tab, "CD \\GAMES\n");
        await cue("Here, every game");
        await command(tab, "DIR /W\n");
        await cue("CD backslash goes back");
        await command(tab, "CD \\\n");
      });
    } finally {
      await tab.close();
    }
  });

  test("04 help", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(4), async ({ cue, pace }) => {
        await pace(500);
        await typed(tab, "HELP\n");
        await expect
          .poll(() => screenText(tab), { timeout: 20_000 })
          .toContain("Welcome to the FreeDOS Help");
        await cue("Alt and X close it");
        await pressOnPc(tab, "Alt+X");
        await expect.poll(() => screenText(tab)).toMatch(/C:\\>\s*$/);
      });
    } finally {
      await tab.close();
    }
  });

  test("05 the games", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(5), async ({ cue, pace }) => {
        await pace(500);
        await typed(tab, "GAMES\n");
        await expect
          .poll(() => screenText(tab))
          .toContain("The games on this PC.");
        await cue("Type a command");
        await typed(tab, "q");
        await expect
          .poll(async () => (await screenRows(tab)).filter((r) => r).pop())
          .toBe("C:\\>");
        await typed(tab, "KEEN1\n");
        await cue("KEEN1 starts Commander Keen");
        await pace(2500);
        await pressOnPc(tab, "Enter");
        await cue("Keen's own way out");
        await pressOnPc(tab, "Escape");
        await pace(1500);
        await typed(tab, "y");
        await cue("When a game ends");
        await expect
          .poll(async () => (await screenRows(tab)).filter((r) => r).pop(), {
            timeout: 30_000,
          })
          .toMatch(/^C:\\>/);
      });
    } finally {
      await tab.close();
    }
  });

  test("06 menu", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(6), async ({ cue, pace }) => {
        await pace(500);
        await typed(tab, "MENU\n");
        await expect
          .poll(() => screenText(tab), { timeout: 30_000 })
          .toContain("* Tools");
        await cue("Click a menu to open it");
        const desktops = await findOnPc(tab, "* Desktops");
        await clickCellOnPc(tab, desktops.column + 4, desktops.row);
        await expect
          .poll(() => screenText(tab))
          .toMatch(/Menu Title:\s+Desktops/);
        const shell = await findOnPc(tab, "DOS Shell");
        await clickCellOnPc(tab, shell.column + 2, shell.row);
        await pace(600);
        await pressOnPc(tab, "Enter");
        await cue("Here, it is DOS Shell");
        // DOS Shell's own window, drawn after its copyright notice.
        await expect
          .poll(() => screenText(tab), { timeout: 40_000 })
          .toContain("│■│");
        await cue("When a program closes");
        // DOS Shell's window stays a moment into the sentence, then closes.
        await pace(800);
        await tab.evaluate(() =>
          (window as any).rhcDos.emulator.keyboard_send_scancodes(
            [0x1d, 0x10, 0x90, 0x9d],
            30,
          ),
        );
        await expect
          .poll(() => screenText(tab), { timeout: 30_000 })
          .toContain("* Tools");
        await pace(1500);
        await pressOnPc(tab, "Alt+Q");
      });
    } finally {
      await tab.close();
    }
  });

  test("07 the sheets", async () => {
    test.setTimeout(3 * 60_000);
    await windowOpen();
    await restCursor(viewer);
    await film(viewer, shotFor(7), async ({ cue, pace, focus }) => {
      await pace(400);
      const tab = viewer.getByTestId("dos-tab-puzzles");
      await pointAt(viewer, tab);
      await tab.click();
      await expect(viewer.getByTestId("dos-card-vitetris")).toBeVisible();
      await cue("A card opens its sheet");
      const card = viewer.getByTestId("dos-card-vitetris");
      await pointAt(viewer, card);
      await card.click();
      await expect(viewer.getByTestId("dos-sheet-vitetris")).toBeVisible();
      await focus(viewer.getByTestId("dos-command"));
    });
  });

  test("08 nothing is kept", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await ctx.newPage();
    await openDosPc(tab);
    try {
      await film(tab, shotFor(8), async ({ cue, pace, focus }) => {
        await pace(500);
        await focus(tab.locator(".statusbar"));
        await cue("Close the tab or press Restart");
        await focus(null);
        const restart = tab.locator("#restart");
        await pointAt(tab, restart);
        await restart.click();
        await pace(700);
        await restart.click();
        await cue("So try anything you like");
        await tab.waitForFunction(() => (window as any).rhcDos, null, {
          timeout: 60_000,
        });
      });
    } finally {
      await tab.close();
    }
  });
});
