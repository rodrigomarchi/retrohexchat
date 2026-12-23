/**
 * Director — EP69, "KolibriOS in your browser".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/69-kolibrios/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (kolibrios.spec.ts: AC29–AC33; kolibrios-pc.spec.ts: AC156–AC160).
 * Scenes 1 to 4 are diagrams compose draws: nothing is filmed for them.
 *
 * kestrel's screen is the camera: the chat's desktop, then KolibriOS's own tab;
 * scene 13 is a phone held upright, a browser of its own. Every scene is
 * filmable alone: each opens, off camera, what it needs — the KolibriOS
 * window, or KolibriOS freshly booted from its floppy in a tab.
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
  KOLIBRI,
  openKolibriosPc,
  openProgram,
  programOnKolibriTaskbar,
  waitForKolibrios,
} from "../helpers/kolibriosPc";
import {
  clickOn,
  fingerTap,
  fingerToCornerThen,
  holdOn,
  pointOn,
  typeOn,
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
const ROOM = "#kolibrios";
const FRIENDS = ["lumen", "bytebard", "orbit", "nova"];

const EARLIER: Line[] = [
  { by: "lumen", says: "a whole OS on one floppy, booting in a browser tab" },
  { by: "bytebard", says: "it's written in assembly, the kernel and all" },
  { by: "orbit", says: "Dino beat me again, the cacti come fast" },
  { by: "nova", says: "the Gears demo turns smooth even in the emulator" },
];

// Typing on camera: a person's pace.
const TYPING_MS = 110;
// The Gears demo: the fifth row of 3D Demos' submenu.
const GEARS = KOLIBRI.gears;
// Tinypad's question when it closes: its No button.
const TINYPAD_NO = { x: 757, y: 660 };

test.describe.configure({ mode: "serial" });

test.describe("EP69 KolibriOS in your browser", () => {
  let cast: Cast;
  let ctx: BrowserContext;
  let viewer: Page;
  let chat: ChatPage;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(8 * 60_000);
    // KolibriOS's static host, through this machine's mirror (arcade-mirror.ts).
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

  const kolibriWindow = () => viewer.getByTestId("kolibrios-window");

  /** Off camera: the KolibriOS window closed, so a scene opens it itself. */
  async function windowClosed() {
    await viewer.bringToFront();
    if (await kolibriWindow().count()) {
      await kolibriWindow().locator('[data-window-control="close"]').click();
      await expect(kolibriWindow()).toHaveCount(0);
    }
  }

  /** Off camera: the KolibriOS window open, on its first tab. */
  async function windowOpen() {
    await windowClosed();
    await chat.sendMessage("/kolibrios");
    await expect(kolibriWindow()).toBeVisible();
    await expect(viewer.getByTestId("kolibrios-page-kolibrios")).toBeVisible();
  }

  /**
   * The camera's drawn pointer shown or hidden in KolibriOS's tab: KolibriOS
   * draws its own pointer, and the drawn one, resting at the frame's edge,
   * would show there as a sliver.
   */
  async function drawnPointer(tab: Page, shown: boolean) {
    await tab.evaluate((on) => {
      const cursor = document.getElementById("director-cursor");
      if (cursor) cursor.style.display = on ? "" : "none";
    }, shown);
  }

  /** Off camera: KolibriOS freshly booted from its floppy, in a tab of its own. */
  async function freshPc(): Promise<Page> {
    const tab = await ctx.newPage();
    await openKolibriosPc(tab);
    await restCursor(tab);
    await drawnPointer(tab, false);
    return tab;
  }

  /** Text typed on KolibriOS a key at a time, as a person types it. */
  async function typed(tab: Page, text: string, gapMs = TYPING_MS) {
    for (const ch of text) {
      if (ch === "\n") await holdOn(tab, "Enter", 80);
      else await typeOn(tab, ch);
      await tab.waitForTimeout(gapMs);
    }
  }

  async function programCloses(tab: Page) {
    await holdOn(tab, "Alt+F4", 300);
    await expect
      .poll(() => programOnKolibriTaskbar(tab), { timeout: 15_000 })
      .toBe(false);
  }

  /** The Menu, then 3D Demos, then Gears. */
  async function gears(tab: Page, pace: (ms: number) => Promise<void>) {
    await clickOn(tab, KOLIBRI.menu);
    await pace(700);
    await clickOn(tab, KOLIBRI.menuRows.demos3d);
    await pace(900);
    await clickOn(tab, GEARS);
    await expect
      .poll(() => programOnKolibriTaskbar(tab), { timeout: 20_000 })
      .toBe(true);
  }

  test("00 cold open", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera: Gears already turning when the camera arrives.
      await gears(tab, (ms) => tab.waitForTimeout(ms));
      await pointOn(tab, { x: 700, y: 420 });
      await film(tab, shotFor(0), async ({ cue, pace }) => {
        await pace(1500);
        await cue("All of it fits on one floppy");
        await clickOn(tab, KOLIBRI.tetris);
        await pace(1500);
        for (let i = 0; i < 4; i++) await holdOn(tab, "ArrowLeft", 150);
        await cue("Here's its story");
        for (let i = 0; i < 3; i++) await holdOn(tab, "ArrowRight", 150);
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
      await typeOnCamera(chat.chatInput, "/kolibrios");
      await chat.chatInput.press("Enter");
      await expect(kolibriWindow()).toBeVisible();
      await cue("It tells you what the system is");
      await focus(viewer.getByTestId("kolibrios-page-kolibrios"));
      await pace(1800);
      const safety = viewer.getByTestId("kolibrios-tab-safety");
      await pointAt(viewer, safety);
      await safety.click();
      await expect(viewer.getByTestId("kolibrios-page-safety")).toBeVisible();
      await cue("Every program on the floppy has a card");
      await focus(null);
      const games = viewer.getByTestId("kolibrios-tab-games");
      await pointAt(viewer, games);
      await games.click();
      await expect(viewer.getByTestId("kolibrios-card-tetris")).toBeVisible();
      await cue("A card's sheet says");
      const card = viewer.getByTestId("kolibrios-card-tetris");
      await pointAt(viewer, card);
      await card.click();
      await expect(viewer.getByTestId("kolibrios-sheet-tetris")).toBeVisible();
      await focus(viewer.getByTestId("kolibrios-command"));
      await restCursor(viewer);
    });
  });

  test("06 a boot from the floppy", async () => {
    test.setTimeout(4 * 60_000);
    await windowOpen();
    await restCursor(viewer);
    let tab: Page | undefined;
    try {
      await film(viewer, shotFor(6), async ({ cue, follow, pace }) => {
        await pace(400);
        const open = viewer.getByTestId("kolibrios-open-pc");
        await pointAt(viewer, open);
        const opened = ctx.waitForEvent("page");
        await open.click();
        tab = await opened;
        await follow(tab);
        await restCursor(tab);
        await drawnPointer(tab, false);
        await cue("There's no saved desktop here");
        await cue("A settings screen waits");
        // The desktop arrives on the last sentence.
        await cue("And there's the desktop");
        await waitForKolibrios(tab, 0);
      });
    } finally {
      if (tab) await tab.close();
      await viewer.bringToFront();
    }
  });

  test("07 one click", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(7), async ({ cue, pace }) => {
        await pace(500);
        await pointOn(tab, { x: 700, y: 500 });
        await pace(400);
        await pointOn(tab, { x: 900, y: 600 });
        await cue("Tetris opens at once");
        await openProgram(tab, KOLIBRI.tetris);
        await cue("The arrow keys move");
        for (let i = 0; i < 3; i++) await holdOn(tab, "ArrowLeft", 150);
        await pace(500);
        for (let i = 0; i < 5; i++) await holdOn(tab, "ArrowRight", 150);
        await cue("Alt and F4 close any window");
        await programCloses(tab);
      });
    } finally {
      await tab.close();
    }
  });

  test("08 dino", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(8), async ({ cue, pace }) => {
        await pace(400);
        await openProgram(tab, KOLIBRI.dino);
        await cue("Space jumps");
        await holdOn(tab, "Space", 200);
        for (let i = 0; i < 4; i++) {
          await pace(900);
          await holdOn(tab, "Space", 200);
        }
        await cue("One cactus too many");
      });
    } finally {
      await tab.close();
    }
  });

  test("09 the menu and the 3d demos", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(9), async ({ cue, pace }) => {
        await pace(500);
        await clickOn(tab, KOLIBRI.menu);
        await cue("3D Demos holds");
        await clickOn(tab, KOLIBRI.menuRows.demos3d);
        await cue("Gears turns three gears");
        await clickOn(tab, GEARS);
        await expect
          .poll(() => programOnKolibriTaskbar(tab), { timeout: 20_000 })
          .toBe(true);
        await cue("The 2D demos are there too");
        await clickOn(tab, KOLIBRI.menu);
        await pace(700);
        await clickOn(tab, KOLIBRI.menuRows.demos2d);
        await cue("FireWork fills its window");
        await clickOn(tab, KOLIBRI.fireWork);
      });
    } finally {
      await tab.close();
    }
  });

  test("10 the game center", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(10), async ({ pace }) => {
        await pace(500);
        await clickOn(tab, KOLIBRI.menu);
        await pace(800);
        await clickOn(tab, KOLIBRI.menuRows.gameCenter);
        await expect
          .poll(() => programOnKolibriTaskbar(tab), { timeout: 20_000 })
          .toBe(true);
      });
    } finally {
      await tab.close();
    }
  });

  test("11 tinypad and the shell", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(11), async ({ cue, pace }) => {
        await openProgram(tab, KOLIBRI.tinypad, 300);
        await cue("Tinypad is a text editor");
        await typed(tab, "Hello!");
        await cue("Close it, and it asks");
        await holdOn(tab, "Alt+F4", 250);
        await cue("Here, the answer is no");
        await clickOn(tab, TINYPAD_NO);
        await expect
          .poll(() => programOnKolibriTaskbar(tab), { timeout: 15_000 })
          .toBe(false);
        await cue("The Shell is a command line");
        await openProgram(tab, KOLIBRI.shell, 400);
        await typed(tab, "help\n", 70);
      });
    } finally {
      await tab.close();
    }
  });

  test("12 the file manager", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(12), async ({ pace }) => {
        await pace(500);
        await openProgram(tab, KOLIBRI.eolite);
      });
    } finally {
      await tab.close();
    }
  });

  test("13 on a phone", async () => {
    test.setTimeout(6 * 60_000);
    // A phone held upright: a browser of its own, launched for the phone's
    // frames, with kestrel signed in on it and #kolibrios in view.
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

      // Off camera: /kolibrios and Open KolibriOS; the floppy's boot outlasts a
      // sentence, so the camera arrives as it boots.
      const input = page.getByTestId("chat-input-field");
      await input.tap();
      await input.fill("/kolibrios");
      await input.press("Enter");
      await expect(page.getByTestId("kolibrios-window")).toBeVisible();
      const opened = phoneCtx.waitForEvent("page");
      await page.getByTestId("kolibrios-open-pc").tap();
      const tab = await opened;
      await tab.waitForTimeout(3000);
      await film(
        tab,
        shotFor(13),
        async ({ cue, focus }) => {
          await cue("There's nothing to install");
          await waitForKolibrios(tab, 0);
          await cue("Under the screen");
          await focus(tab.locator(".hint-touch"));
          await cue("Your finger is a touchpad");
          await focus(null);
          await fingerToCornerThen(tab, { dx: 20, dy: -11 }, 6);
          await cue("There's the menu");
          await fingerTap(tab, 250);
        },
        PHONE_CAMERA,
      );
      await tab.close();
      await phoneCtx.close();
    } finally {
      await phone.close();
    }
  });

  test("14 restart", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera: something open, for Restart to take away.
      await openProgram(tab, KOLIBRI.tetris);
      await film(tab, shotFor(14), async ({ cue, focus, pace }) => {
        await pace(500);
        await focus(tab.locator(".statusbar"));
        await cue("Restart, and KolibriOS boots");
        await focus(null);
        const restart = tab.locator("#restart");
        await drawnPointer(tab, true);
        await pointAt(tab, restart);
        await restart.click();
        await pace(700);
        await restart.click();
        await restCursor(tab);
        await drawnPointer(tab, false);
        await cue("KolibriOS, free");
      });
    } finally {
      await tab.close();
    }
  });
});
