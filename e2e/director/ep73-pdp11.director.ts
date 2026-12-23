/**
 * Director — EP73, "The PDP-11 in your browser".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/73-pdp11/script.md`; every
 * beat is a flow a spec in `e2e/tests/` already proves — its ID is in the
 * script (pdp11.spec.ts: AC49–AC53; pdp11-pc.spec.ts: AC178–AC183). Scenes 1
 * to 4 are diagrams compose draws: nothing is filmed for them.
 *
 * kestrel's screen is the camera: the chat's desktop, then the PDP-11's own tab;
 * scene 12 is a phone held upright, a browser of its own. Every scene is
 * filmable alone: each boots, off camera, a PDP-11 of its own. The PDP-11 has no
 * pointer of its own: the camera's drawn one is shown only to point at the
 * page's buttons, and keys are typed on the console as a person types them.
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
  clearConsole,
  crashTwoRobots,
  openPdp11Pc,
  Pdp11System,
  waitForText,
} from "../helpers/pdp11Pc";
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
const ROOM = "#pdp11";
const FRIENDS = ["lumen", "bytebard", "orbit", "nova"];

const EARLIER: Line[] = [
  {
    by: "lumen",
    says: "a PDP-11/70 booting Unix in a tab, logged in as root",
  },
  { by: "bytebard", says: "I learned C on a PDP-11 at university" },
  { by: "orbit", says: "Adventure first, then Zork, the right order" },
  {
    by: "nova",
    says: "on Unix V5 Backspace is the interrupt, the sheets say so",
  },
];

/** A person's typing on the console: a key at a time. */
async function typeOn(tab: Page, text: string, delay = 70) {
  await tab.locator("#tty0_textarea").focus();
  await tab.keyboard.type(text, { delay });
}

/** A line typed on the console, then Enter. */
async function lineOn(tab: Page, text: string, delay = 70) {
  await typeOn(tab, text, delay);
  await tab.keyboard.press("Enter");
}

test.describe.configure({ mode: "serial" });

