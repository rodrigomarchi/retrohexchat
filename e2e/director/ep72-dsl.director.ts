/**
 * Director — EP72, "Damn Small Linux in your browser".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/72-dsl/script.md`; every
 * beat is a flow a spec in `e2e/tests/` already proves — its ID is in the
 * script (dsl.spec.ts: AC44–AC48; dsl-pc.spec.ts: AC173–AC177). Scenes 1 to 4
 * are diagrams compose draws: nothing is filmed for them.
 *
 * kestrel's screen is the camera: the chat's desktop, then the PC's own tab;
 * scene 12 is a phone held upright, a browser of its own. Every scene is
 * filmable alone: each boots, off camera, a PC of its own (the CD boots
 * afresh every time, about a minute through this machine's mirror).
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
  countSound,
  DSL,
  DSL_PC_BASE,
  keyOn,
  MENU,
  openDslPc,
  openProgram,
  Point,
  raiseMenu,
  SOUND_DRIVER,
  soundSince,
  typeSlowly,
  waitForDillo,
  waitForDsl,
  menuOnScreen,
  windowOpenedBy,
} from "../helpers/dslPc";
import {
  clickOn,
  fingerStroke,
  fingerTap,
  pixelsOn,
  pointOn,
  pressOn,
  Region,
  rightClickOn,
  waitForV86,
} from "../helpers/v86Desktop";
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
  typeOnCamera,
} from "./shots";

const PASSWORD = "retro1998";
const NICK = "kestrel";
const ROOM = "#dsl";
const FRIENDS = ["lumen", "bytebard", "orbit", "nova"];

const EARLIER: Line[] = [
  {
    by: "lumen",
    says: "a whole Linux desktop in fifty megabytes, booting in a tab",
  },
  { by: "bytebard", says: "I carried DSL on a business-card CD back in 2004" },
  { by: "orbit", says: "Minesweeper with a penguin, still the best one" },
  {
    by: "nova",
    says: "the XMMS sheet has the command that switches the sound on",
  },
];

/** A point inside a window, from its top-left corner. */
const at = (corner: Point, dx: number, dy: number): Point => ({
  x: corner.x + dx,
  y: corner.y + dy,
});

/** Minesweeper's easy field: its squares, 48 px apart, from the window's corner. */
const square = (mines: Point, col: number, row: number) =>
  at(mines, 33 + col * 48, 72 + row * 48);

/** How many of a region's pixels pass a colour test (as dsl-pc.spec.ts). */
async function pixelsLike(
  page: Page,
  region: Region,
  colour: (r: number, g: number, b: number) => boolean,
): Promise<number> {
  const data = await pixelsOn(page, region);
  let n = 0;
  for (let i = 0; i < data.length; i += 4)
    if (colour(data[i], data[i + 1], data[i + 2])) n++;
  return n;
}
const grey = (r: number, g: number, b: number) =>
  Math.abs(r - g) < 12 && Math.abs(g - b) < 12 && r > 120 && r < 200;
const mineRed = (r: number, g: number, b: number) =>
  r > 200 && g < 60 && b < 60;
const cell = (p: Point): Region => ({ x: p.x - 12, y: p.y - 12, w: 24, h: 24 });

/** A click on a covered square; a mine ends the game, and F2 deals a new one. */
async function uncover(page: Page, mines: Point, col: number, row: number) {
  const target = square(mines, col, row);
  for (let tries = 0; tries < 6; tries++) {
    await clickOn(page, target);
    await page.waitForTimeout(900);
    if ((await pixelsLike(page, cell(target), mineRed)) < 50) return;
    await keyOn(page, "F2");
    await page.waitForTimeout(1200);
  }
  throw new Error("Minesweeper: every click found a mine");
}

/** The first covered square of the field, for a flag. */
async function coveredSquare(page: Page, mines: Point): Promise<Point> {
  for (let i = 0; i < 64; i++) {
    const candidate = square(mines, i % 8, Math.floor(i / 8));
    if ((await pixelsLike(page, cell(candidate), grey)) > 300) return candidate;
  }
  throw new Error("Minesweeper: no covered square left");
}

