/**
 * Director — EP68, "ReactOS in your browser".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/68-reactos/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (reactos.spec.ts: AC24–AC28; reactos-pc.spec.ts: AC149–AC155).
 * Scenes 1 to 4 are diagrams compose draws: nothing is filmed for them.
 *
 * kestrel's screen is the camera: the chat's desktop, then ReactOS's own tab;
 * scene 14 is a phone held upright, a browser of its own. Every scene is
 * filmable alone: each opens, off camera, what it needs — the ReactOS window,
 * or ReactOS freshly restored at its desktop in a tab.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import {
  Browser,
  BrowserContext,
  chromium,
  expect,
  Page,
  test,
} from "@playwright/test";
import {
  changedSince,
  clickOnReactos,
  DESKTOP,
  doubleClickOnReactos,
  dragOnReactos,
  fingerTapOnReactos,
  fingerToStartOnReactos,
  maximizeOnReactos,
  openReactosPc,
  pixelsOnReactos,
  pointOnReactos,
  pressOnReactos,
  programOnTaskbar,
  regionOnReactos,
  runBoxOpen,
  SCREEN,
  typeOnReactos,
  waitForReactos,
  yellowOnReactos,
} from "../helpers/reactosPc";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage } from "../pages/ConnectPage";
import { startArcadeMirror } from "./arcade-mirror";
import { cameraLaunchArgs, PHONE_CAMERA } from "./camera";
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
const ROOM = "#reactos";
const FRIENDS = ["lumen", "bytebard", "orbit", "nova"];

const EARLIER: Line[] = [
  {
    by: "lumen",
    says: "a whole ReactOS desktop in a browser tab, still amazed",
  },
  {
    by: "bytebard",
    says: "Solitaire on it is the real deal, the deck and all",
  },
  {
    by: "orbit",
    says: "I left the Matrix screen saver running for ten minutes",
  },
  { by: "nova", says: "it opens at the desktop in seconds, no install at all" },
];

// The screen above the taskbar, whose clock may turn a minute meanwhile.
const ABOVE_TASKBAR = { x: 0, y: 0, w: 800, h: 570 };

// Typing on camera: a person's pace.
const TYPING_MS = 110;

test.describe.configure({ mode: "serial" });

test.describe("EP68 ReactOS in your browser", () => {
  let cast: Cast;
  let ctx: BrowserContext;
  let viewer: Page;
  let chat: ChatPage;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(8 * 60_000);
    // ReactOS's static host, through this machine's mirror (arcade-mirror.ts).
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

  const reactosWindow = () => viewer.getByTestId("reactos-window");

  /** Off camera: the ReactOS window closed, so a scene opens it itself. */
  async function windowClosed() {
    await viewer.bringToFront();
    if (await reactosWindow().count()) {
      await reactosWindow().locator('[data-window-control="close"]').click();
      await expect(reactosWindow()).toHaveCount(0);
    }
  }

  /** Off camera: the ReactOS window open, on its first tab. */
  async function windowOpen() {
    await windowClosed();
    await chat.sendMessage("/reactos");
    await expect(reactosWindow()).toBeVisible();
    await expect(viewer.getByTestId("reactos-page-reactos")).toBeVisible();
  }

  /**
   * The camera's drawn pointer shown or hidden in ReactOS's tab: ReactOS draws
   * its own pointer, and the drawn one, resting at the frame's edge, would
   * show there as a sliver. It is shown only to point at the page's buttons.
   */
  async function drawnPointer(tab: Page, shown: boolean) {
    await tab.evaluate((on) => {
      const cursor = document.getElementById("director-cursor");
      if (cursor) cursor.style.display = on ? "" : "none";
    }, shown);
  }

  /** Off camera: ReactOS freshly restored at its desktop, in a tab of its own. */
  async function freshPc(): Promise<Page> {
    const tab = await ctx.newPage();
    await openReactosPc(tab);
    await restCursor(tab);
    await drawnPointer(tab, false);
    return tab;
  }

  /** Text typed on ReactOS a key at a time, as a person types it. */
  async function typed(tab: Page, text: string) {
    for (const ch of text) {
      if (ch === "\n") await pressOnReactos(tab, "Enter");
      else await typeOnReactos(tab, ch);
      await tab.waitForTimeout(TYPING_MS);
    }
  }

  /** A program started from the Run box, typed on camera. */
  async function run(tab: Page, command: string) {
    await pressOnReactos(tab, "Win+R");
    await expect.poll(() => runBoxOpen(tab), { timeout: 15_000 }).toBe(true);
    await typed(tab, command);
    await tab.waitForTimeout(250);
    await pressOnReactos(tab, "Enter");
  }

  async function programOpens(tab: Page, timeout = 30_000) {
    await expect.poll(() => programOnTaskbar(tab), { timeout }).toBe(true);
  }

  async function programCloses(tab: Page, answer?: string) {
    await pressOnReactos(tab, "Alt+F4");
    if (answer) {
      await tab.waitForTimeout(1500);
      await typeOnReactos(tab, answer);
    }
    await expect
      .poll(() => programOnTaskbar(tab), { timeout: 15_000 })
      .toBe(false);
  }

  /**
   * Resolves once My Computer's window, just opened, shows its drives.
   * Explorer paints the list when the pointer moves over the window after
   * the list is ready, so the pointer moves a little while it waits.
   */
  async function drivesShown(tab: Page, timeout: number) {
    const blank = await pixelsOnReactos(tab, ABOVE_TASKBAR);
    let side = 0;
    await expect(async () => {
      side = 1 - side;
      await pointOnReactos(tab, { x: 320 + side * 40, y: 300 + side * 20 });
      expect(await changedSince(tab, blank, ABOVE_TASKBAR)).toBeGreaterThan(
        0.002,
      );
    }).toPass({ timeout, intervals: [700] });
  }

  /** Whether the Matrix screen saver fills the screen: green over black. */
  async function matrixOn(tab: Page) {
    const { r, g, b } = await regionOnReactos(tab, SCREEN);
    return g > 3 * Math.max(r, b, 1) && g > 15;
  }

  test("00 cold open", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera: the screen saver already raining when the camera arrives.
      await run(tab, "matrix.scr /s");
      await expect.poll(() => matrixOn(tab), { timeout: 20_000 }).toBe(true);
      await tab.waitForTimeout(1500);
      await film(tab, shotFor(0), async ({ cue, pace }) => {
        await pace(1500);
        await cue("written from scratch");
        await pressOnReactos(tab, "Escape");
        await expect.poll(() => matrixOn(tab), { timeout: 10_000 }).toBe(false);
        await cue("Here's where it came from");
        await pace(600);
        await clickOnReactos(tab, DESKTOP.start);
      });
    } finally {
      await tab.close();
    }
  });

  test("05 in the chat", async () => {
    test.setTimeout(3 * 60_000);
    await windowClosed();
    await restCursor(viewer);
    await film(viewer, shotFor(5), async ({ cue, pace, focus }) => {
      await pace(400);
      const trigger = viewer.getByTestId("start-menu-accessories-submenu");
      const entry = viewer.getByTestId("start-menu-item-open_reactos");
      await chat.openStartGroup(trigger, entry);
      await entry.click();
      await expect(reactosWindow()).toBeVisible();
      await cue("The window tells you");
      await focus(viewer.getByTestId("reactos-page-reactos"));
      await pace(1800);
      const safety = viewer.getByTestId("reactos-tab-safety");
      await pointAt(viewer, safety);
      await safety.click();
      await expect(viewer.getByTestId("reactos-page-safety")).toBeVisible();
      await cue("First steps covers");
      const first = viewer.getByTestId("reactos-tab-first-steps");
      await pointAt(viewer, first);
      await first.click();
      await expect(
        viewer.getByTestId("reactos-page-first-steps"),
      ).toBeVisible();
      await cue("Every program has a card");
      const games = viewer.getByTestId("reactos-tab-games");
      await pointAt(viewer, games);
      await games.click();
      await expect(viewer.getByTestId("reactos-card-solitaire")).toBeVisible();
      await cue("A card opens its sheet");
      const card = viewer.getByTestId("reactos-card-solitaire");
      await pointAt(viewer, card);
      await card.click();
      await expect(viewer.getByTestId("reactos-sheet-solitaire")).toBeVisible();
      await focus(viewer.getByTestId("reactos-command"));
      await restCursor(viewer);
    });
  });

  test("06 open ReactOS", async () => {
    test.setTimeout(3 * 60_000);
    await windowOpen();
    await restCursor(viewer);
    let tab: Page | undefined;
    try {
      await film(viewer, shotFor(6), async ({ cue, follow, focus, pace }) => {
        await pace(500);
        const open = viewer.getByTestId("reactos-open-pc");
        await pointAt(viewer, open);
        const opened = ctx.waitForEvent("page");
        await open.click();
        tab = await opened;
        await follow(tab);
        await restCursor(tab);
        await drawnPointer(tab, false);
        await cue("In a few seconds");
        await waitForReactos(tab);
        await cue("Above it, buttons");
        await drawnPointer(tab, true);
        await focus(tab.locator(".toolbar"));
        await pointAt(tab, tab.locator("#restart"));
        await pace(900);
        await pointAt(tab, tab.locator("#fullscreen"));
        await pace(900);
        await pointAt(tab, tab.locator("#ctrl-alt-del"));
        await cue("The licences and the full source code");
        await pointAt(tab, tab.locator("#licences"));
        await pace(900);
        await pointAt(tab, tab.locator("#source"));
        await pace(900);
        await focus(null);
        await restCursor(tab);
        await drawnPointer(tab, false);
      });
    } finally {
      if (tab) await tab.close();
      await viewer.bringToFront();
    }
  });

  test("07 the start menu", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(7), async ({ cue, pace }) => {
        await pace(600);
        await pointOnReactos(tab, { x: 420, y: 300 });
        await pace(400);
        await clickOnReactos(tab, DESKTOP.start);
        await pace(700);
        // The menus open as the sentence names them; Solitaire opens on the
        // sentence after, which is about it.
        await cue("Start opens the menu");
        await pointOnReactos(tab, DESKTOP.programs);
        await pace(800);
        await pointOnReactos(tab, { x: 200, y: DESKTOP.programs.y });
        await clickOnReactos(tab, DESKTOP.games);
        // The submenu is drawn a moment after it opens.
        await pace(1100);
        await clickOnReactos(tab, DESKTOP.solitaire);
        await programOpens(tab);
        await maximizeOnReactos(tab);
        await cue("Click the deck");
        await clickOnReactos(tab, DESKTOP.solitaireDeck);
        await pace(900);
        await clickOnReactos(tab, DESKTOP.solitaireDeck);
        await cue("Alt and F4 close any window");
        await programCloses(tab, "y");
      });
    } finally {
      await tab.close();
    }
  });

  test("08 the run box", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(8), async ({ cue, pace }) => {
        await pace(800);
        await cue("open the Run box");
        await pressOnReactos(tab, "Win+R");
        await expect
          .poll(() => runBoxOpen(tab), { timeout: 15_000 })
          .toBe(true);
        await cue("Type its command");
        await typed(tab, "winmine");
        await pace(300);
        await pressOnReactos(tab, "Enter");
        await programOpens(tab);
        await cue("One click");
        const smiley = await yellowOnReactos(tab);
        expect(smiley).not.toBeNull();
        await clickOnReactos(tab, { x: smiley!.x, y: smiley!.y + 80 });
      });
    } finally {
      await tab.close();
    }
  });

  test("09 paint", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(9), async ({ cue, pace }) => {
        await pace(300);
        // Paint opens on the sentence before the one that names it.
        await run(tab, "mspaint");
        await programOpens(tab);
        await maximizeOnReactos(tab);
        await cue("Pick a tool on the left");
        // A hexagon, the chat's own shape, drawn with the pencil.
        const c = { x: 250, y: 240 };
        const r = 90;
        const corners = Array.from({ length: 7 }, (_, i) => ({
          x: Math.round(c.x + r * Math.cos((Math.PI / 3) * i)),
          y: Math.round(c.y + r * Math.sin((Math.PI / 3) * i)),
        }));
        await dragOnReactos(tab, corners);
        await cue("Lines, rectangles");
        // A speech bubble's tail under it.
        await dragOnReactos(tab, [
          { x: 230, y: 318 },
          { x: 200, y: 370 },
          { x: 270, y: 325 },
        ]);
      });
    } finally {
      await tab.close();
    }
  });

  test("10 wordpad and the calculator", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera: WordPad takes longer than a sentence to open.
      await run(tab, "wordpad");
      await programOpens(tab, 60_000);
      await tab.waitForTimeout(2500);
      await film(tab, shotFor(10), async ({ cue, pace }) => {
        await pace(500);
        await cue("Type, and the letters land");
        await typed(tab, "Hello from the chat!");
        await programCloses(tab, "n");
        await run(tab, "calc");
        await programOpens(tab);
        await cue("Twelve times twelve");
        await typed(tab, "12*12=");
      });
    } finally {
      await tab.close();
    }
  });

  test("11 my computer and the command prompt", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera: Explorer's first look at the drives takes ~20 s under an
      // hourglass; opened once before, My Computer shows them at once.
      await doubleClickOnReactos(tab, DESKTOP.myComputer);
      await programOpens(tab);
      await drivesShown(tab, 60_000);
      await tab.waitForTimeout(1500);
      await programCloses(tab);
      await pointOnReactos(tab, { x: 420, y: 300 });
      await film(tab, shotFor(11), async ({ cue, pace }) => {
        await pace(800);
        await cue("Double-click My Computer");
        await doubleClickOnReactos(tab, DESKTOP.myComputer);
        await programOpens(tab);
        // Opened before, it lists the drives at once once the pointer
        // comes over it.
        await pointOnReactos(tab, { x: 330, y: 260 });
        await pace(500);
        await pointOnReactos(tab, { x: 360, y: 300 });
        // Its drives on screen for a while, then the prompt opens while
        // Explorer is being described.
        await pace(3000);
        await programCloses(tab);
        await run(tab, "cmd");
        await programOpens(tab);
        await cue("Type VER");
        await typed(tab, "ver\n");
      });
    } finally {
      await tab.close();
    }
  });

  test("12 control alt delete", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(12), async ({ cue, pace }) => {
        await pace(500);
        const button = tab.locator("#ctrl-alt-del");
        await drawnPointer(tab, true);
        await pointAt(tab, button);
        await cue("so the page has a button");
        await button.click();
        await restCursor(tab);
        await drawnPointer(tab, false);
        await cue("ReactOS answers");
        // Its Task Manager button (its Alt+T does not reach it through v86),
        // a sentence early: the Task Manager takes seconds to open. Then the
        // Processes tab: what is running.
        await clickOnReactos(tab, DESKTOP.securityTaskManager);
        await cue("Task Manager shows");
        await expect
          .poll(
            async () => {
              const { r, g, b, spread } = await regionOnReactos(
                tab,
                DESKTOP.taskManagerList,
              );
              return (r + g + b) / 3 > 245 && spread < 15;
            },
            { timeout: 20_000 },
          )
          .toBe(true);

        await cue("Its Processes tab");
        await clickOnReactos(tab, DESKTOP.taskManagerProcesses);
      });
    } finally {
      await tab.close();
    }
  });

  test("13 screen savers", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(13), async ({ cue, pace }) => {
        await pace(500);
        await run(tab, "matrix.scr /s");
        await expect.poll(() => matrixOn(tab), { timeout: 20_000 }).toBe(true);
        await cue("Any key");
        await pressOnReactos(tab, "Escape");
      });
    } finally {
      await tab.close();
    }
  });

  test("14 on a phone", async () => {
    test.setTimeout(5 * 60_000);
    // A phone held upright: a browser of its own, launched for the phone's
    // frames, with kestrel signed in on it and #reactos in view.
    const phone: Browser = await chromium.launch({
      args: cameraLaunchArgs(PHONE_CAMERA),
    });
    try {
      const phoneCtx = await cameraContext(phone, NICK, { phone: true });
      const page = await phoneCtx.newPage();
      const connect = new ConnectPage(page);
      const phoneChat = new ChatPage(page);
      await connect.open();
      await connect.signIn(NICK, PASSWORD);
      await phoneChat.waitUntilConnected();
      await turnTipsOff(page, NICK);
      await phoneChat.waitUntilConnected();
      await phoneChat.switchToTab(ROOM);
      await page.bringToFront();

      let tab: Page | undefined;
      await film(
        page,
        shotFor(14),
        async ({ cue, follow, pace }) => {
          await pace(700);
          const input = page.getByTestId("chat-input-field");
          await input.tap();
          await input.pressSequentially("/reactos", { delay: TYPING_MS });
          await input.press("Enter");
          await expect(page.getByTestId("reactos-window")).toBeVisible();
          await pace(600);
          const open = page.getByTestId("reactos-open-pc");
          const opened = phoneCtx.waitForEvent("page");
          await open.tap();
          tab = await opened;
          await follow(tab);
          await cue("It's the same ReactOS");
          await waitForReactos(tab);
          // The pointer is on its way to Start as the finger is explained.
          await fingerToStartOnReactos(tab);
          await cue("A tap clicks");
          await fingerTapOnReactos(tab);
        },
        PHONE_CAMERA,
      );
      if (tab) await tab.close();
      await phoneCtx.close();
    } finally {
      await phone.close();
    }
  });

  test("15 nothing is kept", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera: something open, for Restart to take away.
      await run(tab, "notepad");
      await programOpens(tab);
      await typed(tab, "This will be gone");
      await film(tab, shotFor(15), async ({ cue, focus, pace }) => {
        await pace(500);
        await focus(tab.locator(".statusbar"));
        await cue("Press Restart");
        await focus(null);
        const restart = tab.locator("#restart");
        await drawnPointer(tab, true);
        await pointAt(tab, restart);
        await restart.click();
        await pace(700);
        await restart.click();
        await restCursor(tab);
        await drawnPointer(tab, false);
        await waitForReactos(tab);
        await cue("So try anything");
      });
    } finally {
      await tab.close();
    }
  });
});
