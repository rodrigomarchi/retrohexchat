/**
 * Director — EP59, "Power editors for DOS".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/59-freedos-editors-power/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (dos.spec.ts: AC23; dos-editors.spec.ts: AC81–AC86).
 *
 * kestrel's screen is the only camera: the chat's desktop, then the PC's own
 * tab. Every scene is filmable alone: each opens, off camera, what it needs —
 * the DOS Prompt's window, or a PC freshly booted in its tab.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import {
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
  { by: "lumen", says: "Vim on the DOS PC, my fingers knew it right away" },
  { by: "bytebard", says: "Freemacs! Emacs keys in 1990s DOS" },
  { by: "orbit", says: "SETEDIT looks just like the old Borland IDE" },
];

// Typing on camera: a person's pace, slower than the proof's.
const TYPING_MS = 90;

test.describe.configure({ mode: "serial" });

test.describe("EP59 power editors for DOS", () => {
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

  const TEXT = "Hello from DOS";
  const ctrl = (tab: Page, code: number) =>
    tab.evaluate(
      (c) =>
        (window as any).rhcDos.emulator.keyboard_send_scancodes(
          [0x1d, c, c | 0x80, 0x9d],
          30,
        ),
      code,
    );

  test("00 cold open", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await typeOnPc(tab, "VIM NOTE.TXT\n");
      await expect
        .poll(() => screenText(tab), { timeout: 20_000 })
        .toContain("[New File]");
      await film(tab, shotFor(0), async ({ cue, pace }) => {
        await pace(1500);
        await typeOnPc(tab, "i");
        await typed(tab, "Power, on a DOS PC.");
        await cue("Here are six of them");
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
      const tab = viewer.getByTestId("dos-tab-editors");
      await pointAt(viewer, tab);
      await tab.click();
      await expect(viewer.getByTestId("dos-card-vim")).toBeVisible();
      await cue("A card opens its sheet");
      const card = viewer.getByTestId("dos-card-vim");
      await pointAt(viewer, card);
      await card.click();
      await expect(viewer.getByTestId("dos-sheet-vim")).toBeVisible();
      await focus(viewer.getByTestId("dos-command"));
      await cue("the most useful line");
      await focus(viewer.getByTestId("dos-sheet-vim"));
      await focus(null);
    });
  });

  test("02 vim", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(2), async ({ cue, pace }) => {
        await pace(400);
        await typed(tab, "VIM NOTE.TXT\n");
        await cue("Press i to insert");
        await typeOnPc(tab, "i");
        await typeOnPc(tab, TEXT, 70);
        await cue("Escape goes back");
        await pressOnPc(tab, "Escape");
        await cue("Then colon");
        await typed(tab, ":q!");
        await pace(400);
        await pressOnPc(tab, "Enter");
      });
    } finally {
      await tab.close();
    }
  });

  test("03 elvis", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await typeOnPc(tab, "CD \\APPS\\ELVIS\n");
      await film(tab, shotFor(3), async ({ cue, pace }) => {
        await pace(400);
        await typed(tab, "ELVIS\n");
        await cue("The same keys work");
        await typeOnPc(tab, "i");
        await typeOnPc(tab, TEXT, 70);
        await pressOnPc(tab, "Escape");
        await cue("The same colon");
        await typed(tab, ":q!");
        await pace(400);
        await pressOnPc(tab, "Enter");
      });
    } finally {
      await tab.close();
    }
  });

  test("04 freemacs", async () => {
    test.setTimeout(6 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera: its first run, which builds its .ED files.
      await typeOnPc(tab, "CD \\APPS\\EMACS\n");
      await typeOnPc(tab, "EMACS\n");
      await expect
        .poll(() => screenText(tab), { timeout: 30_000 })
        .toContain("Are you ready to build the .ED files");
      await typeOnPc(tab, "y");
      await expect
        .poll(() => screenText(tab), { timeout: 240_000 })
        .toContain("Press any key to exit");
      await typeOnPc(tab, " ");
      await promptBack(tab);
      await typeOnPc(tab, "CLS\n");
      await promptBack(tab);
      await film(tab, shotFor(4), async ({ cue, pace }) => {
        await pace(400);
        await typed(tab, "EMACS\n");
        await cue("Then you are in the scratch buffer");
        await expect
          .poll(() => screenText(tab), { timeout: 120_000 })
          .toContain("Emacs: *scratch*");
        // The buffer is drawn before it takes keys.
        await pace(1500);
        await typeOnPc(tab, TEXT, 70);
        await cue("Control and X");
        await ctrl(tab, 0x2d);
        await pace(400);
        await ctrl(tab, 0x2e);
      });
    } finally {
      await tab.close();
    }
  });

  test("05 tde", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(5), async ({ cue, pace }) => {
        await pace(400);
        await typed(tab, "TDER NOTE.TXT\n");
        await expect
          .poll(() => screenText(tab), { timeout: 20_000 })
          .toContain("note.txt");
        await typeOnPc(tab, TEXT, 70);
        await cue("F3 closes the file");
        await pressOnPc(tab, "F3");
        await pace(1500);
        await typeOnPc(tab, "y");
      });
    } finally {
      await tab.close();
    }
  });

  test("06 setedit", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      // SETEDIT takes a while to start: off camera, up to its About box.
      await typeOnPc(tab, "SETEDIT NOTE.TXT\n");
      await expect
        .poll(() => screenText(tab), { timeout: 60_000 })
        .toContain("A friendly text editor");
      await film(tab, shotFor(6), async ({ cue, pace }) => {
        await pace(400);
        await cue("It opens with an About box");
        await pressOnPc(tab, "Enter");
        await pace(1500);
        await pressOnPc(tab, "Enter");
        await pace(600);
        await typeOnPc(tab, TEXT, 70);
        await cue("Alt and X leave it");
        await pressOnPc(tab, "Alt+X");
        await pace(1500);
        await typeOnPc(tab, "n");
      });
    } finally {
      await tab.close();
    }
  });

  test("07 mbedit", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await typeOnPc(tab, "CD \\APPS\\MBEDIT\n");
      await film(tab, shotFor(7), async ({ cue, pace }) => {
        await pace(400);
        await typed(tab, "MBEDIT NOTE.TXT\n");
        await cue("I starts inserting");
        await typeOnPc(tab, "i");
        await typeOnPc(tab, TEXT, 70);
        await pressOnPc(tab, "Escape");
        await cue("Q, then A");
        await typeOnPc(tab, "q");
        await pace(500);
        await typeOnPc(tab, "a");
        await pace(1200);
        await typeOnPc(tab, "y");
      });
    } finally {
      await tab.close();
    }
  });
});
