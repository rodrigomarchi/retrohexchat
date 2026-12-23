/**
 * Director — EP71, "The Atari ST in your browser".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/71-atarist/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (atarist.spec.ts: AC39–AC43; atarist-pc.spec.ts: AC168–AC172).
 * Scenes 1 to 4 are diagrams compose draws: nothing is filmed for them.
 *
 * kestrel's screen is the camera: the chat's desktop, then the ST's own tab;
 * scene 14 is a phone held upright, a browser of its own, laid out as a
 * phone's (`mobile`: the page's pad is built for a coarse pointer). Every
 * scene is filmable alone: each opens, off camera, what it needs — the Atari
 * ST window, or an ST freshly started with the floppy the scene plays.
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
  clickOn,
  Disk,
  fingerOnPad,
  holdOn,
  openAtaristPc,
  openIcon,
  pointOn,
  quitToDesktop,
  RAYOID_SCORE,
  playUntil,
  startRayoid,
  ST,
  startFrog,
  startGame,
  waitForAtarist,
  waitForDesktop,
  waitForProgram,
} from "../helpers/ataristPc";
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
const ROOM = "#atarist";
const FRIENDS = ["lumen", "bytebard", "orbit", "nova"];

const EARLIER: Line[] = [
  {
    by: "lumen",
    says: "an Atari ST in a browser tab, the green desktop and all",
  },
  { by: "bytebard", says: "my dad made music on one of these, MIDI built in" },
  { by: "orbit", says: "Nova Defense plays great, space to fire" },
  {
    by: "nova",
    says: "pick a floppy in the Disk list and it boots right into it",
  },
];

/** The AUTO folder's icon, in Disk A's window as EmuTOS opens it. */
const AUTO_FOLDER = { x: 111, y: 178 };

test.describe.configure({ mode: "serial" });

