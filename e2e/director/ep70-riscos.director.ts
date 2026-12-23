/**
 * Director — EP70, "RISC OS in your browser".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/70-riscos/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (riscos.spec.ts: AC34–AC38; riscos-pc.spec.ts: AC162–AC167).
 * Scenes 1 to 4 are diagrams compose draws: nothing is filmed for them.
 *
 * kestrel's screen is the camera: the chat's desktop, then the Risc PC's own tab;
 * scene 12 is a phone held upright, a browser of its own, laid out as a
 * phone's (`mobile`: the Risc PC's page asks for a wider layout there). Every
 * scene is filmable alone: each opens, off camera, what it needs — the RISC
 * OS window, or a Risc PC freshly started from its ROM in a tab.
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
  changes,
  clickOn,
  DESKTOP,
  doubleClickOn,
  fingerOn,
  fingerTwiceOn,
  holdOn,
  menuOn,
  openFromFiler,
  openRiscosPc,
  pixelsOn,
  pointOn,
  RISC,
  waitForRiscos,
} from "../helpers/riscosPc";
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
const ROOM = "#riscos";
const FRIENDS = ["lumen", "bytebard", "orbit", "nova"];

const EARLIER: Line[] = [
  { by: "lumen", says: "the Acorn desktop, running in a browser tab" },
  { by: "bytebard", says: "RISC OS was made for the very first ARM chips" },
  { by: "orbit", says: "Meteors still plays great, Return to fire" },
  { by: "nova", says: "three mouse buttons, the menus on the middle one" },
];

// The Diversions window's title bar, left of Blocks' tall board: a click
// there brings the window to the front (its scroll bar only gives it focus).
const DIVERSIONS_TITLE = { x: 130, y: 114 };

test.describe.configure({ mode: "serial" });

test.describe("EP70 RISC OS in your browser", () => {
  let cast: Cast;
  let ctx: BrowserContext;
  let viewer: Page;
  let chat: ChatPage;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(8 * 60_000);
    // The Risc PC's static host, through this machine's mirror (arcade-mirror.ts).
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

  const riscosWindow = () => viewer.getByTestId("riscos-window");

  /** Off camera: the RISC OS window closed, so a scene opens it itself. */
  async function windowClosed() {
    await viewer.bringToFront();
    if (await riscosWindow().count()) {
      await riscosWindow().locator('[data-window-control="close"]').click();
      await expect(riscosWindow()).toHaveCount(0);
    }
  }

  /** Off camera: the RISC OS window open, on its first tab. */
  async function windowOpen() {
    await windowClosed();
    await chat.sendMessage("/riscos");
    await expect(riscosWindow()).toBeVisible();
    await expect(viewer.getByTestId("riscos-page-riscos")).toBeVisible();
  }

  /**
   * The camera's drawn pointer shown or hidden in a Risc PC's tab: RISC OS draws
   * its own pointer where the mouse is, and a drawn one over it would be two.
   */
  async function drawnPointer(tab: Page, shown: boolean) {
    await tab.evaluate((on) => {
      const cursor = document.getElementById("director-cursor");
      if (cursor) cursor.style.display = on ? "" : "none";
    }, shown);
  }

  /** Off camera: a Risc PC freshly started from its ROM, in a tab of its own. */
  async function freshPc(): Promise<Page> {
    const tab = await ctx.newPage();
    await openRiscosPc(tab);
    await drawnPointer(tab, false);
    // The pointer rests in the middle of the desktop, out of the way.
    await pointOn(tab, { x: 520, y: 330 });
    return tab;
  }

  /** HostFS's root window, then Diversions, at a person's pace. */
  async function diversions(tab: Page, pace: (ms: number) => Promise<void>) {
    const desktop = await pixelsOn(tab, DESKTOP);
    await clickOn(tab, RISC.bar.hostfs);
    await changes(tab, desktop, DESKTOP);
    await pace(600);
    const root = await pixelsOn(tab, DESKTOP);
    await doubleClickOn(tab, RISC.root.diversions);
    await changes(tab, root, DESKTOP, 0.02);
  }

  test("00 cold open", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera: Meteors already flying when the camera arrives.
      await diversions(tab, (ms) => tab.waitForTimeout(ms));
      await openFromFiler(tab, RISC.diversions.meteors, true);
      await pointOn(tab, { x: 780, y: 520 });
      await film(tab, shotFor(0), async ({ cue, pace }) => {
        await pace(800);
        for (let i = 0; i < 4; i++) await holdOn(tab, "Enter", 90);
        await cue("Meteors was written");
        await holdOn(tab, "z", 400);
        for (let i = 0; i < 5; i++) await holdOn(tab, "Enter", 90);
        await cue("Here's its story");
        await holdOn(tab, "x", 300);
        for (let i = 0; i < 4; i++) await holdOn(tab, "Enter", 90);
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
      await typeOnCamera(chat.chatInput, "/riscos");
      await chat.chatInput.press("Enter");
      await expect(riscosWindow()).toBeVisible();
      await cue("It tells you what the system is");
      await focus(viewer.getByTestId("riscos-page-riscos"));
      await pace(1800);
      const safety = viewer.getByTestId("riscos-tab-safety");
      await pointAt(viewer, safety);
      await safety.click();
      await expect(viewer.getByTestId("riscos-page-safety")).toBeVisible();
      await cue("Every program on the disc has a card");
      await focus(null);
      const games = viewer.getByTestId("riscos-tab-games");
      await pointAt(viewer, games);
      await games.click();
      await expect(viewer.getByTestId("riscos-card-meteors")).toBeVisible();
      await cue("A card's sheet says");
      const card = viewer.getByTestId("riscos-card-meteors");
      await pointAt(viewer, card);
      await card.click();
      await expect(viewer.getByTestId("riscos-sheet-meteors")).toBeVisible();
      await focus(viewer.getByTestId("riscos-command"));
      await restCursor(viewer);
    });
  });

  test("06 a start from the rom", async () => {
    test.setTimeout(4 * 60_000);
    await windowOpen();
    await restCursor(viewer);
    let tab: Page | undefined;
    try {
      await film(viewer, shotFor(6), async ({ cue, follow, pace }) => {
        await pace(400);
        const open = viewer.getByTestId("riscos-open-pc");
        await pointAt(viewer, open);
        const opened = ctx.waitForEvent("page");
        await open.click();
        tab = await opened;
        await follow(tab);
        await drawnPointer(tab, false);
        await cue("There's no saved desktop");
        await cue("A few lines report");
        // The desktop arrives on the last sentence.
        await cue("Then the RISC OS banner");
        await waitForRiscos(tab, 0);
      });
    } finally {
      if (tab) await tab.close();
      await viewer.bringToFront();
    }
  });

  test("07 the icon bar and the filer", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(7), async ({ cue, pace }) => {
        await pace(500);
        await pointOn(tab, { x: 400, y: 545 }, 20);
        await cue("On the left are the discs");
        await pointOn(tab, RISC.bar.cd, 20);
        await pace(500);
        await pointOn(tab, RISC.bar.apps, 20);
        await pace(700);
        await pointOn(tab, RISC.bar.display, 30);
        await pace(500);
        await pointOn(tab, RISC.bar.logo, 12);
        await cue("A click on HostFS");
        const desktop = await pixelsOn(tab, DESKTOP);
        await clickOn(tab, RISC.bar.hostfs);
        await changes(tab, desktop, DESKTOP);
        await cue("A double click opens a folder");
        const root = await pixelsOn(tab, DESKTOP);
        await doubleClickOn(tab, RISC.root.diversions);
        await changes(tab, root, DESKTOP, 0.02);
        await cue("Menu opens a menu");
        await menuOn(tab, { x: 200, y: 250 });
        await pace(1500);
      });
    } finally {
      await tab.close();
    }
  });

  test("08 meteors", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera: the Diversions window open.
      await diversions(tab, (ms) => tab.waitForTimeout(ms));
      await film(tab, shotFor(8), async ({ cue, pace }) => {
        await pace(500);
        await openFromFiler(tab, RISC.diversions.meteors, true);
        await pointOn(tab, { x: 780, y: 520 });
        await cue("Z and X turn the ship");
        await holdOn(tab, "z", 350);
        for (let i = 0; i < 4; i++) await holdOn(tab, "Enter", 90);
        await holdOn(tab, "x", 600);
        for (let i = 0; i < 4; i++) await holdOn(tab, "Enter", 90);
        await cue("Big meteors break");
        for (let round = 0; round < 3; round++) {
          await holdOn(tab, "z", 250);
          for (let i = 0; i < 5; i++) await holdOn(tab, "Enter", 90);
        }
      });
    } finally {
      await tab.close();
    }
  });

  test("09 blocks and patience", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      await diversions(tab, (ms) => tab.waitForTimeout(ms));
      await film(tab, shotFor(9), async ({ cue, pace }) => {
        await pace(500);
        await cue("A double click on Blocks");
        await openFromFiler(tab, RISC.diversions.blocks);
        await cue("One moves left");
        await pointOn(tab, { x: 600, y: 420 });
        for (const key of ["1", "1", "2", "3", "3", "3", "Space"]) {
          await holdOn(tab, key, 110);
          await pace(250);
        }
        await cue("Patience deals");
        // The Diversions window to the front again, then Patience.
        await clickOn(tab, DIVERSIONS_TITLE);
        await pace(300);
        await openFromFiler(tab, RISC.diversions.patience);
      });
    } finally {
      await tab.close();
    }
  });

  test("10 menus and tasks", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(10), async ({ cue, pace }) => {
        await pace(400);
        await menuOn(tab, RISC.bar.logo);
        await cue("A click on the logo opens Tasks");
        await holdOn(tab, "Escape");
        await pace(400);
        const desktop = await pixelsOn(tab, DESKTOP);
        await clickOn(tab, RISC.bar.logo);
        await changes(tab, desktop, DESKTOP);
        await pointOn(tab, { x: 650, y: 200 }, 20);
      });
    } finally {
      await tab.close();
    }
  });

  test("11 draw", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(11), async ({ cue, pace }) => {
        await pace(400);
        const desktop = await pixelsOn(tab, DESKTOP);
        await clickOn(tab, RISC.bar.hostfs);
        await changes(tab, desktop, DESKTOP);
        await cue("Documents, UserGuide, DrawTutor");
        for (const folder of [
          RISC.root.documents,
          RISC.documents.userGuide,
          RISC.userGuide.drawTutor,
        ]) {
          const before = await pixelsOn(tab, DESKTOP);
          await doubleClickOn(tab, folder);
          await changes(tab, before, DESKTOP, 0.02);
          await pace(500);
        }
        const before = await pixelsOn(tab, DESKTOP);
        await doubleClickOn(tab, RISC.drawTutor.map);
        await changes(tab, before, DESKTOP);
        await cue("Its toolbox holds");
        await pointOn(tab, { x: 130, y: 330 }, 20);
        await pace(400);
        await pointOn(tab, { x: 130, y: 400 }, 20);
      });
    } finally {
      await tab.close();
    }
  });

  test("12 on a phone", async () => {
    test.setTimeout(6 * 60_000);
    // A phone held upright: a browser of its own, launched for the phone's
    // frames, laid out as a phone's, with kestrel signed in and #riscos in view.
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

      // Off camera: /riscos and Open RISC OS, and the Risc PC started.
      const input = page.getByTestId("chat-input-field");
      await input.tap();
      await input.fill("/riscos");
      await input.press("Enter");
      await expect(page.getByTestId("riscos-window")).toBeVisible();
      const opened = phoneCtx.waitForEvent("page");
      await page.getByTestId("riscos-open-pc").tap();
      const tab = await opened;
      await waitForRiscos(tab, 1500);
      await film(
        tab,
        shotFor(12),
        async ({ cue, focus, pace }) => {
          await pace(600);
          await cue("The whole screen fits");
          await focus(tab.locator(".hint-touch"));
          await cue("A tap clicks");
          await focus(null);
          const desktop = await pixelsOn(tab, DESKTOP);
          await fingerOn(tab, RISC.bar.hostfs);
          await changes(tab, desktop, DESKTOP);
          await pace(400);
          const root = await pixelsOn(tab, DESKTOP);
          await fingerTwiceOn(tab, RISC.root.diversions);
          await changes(tab, root, DESKTOP, 0.02);
          await cue("And a finger held still");
          await fingerOn(tab, { x: 600, y: 400 }, 900);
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
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera: something open, for Restart to take away.
      await diversions(tab, (ms) => tab.waitForTimeout(ms));
      await film(tab, shotFor(13), async ({ cue, focus, pace }) => {
        await pace(500);
        await focus(tab.locator(".statusbar"));
        await cue("Restart, and the Risc PC starts again");
        await focus(null);
        const restart = tab.locator("#restart");
        await drawnPointer(tab, true);
        await pointAt(tab, restart);
        await restart.click();
        await pace(700);
        await restart.click();
        await restCursor(tab);
        await cue("It's also the way out");
        await waitForRiscos(tab, 0);
        await drawnPointer(tab, false);
      });
    } finally {
      await tab.close();
    }
  });
});
