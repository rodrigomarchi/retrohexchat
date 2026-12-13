/**
 * Director — EP60, "Learn to program on a DOS PC".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/60-freedos-programming-first/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (dos.spec.ts: AC23; dos-programming.spec.ts: AC89–AC95).
 *
 * kestrel's screen is the only camera: the chat's desktop, then the PC's own
 * tab. Every scene is filmable alone: each opens, off camera, what it needs —
 * the DOS Prompt's window, or a PC freshly booted in its tab.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import {
  commandOnPc,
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
const FRIENDS = ["lumen", "bytebard", "orbit"];

const EARLIER: Line[] = [
  {
    by: "lumen",
    says: "my first program was 10 PRINT in GW-BASIC, it is on the DOS PC",
  },
  {
    by: "bytebard",
    says: "Logo drew a flower of squares, I am six years old again",
  },
  { by: "orbit", says: "Lua on DOS, made in Rio" },
];

// Typing on camera: a person's pace, slower than the proof's.
const TYPING_MS = 90;

test.describe.configure({ mode: "serial" });

test.describe("EP60 programming on a DOS PC", () => {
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

  const ctrl = (tab: Page, code: number) =>
    tab.evaluate(
      (c) =>
        (window as any).rhcDos.emulator.keyboard_send_scancodes(
          [0x1d, c, c | 0x80, 0x9d],
          30,
        ),
      code,
    );

  /** GW-BASIC's Ok: on a row of its own, above its function keys' bar. */
  const basicReady = (tab: Page) =>
    expect
      .poll(async () => (await screenRows(tab)).includes("Ok"), {
        timeout: 20_000,
      })
      .toBe(true);

  test("00 cold open", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await typeOnPc(tab, "GWBASIC\n");
      await basicReady(tab);
      await film(tab, shotFor(0), async ({ cue, pace }) => {
        await pace(300);
        await typeOnPc(tab, '10 PRINT "HELLO, WORLD"\n', 50);
        await cue("It runs inside a chat app");
        await typed(tab, "RUN\n");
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
      const tab = viewer.getByTestId("dos-tab-programming");
      await pointAt(viewer, tab);
      await tab.click();
      await expect(viewer.getByTestId("dos-card-gwbasic")).toBeVisible();
      await cue("Each sheet has the command");
      const card = viewer.getByTestId("dos-card-gwbasic");
      await pointAt(viewer, card);
      await card.click();
      await expect(viewer.getByTestId("dos-sheet-gwbasic")).toBeVisible();
      await focus(viewer.getByTestId("dos-command"));
      await cue("Open the PC");
      await focus(null);
    });
  });

  test("02 gw-basic", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(2), async ({ cue, pace }) => {
        await pace(400);
        await typed(tab, "GWBASIC\n");
        await basicReady(tab);
        // The numbered line is typed while the first sentences are said.
        await typeOnPc(tab, '10 PRINT "HELLO FROM GW-BASIC"\n', 50);
        await cue("Give a line a number");
        await cue("RUN starts it");
        await typed(tab, "RUN\n");
        await pace(1200);
        await typeOnPc(tab, "SCREEN 1\n", 40);
        await cue("SCREEN one switches");
        await typeOnPc(tab, "CIRCLE (160,100),50\n", 40);
        await cue("SYSTEM takes you back");
        await typeOnPc(tab, "SCREEN 0\n", 40);
        await typeOnPc(tab, "SYSTEM\n", 50);
      });
    } finally {
      await tab.close();
    }
  });

  test("03 bywater basic", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(3), async ({ cue, pace }) => {
        await pace(400);
        await typed(tab, "BWBASIC\n");
        await cue("Here, three lines make a loop");
        await typeOnPc(tab, "10 FOR I = 1 TO 5\n", 55);
        await typeOnPc(tab, "20 PRINT I\n", 55);
        await typeOnPc(tab, "30 NEXT I\n", 55);
        await typeOnPc(tab, "RUN\n", 55);
        await cue("Ted Campbell released it");
        await pace(2500);
        await typeOnPc(tab, "SYSTEM\n", 60);
      });
    } finally {
      await tab.close();
    }
  });

  test("04 freebasic", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      // FBC takes longer than the scene: off camera, the file is written and
      // compiled, both commands left on the screen; on camera, the file, what
      // FBC made of it, and the program run.
      await commandOnPc(tab, 'ECHO PRINT "Hello from FreeBASIC" > HELLO.BAS');
      await commandOnPc(tab, "FBC HELLO.BAS", 60_000);
      await film(tab, shotFor(4), async ({ cue, pace }) => {
        await pace(400);
        await cue("Write the code in a file");
        await typeOnPc(tab, "TYPE HELLO.BAS\n", 50);
        await cue("FBC compiles it");
        await typeOnPc(tab, "DIR /B HELLO.*\n", 50);
        await cue("Type HELLO");
        await typeOnPc(tab, "HELLO\n", 60);
      });
    } finally {
      await tab.close();
    }
  });

  test("05 logo", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(5), async ({ cue, pace }) => {
        await pace(400);
        await typed(tab, "LOGO\n");
        await cue("Tell the turtle to repeat");
        await typeOnPc(tab, "REPEAT 36 [RT 10 REPEAT 4 [FD 90 RT 90]]\n", 50);
        await cue("BYE leaves Logo");
        await typed(tab, "BYE\n");
      });
    } finally {
      await tab.close();
    }
  });

  test("06 lua", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera, Lua started and its first line typed, not yet run.
      await typeOnPc(tab, "LUA\n");
      await expect
        .poll(() => screenText(tab), { timeout: 20_000 })
        .toContain("Lua 5.5");
      await tab.waitForTimeout(800);
      await typed(tab, 'print("Hello from Lua")');
      await film(tab, shotFor(6), async ({ cue, pace }) => {
        await pace(1200);
        await pressOnPc(tab, "Enter");
        await cue("Each line you type runs");
        await cue("Type a sum");
        await typed(tab, "2 + 3\n");
        await cue("Today it is used");
        await pace(1500);
        await typed(tab, "os.exit()\n");
      });
    } finally {
      await tab.close();
    }
  });

  test("07 euphoria and rexx", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera, both one-line files written; on camera, short commands.
      await commandOnPc(
        tab,
        'ECHO puts(1, "Hello from Euphoria\\n") > HELLO.EX',
      );
      await commandOnPc(tab, 'ECHO say "Hello from REXX" > HELLO.REX');
      await commandOnPc(tab, "CLS");
      await film(tab, shotFor(7), async ({ cue, pace }) => {
        await pace(400);
        await typeOnPc(tab, "EX HELLO.EX\n", 60);
        await cue("REXX was made to be easy");
        await typeOnPc(tab, "TYPE HELLO.REX\n", 50);
        await cue("SAY shows a line");
        await typeOnPc(tab, "REXX HELLO.REX\n", 50);
      });
    } finally {
      await tab.close();
    }
  });
});
