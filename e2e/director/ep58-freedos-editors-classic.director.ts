/**
 * Director — EP58, "Text editors for DOS, the friendly ones".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/58-freedos-editors-classic/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (dos.spec.ts: AC23; dos-editors.spec.ts: AC72–AC79).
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
  { by: "lumen", says: "wrote my shopping list in EDIT on the DOS PC" },
  { by: "bytebard", says: "Pico on DOS, same keys as on my server" },
  { by: "orbit", says: "FED hides a falling blocks game, Ctrl+J" },
];

// Typing on camera: a person's pace, slower than the proof's.
const TYPING_MS = 90;

test.describe.configure({ mode: "serial" });

test.describe("EP58 text editors for DOS", () => {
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
      await typeOnPc(tab, "EDIT NOTE.TXT\n");
      await expect
        .poll(() => screenText(tab), { timeout: 20_000 })
        .toContain("NOTE.TXT");
      await film(tab, shotFor(0), async ({ cue, pace }) => {
        await pace(1200);
        await typed(tab, "Dear diary,");
        await pressOnPc(tab, "Enter");
        await cue("Here are the friendly ones");
        await typed(tab, "today I used DOS.");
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
      await expect(viewer.getByTestId("dos-card-edit")).toBeVisible();
      await cue("Each card opens a sheet");
      const card = viewer.getByTestId("dos-card-edit");
      await pointAt(viewer, card);
      await card.click();
      await expect(viewer.getByTestId("dos-sheet-edit")).toBeVisible();
      await focus(viewer.getByTestId("dos-command"));
      await cue("It also tells you how to leave");
      await focus(null);
    });
  });

  test("02 freedos edit", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(2), async ({ cue, pace }) => {
        await pace(400);
        await cue("Type EDIT and a file name");
        await typed(tab, "EDIT NOTE.TXT\n");
        await expect
          .poll(() => screenText(tab), { timeout: 20_000 })
          .toContain("NOTE.TXT");
        await typed(tab, TEXT);
        await cue("Alt and X leave it");
        await pressOnPc(tab, "Alt+X");
        // The question stays a moment, then yes: EDIT takes a while to close,
        // and TYPE's output belongs inside the last sentence.
        await pace(1200);
        await pressOnPc(tab, "Enter");
        await promptBack(tab);
        // Typed as the sentence begins, so the file is printed while it is said.
        await typeOnPc(tab, "TYPE NOTE.TXT\n", 45);
      });
    } finally {
      await tab.close();
    }
  });

  test("03 msedit", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      // MSEdit takes half a minute to start: off camera.
      await typeOnPc(tab, "MSEDIT\n");
      await expect
        .poll(() => screenText(tab), { timeout: 60_000 })
        .toContain("F1=Help");
      await film(tab, shotFor(3), async ({ cue, pace }) => {
        await pace(600);
        await typed(tab, TEXT);
        await cue("Alt, then Enter");
        await pressOnPc(tab, "Alt");
        await pace(600);
        await pressOnPc(tab, "Enter");
        await cue("Careful: Exit leaves");
        await pace(1500);
        await typeOnPc(tab, "x");
      });
    } finally {
      await tab.close();
    }
  });

  test("04 blocek", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      // Blocek loads its fonts for a while: off camera, up to its logo.
      await typeOnPc(tab, "CD \\APPS\\BLOCEK\n");
      await typeOnPc(tab, "BLOCEK\n");
      await expect.poll(() => graphical(tab), { timeout: 40_000 }).toBe(true);
      await tab.waitForTimeout(15_000);
      await film(tab, shotFor(4), async ({ cue, pace }) => {
        await pace(500);
        await cue("F1 opens a new file");
        await pressOnPc(tab, "F1");
        await pace(500);
        await typeOnPc(tab, TEXT, 50);
        await cue("Escape asks before it quits");
        await pressOnPc(tab, "Escape");
        await pace(1500);
        await typeOnPc(tab, "y");
      });
    } finally {
      await tab.close();
    }
  });

  test("05 pico", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(5), async ({ cue, pace }) => {
        await pace(400);
        await typed(tab, "PICO\n");
        await expect
          .poll(() => screenText(tab), { timeout: 20_000 })
          .toContain("^G Get Help");
        await typed(tab, TEXT);
        await cue("Control and X leave it");
        await ctrl(tab, 0x2d);
        await cue("It asks to save");
        await pace(1200);
        await typeOnPc(tab, "n");
      });
    } finally {
      await tab.close();
    }
  });

  test("06 mined", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(6), async ({ cue, pace }) => {
        await pace(400);
        await typed(tab, "MINED\n");
        await expect
          .poll(() => screenText(tab), { timeout: 20_000 })
          .toContain("New file");
        await typed(tab, TEXT);
        await cue("Escape, then Q");
        await pressOnPc(tab, "Escape");
        await pace(500);
        await typeOnPc(tab, "q");
        await pace(1800);
        await typeOnPc(tab, "n");
      });
    } finally {
      await tab.close();
    }
  });

  test("07 e3", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await typeOnPc(tab, "CD \\APPS\\E3\n");
      await film(tab, shotFor(7), async ({ cue, pace }) => {
        await pace(400);
        await typed(tab, "E3\n");
        await cue("It opens on a page of its keys");
        await expect
          .poll(() => screenText(tab), { timeout: 20_000 })
          .toContain("Enter filename");
        await pace(600);
        await typeOnPc(tab, "NOTE.TXT\n", 50);
        await typeOnPc(tab, TEXT, 50);
        await cue("Its keys come from WordStar");
        await ctrl(tab, 0x25);
        await pace(300);
        await typeOnPc(tab, "q");
        await cue("N leaves without saving");
        await typeOnPc(tab, "n");
      });
    } finally {
      await tab.close();
    }
  });

  test("08 fed", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await typeOnPc(tab, "CD \\APPS\\FED\n");
      await film(tab, shotFor(8), async ({ cue, pace }) => {
        await pace(400);
        await typed(tab, "FED\n");
        await expect
          .poll(() => screenText(tab), { timeout: 20_000 })
          .toContain("new file");
        await cue("It colours the code");
        await typeOnPc(tab, TEXT, 60);
        await cue("Control and Q leave it");
        await ctrl(tab, 0x10);
        await pace(1500);
        await typeOnPc(tab, "y");
      });
    } finally {
      await tab.close();
    }
  });

  test("09 ospedit", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(9), async ({ cue, pace }) => {
        await pace(400);
        await typed(tab, "OSPEDIT NOTE.TXT\n");
        await expect
          .poll(() => screenText(tab), { timeout: 20_000 })
          .toContain("NOTE.TXT");
        await typeOnPc(tab, TEXT, 60);
        await cue("Alt and X leave it");
        await pressOnPc(tab, "Alt+X");
        await pace(1500);
        await typeOnPc(tab, "n");
      });
    } finally {
      await tab.close();
    }
  });
});