test.describe("EP71 The Atari ST in your browser", () => {
  let cast: Cast;
  let ctx: BrowserContext;
  let viewer: Page;
  let chat: ChatPage;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(8 * 60_000);
    // The ST's static host, through this machine's mirror (arcade-mirror.ts).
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

  const ataristWindow = () => viewer.getByTestId("atarist-window");

  /** Off camera: the Atari ST window closed, so a scene opens it itself. */
  async function windowClosed() {
    await viewer.bringToFront();
    if (await ataristWindow().count()) {
      await ataristWindow().locator('[data-window-control="close"]').click();
      await expect(ataristWindow()).toHaveCount(0);
    }
  }

  /** Off camera: the Atari ST window open, on its first tab. */
  async function windowOpen() {
    await windowClosed();
    await chat.sendMessage("/atarist");
    await expect(ataristWindow()).toBeVisible();
    await expect(viewer.getByTestId("atarist-page-atarist")).toBeVisible();
  }

  /**
   * The camera's drawn pointer shown or hidden in the ST's tab: the ST draws
   * its own pointer where the mouse is, and a drawn one over it would be two.
   */
  async function drawnPointer(tab: Page, shown: boolean) {
    await tab.evaluate((on) => {
      const cursor = document.getElementById("director-cursor");
      if (cursor) cursor.style.display = on ? "" : "none";
    }, shown);
  }

  /**
   * Off camera: an ST freshly started in a tab of its own, with a floppy (its
   * program drawn, past any intro) or none (the desktop).
   */
  async function freshPc(disk?: Disk): Promise<Page> {
    const tab = await ctx.newPage();
    await openAtaristPc(tab, disk);
    await drawnPointer(tab, false);
    if (disk) await waitForProgram(tab);
    else {
      await waitForDesktop(tab);
      // The pointer rests low on the desktop, out of the way; a program's
      // screen is left alone.
      await pointOn(tab, { x: 600, y: 380 });
    }
    return tab;
  }

  /**
   * The mouse taken off the ST's screen by its right edge, then up to the
   * toolbar's height: a way across the screen's top would rest on its menu
   * bar, and GEM drops a menu wherever the pointer rests there.
   */
  async function leaveScreenUp(tab: Page) {
    const box = (await tab.locator("#EstyJsOutput").boundingBox())!;
    const x = box.x + box.width + 30;
    await tab.mouse.move(x, box.y + box.height * 0.8, { steps: 10 });
    await tab.mouse.move(x, box.y - 20, { steps: 10 });
  }

  /** The Disk list picks `disk`: the page starts the ST again with it. */
  async function pickDisk(tab: Page, disk: Disk) {
    await drawnPointer(tab, true);
    const list = tab.locator("#disk");
    await pointAt(tab, list);
    await list.selectOption(disk);
    await expect(tab).toHaveURL(new RegExp(`[?&]disk=${disk}`));
    await waitForAtarist(tab);
    await drawnPointer(tab, false);
    await restCursor(tab);
  }

  test("00 cold open", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc("nova");
    try {
      // Off camera: Nova Defense already playing when the camera arrives.
      await startGame(tab, () => holdOn(tab, "Space"));
      await film(tab, shotFor(0), async ({ cue, pace }) => {
        await pace(500);
        for (const key of ["ArrowLeft", "ArrowLeft"]) {
          await holdOn(tab, key, 250);
          await holdOn(tab, "Space", 90);
        }
        await cue("Nova Defense was made");
        for (const key of ["ArrowRight", "ArrowRight", "ArrowRight"]) {
          await holdOn(tab, key, 250);
          await holdOn(tab, "Space", 90);
        }
        await cue("Here's its story");
        for (const key of ["ArrowLeft", "ArrowRight"]) {
          await holdOn(tab, key, 200);
          await holdOn(tab, "Space", 90);
        }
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
      await typeOnCamera(chat.chatInput, "/atarist");
      await chat.chatInput.press("Enter");
      await expect(ataristWindow()).toBeVisible();
      await cue("It tells you what the ST is");
      await focus(viewer.getByTestId("atarist-page-atarist"));
      await pace(1800);
      const safety = viewer.getByTestId("atarist-tab-safety");
      await pointAt(viewer, safety);
      await safety.click();
      await expect(viewer.getByTestId("atarist-page-safety")).toBeVisible();
      await cue("Every program has a card");
      await focus(null);
      const games = viewer.getByTestId("atarist-tab-games");
      await pointAt(viewer, games);
      await games.click();
      await expect(viewer.getByTestId("atarist-card-nova")).toBeVisible();
      await cue("A card's sheet says");
      const card = viewer.getByTestId("atarist-card-nova");
      await pointAt(viewer, card);
      await card.click();
      await expect(viewer.getByTestId("atarist-sheet-nova")).toBeVisible();
      await focus(viewer.getByTestId("atarist-command"));
      await restCursor(viewer);
    });
  });

  test("06 a start from the rom", async () => {
    test.setTimeout(4 * 60_000);
    await windowOpen();
    await restCursor(viewer);
    let tab: Page | undefined;
    try {
      await film(viewer, shotFor(6), async ({ cue, follow }) => {
        const open = viewer.getByTestId("atarist-open-pc");
        await pointAt(viewer, open);
        const opened = ctx.waitForEvent("page");
        await open.click();
        tab = await opened;
        await follow(tab);
        await drawnPointer(tab, false);
        await cue("EmuTOS starts from its ROM");
        await waitForAtarist(tab);
        // The desktop arrives on the last sentence.
        await cue("Then the green desktop");
        await waitForDesktop(tab);
      });
    } finally {
      if (tab) await tab.close();
      await viewer.bringToFront();
    }
  });

  test("07 the desktop", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(7), async ({ cue, focus, pace }) => {
        await pace(500);
        await pointOn(tab, { x: 300, y: 120 }, 20);
        await cue("A menu drops");
        await pointOn(tab, ST.menu.desk, 20);
        await pace(600);
        await cue("Desktop info");
        await clickOn(tab, ST.deskInfo);
        // Read, then closed within its own sentence: the next one is short.
        await pace(3600);
        await clickOn(tab, ST.deskInfoOk);
        await cue("File opens and closes windows");
        await pointOn(tab, ST.menu.file, 12);
        await pace(900);
        // A click on the empty desktop, right of File's list, closes it.
        await clickOn(tab, { x: 560, y: 330 });
        await pace(200);
        await leaveScreenUp(tab);
        await cue("And at the top of the tab");
        await drawnPointer(tab, true);
        await pointAt(tab, tab.locator("#disk"));
        await focus(tab.locator("#disk"));
        await pace(2500);
        await focus(null);
      });
    } finally {
      await tab.close();
    }
  });

  test("08 uranus lander", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(8), async ({ cue, pace }) => {
        await pace(400);
        await pickDisk(tab, "uranus");
        await cue("Chris Collins wrote it");
        await waitForProgram(tab);
        await cue("Space fires the thrusters");
        await startGame(tab, () => holdOn(tab, "Space"));
        await holdOn(tab, "Space", 500);
        await holdOn(tab, "ArrowLeft", 150);
        await cue("Set it down gently");
        for (let i = 0; i < 2; i++) {
          await holdOn(tab, "Space", 350);
          await holdOn(tab, i % 2 ? "ArrowLeft" : "ArrowRight", 150);
          await pace(400);
        }
      });
    } finally {
      await tab.close();
    }
  });

  test("09 nova defense", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc("nova");
    try {
      await film(tab, shotFor(9), async ({ cue, pace }) => {
        await pace(600);
        await cue("The arrows slide your ship");
        await startGame(tab, () => holdOn(tab, "Space"));
        for (const key of ["ArrowLeft", "ArrowLeft", "ArrowRight"]) {
          await holdOn(tab, key, 250);
          await holdOn(tab, "Space", 90);
        }
        await cue("Hide behind the shields");
        for (const key of ["ArrowRight", "ArrowRight", "ArrowLeft"]) {
          await holdOn(tab, key, 250);
          await holdOn(tab, "Space", 90);
        }
      });
    } finally {
      await tab.close();
    }
  });

  test("10 frank the frog and the auto folder", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc("frog");
    try {
      await film(tab, shotFor(10), async ({ cue, pace }) => {
        await pace(400);
        await startFrog(tab, () => holdOn(tab, "Space"));
        await cue("Every arrow is one hop");
        for (let i = 0; i < 3; i++) {
          await holdOn(tab, "ArrowUp", 150);
          await pace(700);
        }
        await cue("Escape quits the game");
        await quitToDesktop(tab);
        await cue("A double click opens it");
        await openIcon(tab, ST.diskA);
        await cue("EmuTOS runs whatever is in that folder");
        await pointOn(tab, AUTO_FOLDER, 20);
      });
    } finally {
      await tab.close();
    }
  });

  test("11 core", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc("core");
    try {
      await film(tab, shotFor(11), async ({ cue, pace }) => {
        await pace(800);
        await cue("Space enters the grid");
        await startGame(tab, () => holdOn(tab, "Space"));
        await cue("On an ST with a blitter chip");
        for (const key of ["ArrowLeft", "ArrowRight", "ArrowLeft"]) {
          await holdOn(tab, key, 300);
          await pace(300);
        }
      });
    } finally {
      await tab.close();
    }
  });

  test("12 rayoid", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc("rayoid");
    // Off camera: its title past the seconds it waits before taking keys.
    await tab.waitForTimeout(4000);
    try {
      await film(tab, shotFor(12), async ({ cue, pace }) => {
        await pace(800);
        await cue("Its menus walk on the arrows");
        await startRayoid(tab, (key) => holdOn(tab, key), 0);
        await cue("Z and X turn the ship");
        await playUntil(
          tab,
          RAYOID_SCORE,
          ["ShiftRight", "ShiftRight", "z"],
          90,
          8_000,
        );
      });
    } finally {
      await tab.close();
    }
  });

  test("13 the demos", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc("stepback");
    try {
      await film(tab, shotFor(13), async ({ cue, pace }) => {
        await pace(500);
        await cue("Stepping Back is by the MegaBuSTers");
        await cue("Pick one, and it plays by itself");
        await pace(1500);
      });
    } finally {
      await tab.close();
    }
  });

  test("14 on a phone", async () => {
    test.setTimeout(6 * 60_000);
    // A phone held upright: a browser of its own, launched for the phone's
    // frames, laid out as a phone's, with kestrel signed in and #atarist in view.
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

      // Off camera: /atarist, Open the Atari ST, and Frank the Frog picked.
      const input = page.getByTestId("chat-input-field");
      await input.tap();
      await input.fill("/atarist");
      await input.press("Enter");
      await expect(page.getByTestId("atarist-window")).toBeVisible();
      const opened = phoneCtx.waitForEvent("page");
      await page.getByTestId("atarist-open-pc").tap();
      const tab = await opened;
      await waitForAtarist(tab);
      await tab.locator("#disk").selectOption("frog");
      await expect(tab).toHaveURL(/[?&]disk=frog/);
      await waitForAtarist(tab);
      await waitForProgram(tab);
      const cdp = await phoneCtx.newCDPSession(tab);
      await film(
        tab,
        shotFor(14),
        async ({ cue, focus, pace }) => {
          await pace(600);
          await cue("Under the screen, a pad");
          await focus(tab.locator(".rhc-pad .rhc-dpad"));
          await pace(1500);
          await focus(null);
          await cue("FIRE starts Frank the Frog");
          await startFrog(tab, () => fingerOnPad(tab, cdp, "fire"));
          for (let i = 0; i < 3; i++) {
            await fingerOnPad(tab, cdp, "up", 200);
            await pace(600);
          }
        },
        PHONE_CAMERA,
      );
      await tab.close();
      await phoneCtx.close();
    } finally {
      await phone.close();
    }
  });

  test("15 restart", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc("frog");
    try {
      // Off camera: the game playing, for Restart to take away.
      await startFrog(tab, () => holdOn(tab, "Space"));
      await film(tab, shotFor(15), async ({ cue, focus, pace }) => {
        await pace(500);
        await focus(tab.locator(".statusbar"));
        await cue("Restart, and the ST starts again");
        await focus(null);
        const restart = tab.locator("#restart");
        await drawnPointer(tab, true);
        await pointAt(tab, restart);
        await restart.click();
        await pace(700);
        await restart.click();
        await restCursor(tab);
        await cue("The Atari ST, free");
        await waitForAtarist(tab);
        await drawnPointer(tab, false);
        await waitForProgram(tab);
      });
    } finally {
      await tab.close();
    }
  });
});