test.describe("EP73 The PDP-11 in your browser", () => {
  let cast: Cast;
  let ctx: BrowserContext;
  let viewer: Page;
  let chat: ChatPage;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(8 * 60_000);
    // The PDP-11's static host, through this machine's mirror (arcade-mirror.ts).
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
    // Off camera: both systems booted once, so the mirror holds their disks
    // (2.11BSD's is 174 MB) before any scene boots one on camera.
    for (const system of ["bsd211", "v5"] as const) {
      const warm = await ctx.newPage();
      await openPdp11Pc(warm, system);
      await warm.close();
    }
  });

  test.afterAll(async () => {
    await cast?.dismiss();
    await ctx?.close();
  });

  const pdp11Window = () => viewer.getByTestId("pdp11-window");

  /** Off camera: the PDP-11 window closed, so a scene opens it itself. */
  async function windowClosed() {
    await viewer.bringToFront();
    if (await pdp11Window().count()) {
      await pdp11Window().locator('[data-window-control="close"]').click();
      await expect(pdp11Window()).toHaveCount(0);
    }
  }

  /** Off camera: the PDP-11 window open, on its first tab. */
  async function windowOpen() {
    await windowClosed();
    await chat.sendMessage("/pdp11");
    await expect(pdp11Window()).toBeVisible();
    await expect(viewer.getByTestId("pdp11-page-pdp11")).toBeVisible();
  }

  /** The camera's drawn pointer shown only to point at the page's buttons. */
  async function drawnPointer(tab: Page, shown: boolean) {
    await tab.evaluate((on) => {
      const cursor = document.getElementById("director-cursor");
      if (cursor) cursor.style.display = on ? "" : "none";
    }, shown);
  }

  /** Off camera: a PDP-11 freshly booted in a tab of its own, logged in, its console empty. */
  async function freshPc(system: Pdp11System = "bsd211"): Promise<Page> {
    const tab = await ctx.newPage();
    await openPdp11Pc(tab, system);
    await drawnPointer(tab, false);
    await clearConsole(tab);
    await lineOn(tab, "", 0);
    await tab.waitForTimeout(800);
    return tab;
  }

  test("00 cold open", async () => {
    // Skipped before any setup when the shot list leaves it out.
    const shot = shotFor(0);
    test.setTimeout(5 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera: Adventure, inside the well house.
      await lineOn(tab, "/usr/games/adventure", 0);
      await waitForText(tab, "Would you like instructions?");
      await lineOn(tab, "no", 0);
      await waitForText(tab, "small brick building");
      await clearConsole(tab);
      await lineOn(tab, "e", 0);
      await waitForText(tab, "brass lamp");
      await film(tab, shot, async ({ cue, pace }) => {
        await pace(1200);
        await lineOn(tab, "take lamp");
        await waitForText(tab, /take lamp\s+OK/);
        await cue("Adventure, the first text adventure");
        await lineOn(tab, "inventory");
        await waitForText(tab, "Brass lantern");
        await cue("Here's its story");
        await pace(1500);
      });
    } finally {
      await tab.close();
    }
  });

  test("05 in the chat", async () => {
    // Skipped before any setup when the shot list leaves it out.
    const shot = shotFor(5);
    test.setTimeout(3 * 60_000);
    await windowClosed();
    await restCursor(viewer);
    await film(viewer, shot, async ({ cue, pace, focus }) => {
      await pace(500);
      await typeOnCamera(chat.chatInput, "/pdp11");
      await chat.chatInput.press("Enter");
      await expect(pdp11Window()).toBeVisible();
      await cue("It tells you what the PDP-11 is");
      await focus(viewer.getByTestId("pdp11-page-pdp11"));
      await pace(1800);
      const steps = viewer.getByTestId("pdp11-tab-first-steps");
      await pointAt(viewer, steps);
      await steps.click();
      await expect(viewer.getByTestId("pdp11-page-first-steps")).toBeVisible();
      await cue("Every program has a card");
      await focus(null);
      const games = viewer.getByTestId("pdp11-tab-games");
      await pointAt(viewer, games);
      await games.click();
      await expect(viewer.getByTestId("pdp11-card-trek")).toBeVisible();
      await cue("A card's sheet says");
      const card = viewer.getByTestId("pdp11-card-trek");
      await pointAt(viewer, card);
      await card.click();
      await expect(viewer.getByTestId("pdp11-sheet-trek")).toBeVisible();
      await focus(viewer.getByTestId("pdp11-command"));
      await restCursor(viewer);
    });
  });

  test("06 the boot", async () => {
    // Skipped before any setup when the shot list leaves it out.
    const shot = shotFor(6);
    test.setTimeout(5 * 60_000);
    await windowOpen();
    await restCursor(viewer);
    let tab: Page | undefined;
    try {
      await film(viewer, shot, async ({ cue, follow }) => {
        const open = viewer.getByTestId("pdp11-open-pc");
        await pointAt(viewer, open);
        const opened = ctx.waitForEvent("page");
        await open.click();
        tab = await opened;
        await follow(tab);
        await tab.waitForFunction(() => (window as any).rhcPdp11, null, {
          timeout: 60_000,
        });
        await drawnPointer(tab, false);
        await cue("Then it logs in as root");
        await tab.evaluate(() => (window as any).rhcPdp11.ready, null);
        await cue("Uname names the system");
        await lineOn(tab, "uname -a");
        await waitForText(tab, /2\.11 BSD UNIX.*pdp11/);
      });
    } finally {
      if (tab) await tab.close();
      await viewer.bringToFront();
    }
  });

  test("07 text adventures", async () => {
    // Skipped before any setup when the shot list leaves it out.
    const shot = shotFor(7);
    test.setTimeout(5 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shot, async ({ cue, pace }) => {
        await pace(600);
        await lineOn(tab, "/usr/games/adventure");
        await waitForText(tab, "Would you like instructions?");
        await cue("You stand before a small brick building");
        await lineOn(tab, "no");
        await waitForText(tab, "small brick building");
        await cue("East leads inside");
        await lineOn(tab, "e");
        await waitForText(tab, "brass lamp");
        await lineOn(tab, "take lamp");
        await cue("Zork came next");
        await clearConsole(tab);
        await lineOn(tab, "quit", 40);
        await waitForText(tab, "really want to quit");
        await lineOn(tab, "yes", 40);
        await waitForText(tab, /\n#\s*$/);
        await clearConsole(tab);
        await lineOn(tab, "/usr/games/zork", 40);
        await waitForText(tab, /There is a small mailbox here\.\s*\n>/, 60_000);
        await cue("It understands whole sentences");
        await lineOn(tab, "open mailbox");
        await waitForText(tab, "leaflet");
        await pace(1200);
      });
    } finally {
      await tab.close();
    }
  });

  test("08 star trek", async () => {
    // Skipped before any setup when the shot list leaves it out.
    const shot = shotFor(8);
    test.setTimeout(5 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shot, async ({ cue, pace }) => {
        await pace(500);
        await lineOn(tab, "/usr/games/trek");
        await waitForText(tab, "Press return to continue.");
        await cue("Enter, then s for a short game");
        await tab.keyboard.press("Enter");
        await waitForText(tab, "What length game:");
        await lineOn(tab, "s");
        await waitForText(tab, "What skill game:");
        await lineOn(tab, "n");
        await waitForText(tab, "Enter a password:");
        await lineOn(tab, "kirk");
        await waitForText(tab, /\d+ Klingons/);
        await cue("A question mark lists its commands");
        await lineOn(tab, "?");
        await waitForText(tab, "srscan");
        await cue("And a short range scan");
        await clearConsole(tab);
        await lineOn(tab, "srscan");
        await waitForText(tab, "Short range sensor scan");
        await pace(1500);
      });
    } finally {
      await tab.close();
    }
  });

  test("09 robots", async () => {
    // Skipped before any setup when the shot list leaves it out.
    const shot = shotFor(9);
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shot, async ({ cue, pace }) => {
        await pace(400);
        await lineOn(tab, "/usr/games/robots");
        await waitForText(tab, "Score:");
        await cue("Each step you take");
        for (const key of "ll") {
          await typeOn(tab, key, 0);
          await pace(800);
        }
        await cue("Waiting counts as a move too");
        await crashTwoRobots(tab, 500);
        await cue("Lure two into each other");
        await pace(800);
      });
    } finally {
      await tab.close();
    }
  });

  test("10 c and bc", async () => {
    // Skipped before any setup when the shot list leaves it out.
    const shot = shotFor(10);
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shot, async ({ cue, pace }) => {
        await pace(400);
        await lineOn(tab, "cat /hello.c");
        await waitForText(tab, 'printf("Hello world\\n");');
        await cue("Hello world, the classic first program");
        await lineOn(tab, "cc /hello.c && ./a.out");
        await waitForText(tab, /^Hello world$/m, 60_000);
        await cue("Bc is a calculator");
        await lineOn(tab, "bc");
        await pace(600);
        await cue("Two to the power of sixty-four");
        await lineOn(tab, "2^64");
        await waitForText(tab, "18446744073709551616");
        await pace(1500);
      });
    } finally {
      await tab.close();
    }
  });

  test("11 unix v5", async () => {
    // Skipped before any setup when the shot list leaves it out.
    const shot = shotFor(11);
    test.setTimeout(5 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shot, async ({ cue, pace }) => {
        await pace(400);
        const system = tab.locator("#system");
        await drawnPointer(tab, true);
        await pointAt(tab, system);
        await Promise.all([
          tab.waitForEvent("load"),
          system.selectOption("v5"),
        ]);
        await tab.waitForFunction(() => (window as any).rhcPdp11, null, {
          timeout: 60_000,
        });
        await drawnPointer(tab, false);
        await tab.evaluate(() => (window as any).rhcPdp11.ready, null);
        await cue("Its clock still believes");
        await lineOn(tab, "date");
        await waitForText(tab, /1975/);
        await cue("And its kernel's own source is on the disk");
        await lineOn(tab, "cat /usr/sys/ken/clock.c", 50);
        await waitForText(tab, "clock(dev");
        await cue("Moo is its guessing game");
        // The source is still scrolling: DEL, the Fifth Edition's interrupt, stops cat,
        // and Moo is typed only at the prompt (keys typed meanwhile mix into its output).
        await tab.keyboard.press("Backspace");
        await waitForText(tab, /\n#\s*$/);
        await clearConsole(tab);
        await lineOn(tab, "/usr/games/moo");
        await waitForText(tab, "new game");
        await lineOn(tab, "1234");
        await waitForText(tab, /\d bulls?; \d cows?/);
        await cue("On this Unix, the Backspace key stops a program");
        await tab.keyboard.press("Backspace");
        await waitForText(tab, /\n#\s*$/);
        await pace(1200);
      });
    } finally {
      await tab.close();
    }
  });

  test("12 on a phone", async () => {
    // Skipped before any setup when the shot list leaves it out.
    const shot = shotFor(12);
    test.setTimeout(6 * 60_000);
    // A phone held upright: a browser of its own, launched for the phone's
    // frames, laid out as a phone's, with kestrel signed in and #pdp11 in view.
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

      // Off camera: /pdp11, Open the PDP-11, booted and logged in.
      const input = page.getByTestId("chat-input-field");
      await input.tap();
      await input.fill("/pdp11");
      await input.press("Enter");
      await expect(page.getByTestId("pdp11-window")).toBeVisible();
      const opened = phoneCtx.waitForEvent("page");
      await page.getByTestId("pdp11-open-pc").tap();
      const tab = await opened;
      await tab.waitForFunction(() => (window as any).rhcPdp11, null, {
        timeout: 60_000,
      });
      await tab.evaluate(() => (window as any).rhcPdp11.ready, null);
      await clearConsole(tab);
      await film(
        tab,
        shot,
        async ({ cue, pace, focus }) => {
          await pace(600);
          await cue("A tap on the console");
          await tab.locator("#tty0_textarea").tap();
          await expect(tab.locator("#phone_keys")).toBeFocused();
          await cue("Type a command");
          await tab.keyboard.type("/usr/games/fortune", { delay: 80 });
          await tab.keyboard.press("Enter");
          await expect
            .poll(
              async () =>
                (await tab.evaluate(() => (window as any).rhcPdp11.screen()))
                  .trimEnd()
                  .split("\n").length,
              { timeout: 20_000 },
            )
            .toBeGreaterThan(2);
          await cue("The buttons under the console");
          await focus(tab.locator("#tty0_buttons"));
          await pace(1500);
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
    // Skipped before any setup when the shot list leaves it out.
    const shot = shotFor(13);
    test.setTimeout(4 * 60_000);
    // Unix V5, which boots in seconds: 2.11BSD's boot outlasts the scene's narration.
    const tab = await freshPc("v5");
    try {
      // Off camera: the date on the console, for Restart to take away.
      await lineOn(tab, "date", 0);
      await tab.waitForTimeout(2500);
      await film(tab, shot, async ({ cue, pace }) => {
        // Restart from the first sentence: the boot outlasts the two after it.
        await pace(300);
        const restart = tab.locator("#restart");
        await drawnPointer(tab, true);
        await pointAt(tab, restart);
        await restart.click();
        await pace(600);
        await Promise.all([tab.waitForEvent("load"), restart.click()]);
        await tab.waitForFunction(() => (window as any).rhcPdp11, null, {
          timeout: 60_000,
        });
        await drawnPointer(tab, false);
        await tab.evaluate(() => (window as any).rhcPdp11.ready, null);
        await cue("The PDP-11, with Unix, free");
        await pace(1500);
      });
    } finally {
      await tab.close();
    }
  });
});