test.describe.configure({ mode: "serial" });

test.describe("EP72 Damn Small Linux in your browser", () => {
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

  const dslWindow = () => viewer.getByTestId("dsl-window");

  /** Off camera: the DSL window closed, so a scene opens it itself. */
  async function windowClosed() {
    await viewer.bringToFront();
    if (await dslWindow().count()) {
      await dslWindow().locator('[data-window-control="close"]').click();
      await expect(dslWindow()).toHaveCount(0);
    }
  }

  /** Off camera: the DSL window open, on its first tab. */
  async function windowOpen() {
    await windowClosed();
    await chat.sendMessage("/dsl");
    await expect(dslWindow()).toBeVisible();
    await expect(viewer.getByTestId("dsl-page-dsl")).toBeVisible();
  }

  /**
   * The camera's drawn pointer shown or hidden in the PC's tab: X draws its
   * own pointer where the mouse is, and a drawn one over it would be two.
   */
  async function drawnPointer(tab: Page, shown: boolean) {
    await tab.evaluate((on) => {
      const cursor = document.getElementById("director-cursor");
      if (cursor) cursor.style.display = on ? "" : "none";
    }, shown);
  }

  /** Off camera: a PC freshly booted in a tab of its own, at its desktop. */
  async function freshPc(): Promise<Page> {
    const tab = await ctx.newPage();
    await openDslPc(tab);
    await drawnPointer(tab, false);
    return tab;
  }

  test("00 cold open", async () => {
    test.setTimeout(6 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera: Minesweeper's easy field, a first square uncovered.
      const mines = await openProgram(tab, "minesweeper");
      await typeSlowly(tab, "1");
      await tab.waitForTimeout(1500);
      await uncover(tab, mines, 7, 7);
      await pointOn(tab, DSL.rest);
      await film(tab, shotFor(0), async ({ cue, pace }) => {
        await pace(800);
        await cue("It runs here");
        await rightClickOn(tab, await coveredSquare(tab, mines));
        await pace(600);
        await cue("Here's its story");
        await pointOn(tab, at(mines, 300, 330));
        await pace(800);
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
      await pace(500);
      await typeOnCamera(chat.chatInput, "/dsl");
      await chat.chatInput.press("Enter");
      await expect(dslWindow()).toBeVisible();
      await cue("It tells you what Damn Small Linux is");
      await focus(viewer.getByTestId("dsl-page-dsl"));
      await pace(1800);
      const safety = viewer.getByTestId("dsl-tab-safety");
      await pointAt(viewer, safety);
      await safety.click();
      await expect(viewer.getByTestId("dsl-page-safety")).toBeVisible();
      await cue("Every program has a card");
      await focus(null);
      const apps = viewer.getByTestId("dsl-tab-apps");
      await pointAt(viewer, apps);
      await apps.click();
      await expect(viewer.getByTestId("dsl-card-xmms")).toBeVisible();
      await cue("A card's sheet says");
      const card = viewer.getByTestId("dsl-card-xmms");
      await pointAt(viewer, card);
      await card.click();
      const sheet = viewer.getByTestId("dsl-sheet-xmms");
      await expect(sheet).toBeVisible();
      await focus(viewer.getByTestId("dsl-command"));
      await restCursor(viewer);
    });
  });

  test("06 the boot", async () => {
    test.setTimeout(5 * 60_000);
    await windowOpen();
    await restCursor(viewer);
    let tab: Page | undefined;
    try {
      await film(viewer, shotFor(6), async ({ cue, follow }) => {
        const open = viewer.getByTestId("dsl-open-pc");
        await pointAt(viewer, open);
        const opened = ctx.waitForEvent("page");
        await open.click();
        tab = await opened;
        await follow(tab);
        await waitForV86(tab, "rhcDsl");
        await drawnPointer(tab, false);
        await cue("First comes the CD's boot prompt");
        await tab.waitForTimeout(1500);
        await pressOn(tab, "Enter");
        await cue("And Dillo, a browser small enough");
        await waitForDillo(tab);
      });
    } finally {
      if (tab) await tab.close();
      await viewer.bringToFront();
    }
  });

  test("07 the desktop", async () => {
    test.setTimeout(5 * 60_000);
    // Off camera: booted as far as Dillo's Getting Started, which the scene closes.
    const tab = await ctx.newPage();
    try {
      await tab.goto(DSL_PC_BASE + "index.html");
      await waitForV86(tab, "rhcDsl");
      await drawnPointer(tab, false);
      await pressOn(tab, "Enter");
      await waitForDillo(tab);
      await tab.waitForTimeout(3000);
      await film(tab, shotFor(7), async ({ cue, pace }) => {
        await pace(800);
        await keyOn(tab, "Alt+F4");
        await cue("Icons down the left");
        await waitForDsl(tab, 0);
        await pointOn(tab, { x: 120, y: 200 });
        await pace(700);
        await pointOn(tab, { x: 950, y: 120 });
        await cue("The DSL button at the bottom left");
        await raiseMenu(tab);
        await cue("Apps, Games, System");
        for (const row of [MENU.beaver[0], MENU.solitaire[0], MENU.cpanel[0]]) {
          await pointOn(tab, row);
          await pace(1300);
        }
        await keyOn(tab, "Escape");
        await pointOn(tab, DSL.rest);
      });
    } finally {
      await tab.close();
    }
  });

  test("08 games", async () => {
    test.setTimeout(6 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(8), async ({ cue, pace }) => {
        await pace(400);
        const mines = await openProgram(tab, "minesweeper", 1500);
        await cue("In Minesweeper, the one key");
        await typeSlowly(tab, "1");
        await pace(1200);
        await uncover(tab, mines, 7, 7);
        await cue("A right click plants a flag");
        await rightClickOn(tab, await coveredSquare(tab, mines));
        await pace(1500);
        await keyOn(tab, "Escape");
        await cue("Mastermind hides a row");
        await openProgram(tab, "mastermind", 1500);
        await typeSlowly(tab, " ");
        await typeSlowly(tab, "oygb", 500);
        await pace(600);
        await keyOn(tab, "Enter");
        await pace(1500);
      });
    } finally {
      await tab.close();
    }
  });

  test("09 office", async () => {
    test.setTimeout(6 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(9), async ({ cue, pace }) => {
        await pace(400);
        const ted = await openProgram(tab, "ted", 2500);
        await cue("File New starts a document");
        await clickOn(tab, at(ted, 29, 31));
        await pace(1000);
        const doc = await windowOpenedBy(
          tab,
          () => clickOn(tab, at(ted, 25, 53)),
          2500,
        );
        await clickOn(tab, at(doc, 300, 180));
        await typeSlowly(tab, "Damn ", 120);
        await keyOn(tab, "Ctrl+B");
        await typeSlowly(tab, "Small", 120);
        await pointOn(tab, DSL.rest);
        await cue("Siag is a spreadsheet");
        await openProgram(tab, "siag", 2500);
        await cue("Type numbers");
        for (const entry of ["5", "0", "=A1+A2"]) {
          await typeSlowly(tab, entry, 150);
          await keyOn(tab, "Enter");
          await pace(500);
          await keyOn(tab, "ArrowDown");
          await pace(400);
        }
        await pace(1500);
      });
    } finally {
      await tab.close();
    }
  });

  test("10 sound", async () => {
    test.setTimeout(6 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(10), async ({ cue, pace }) => {
        await pace(400);
        const xmms = await openProgram(tab, "xmms", 1500);
        const focusPlayer = () => clickOn(tab, at(xmms, 120, 40));
        await cue("Press X");
        await focusPlayer();
        const alert = await windowOpenedBy(
          tab,
          () => typeSlowly(tab, "x"),
          1500,
        );
        await cue("The emulator gives this PC");
        await pace(1500);
        await clickOn(tab, at(alert, 149, 154));
        await cue("Control, Alt, Enter opens a terminal");
        await keyOn(tab, "Ctrl+Alt+Enter");
        await pace(2500);
        await typeSlowly(tab, SOUND_DRIVER + "\n", 50);
        await pace(4000);
        await typeSlowly(tab, "exit\n");
        await pace(1200);
        await cue("Now X plays the tone");
        await focusPlayer();
        await countSound(tab);
        await typeSlowly(tab, "x");
        await expect
          .poll(() => soundSince(tab), { timeout: 10_000 })
          .toBeGreaterThan(50);
        await pace(1800);
        await typeSlowly(tab, "c");
        await pace(1500);
        await typeSlowly(tab, "c");
        await pace(1200);
        await typeSlowly(tab, "v");
      });
    } finally {
      await tab.close();
    }
  });

  test("11 the control panel", async () => {
    test.setTimeout(6 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(11), async ({ cue, pace }) => {
        await pace(400);
        const panel = await openProgram(tab, "cpanel", 1500);
        await cue("Backgrounds lists the pictures");
        await clickOn(tab, at(panel, 356, 39));
        await pace(2500);
        // The selector takes the window manager's next cascade place.
        const selector = at(panel, 20, 21);
        await clickOn(tab, at(selector, 27, 57));
        await pace(600);
        await clickOn(tab, at(selector, 27, 57));
        await pace(800);
        await clickOn(tab, at(selector, 118, 242));
        await cue("It lasts until the PC is closed");
        await pointOn(tab, DSL.rest);
        await pace(1500);
      });
    } finally {
      await tab.close();
    }
  });

  test("12 on a phone", async () => {
    test.setTimeout(8 * 60_000);
    // A phone held upright: a browser of its own, launched for the phone's
    // frames, laid out as a phone's, with kestrel signed in and #dsl in view.
    const phone: Browser = await chromium.launch({
      args: cameraLaunchArgs(PHONE_CAMERA),
    });
    try {
      const phoneCtx = await cameraContext(phone, NICK, {
        phone: true,
        mobile: true,
      });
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

      // Off camera: /dsl, Open the PC, booted to its desktop.
      const input = page.getByTestId("chat-input-field");
      await input.tap();
      await input.fill("/dsl");
      await input.press("Enter");
      await expect(page.getByTestId("dsl-window")).toBeVisible();
      const opened = phoneCtx.waitForEvent("page");
      await page.getByTestId("dsl-open-pc").tap();
      const tab = await opened;
      await waitForV86(tab, "rhcDsl");
      await pressOn(tab, "Enter");
      await waitForDsl(tab);
      await film(
        tab,
        shotFor(12),
        async ({ cue, pace }) => {
          await pace(600);
          await cue("The screen works as a touchpad");
          // From the taskbar, where the pointer rests, up onto the desktop.
          for (let i = 0; i < 3; i++) await fingerStroke(tab, -30, -80);
          await pace(500);
          await fingerStroke(tab, 60, 40);
          await cue("A tap clicks");
          // A tap X misses is tapped again, as a person would.
          await expect(async () => {
            if (!(await menuOnScreen(tab))) await fingerTap(tab, 120);
            await expect
              .poll(() => menuOnScreen(tab), { timeout: 3000 })
              .not.toBeNull();
          }).toPass({ timeout: 20_000 });
        },
        PHONE_CAMERA,
      );
      await tab.close();
      await phoneCtx.close();
    } finally {
      await phone.close();
    }
  });

  test("13 restart", async () => {
    test.setTimeout(6 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera: a game open, for Restart to take away.
      await openProgram(tab, "solitaire");
      await film(tab, shotFor(13), async ({ cue, focus, pace }) => {
        await pace(500);
        await focus(tab.locator(".statusbar"));
        await cue("Restart, and the CD boots again");
        await focus(null);
        const restart = tab.locator("#restart");
        await drawnPointer(tab, true);
        await pointAt(tab, restart);
        await restart.click();
        await pace(700);
        await restart.click();
        await restCursor(tab);
        await drawnPointer(tab, false);
        await cue("Damn Small Linux, free");
        await pace(1500);
      });
    } finally {
      await tab.close();
    }
  });
});
