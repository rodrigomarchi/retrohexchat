/**
 * Director — EP67, "Puzzles and board games on a DOS PC".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/67-freedos-puzzles/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (dos.spec.ts: AC23; dos-puzzles.spec.ts: AC141–AC146).
 *
 * kestrel's screen is the only camera: the chat's desktop, then the PC's own
 * tab. Every scene is filmable alone: each opens, off camera, what it needs —
 * the DOS Prompt's window, or a PC freshly booted in its tab.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import { openDosPc, pressOnPc, screenText, typeOnPc } from "../helpers/dosPc";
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
  { by: "lumen", says: "GNU Chess on the DOS PC beat me at level 1, humbling" },
  {
    by: "bytebard",
    says: "Senet is from ancient Egypt and it is on the DOS PC",
  },
  { by: "orbit", says: "vitetris plays just like the old Game Boy Tetris" },
];

test.describe.configure({ mode: "serial" });

test.describe("EP67 puzzles on a DOS PC", () => {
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

  async function gnuchess(tab: Page) {
    await typeOnPc(tab, "GNUCHESS\n");
    await tab.waitForTimeout(4_000);
    await typeOnPc(tab, "1\n");
    await expect
      .poll(() => screenText(tab), { timeout: 15_000 })
      .toContain("Your move is?");
    await tab.waitForTimeout(800);
  }

  const answered = (tab: Page) =>
    expect
      .poll(() => screenText(tab), { timeout: 30_000 })
      .toMatch(/My move is: [a-h][1-8][a-h][1-8]/);

  /** A program started off camera, then played on camera between its cues. */
  async function game(
    scene: number,
    start: (tab: Page) => Promise<void>,
    play: (tab: Page, cue: (line: string) => Promise<void>) => Promise<void>,
  ) {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      await start(tab);
      await film(tab, shotFor(scene), async ({ cue, pace }) => {
        await pace(400);
        await play(tab, cue);
      });
    } finally {
      await tab.close();
    }
  }

  test("00 cold open", () =>
    game(0, gnuchess, async (tab, cue) => {
      await typeOnPc(tab, "e2e4\n", 60);
      await answered(tab);
      await cue("It runs on a DOS PC");
      await cue("Here are five puzzles");
    }));

  test("01 where they are", async () => {
    test.setTimeout(3 * 60_000);
    await windowOpen();
    await restCursor(viewer);
    await film(viewer, shotFor(1), async ({ cue, pace, focus }) => {
      await pace(400);
      const tab = viewer.getByTestId("dos-tab-puzzles");
      await pointAt(viewer, tab);
      await tab.click();
      await expect(viewer.getByTestId("dos-card-gnuchess")).toBeAttached();
      await cue("Each sheet gives the command");
      const card = viewer.getByTestId("dos-card-gnuchess");
      await card.scrollIntoViewIfNeeded();
      await pointAt(viewer, card);
      await card.click();
      await expect(viewer.getByTestId("dos-sheet-gnuchess")).toBeVisible();
      await focus(viewer.getByTestId("dos-command"));
      await cue("The cards show each game");
      await focus(null);
    });
  });

  test("02 gnu chess", () =>
    game(
      2,
      async (tab) => {
        await gnuchess(tab);
        await typeOnPc(tab, "e2e4\n");
        await answered(tab);
      },
      async (tab, cue) => {
        await cue("Type a move as two squares");
        await typeOnPc(tab, "g1f3\n", 60);
        await expect
          .poll(() => screenText(tab), { timeout: 30_000 })
          .toContain("Your move is?");
        await cue("Type hint");
        await typeOnPc(tab, "hint\n", 60);
        await expect
          .poll(() => screenText(tab), { timeout: 30_000 })
          .toMatch(/try [a-h][1-8][a-h][1-8]/);
      },
    ));

  test("03 four in a row", () =>
    game(
      3,
      async (tab) => {
        await typeOnPc(tab, "ROW4\n");
        await tab.waitForTimeout(4_000);
        await typeOnPc(tab, "1");
        await expect
          .poll(() => screenText(tab), { timeout: 15_000 })
          .toContain("Four in a row");
        await tab.waitForTimeout(1_000);
      },
      async (tab, cue) => {
        await typeOnPc(tab, "4");
        await cue("Press a column's number");
        await tab.waitForTimeout(1_500);
        await typeOnPc(tab, "4");
        await cue("Line up four");
        await typeOnPc(tab, "3");
      },
    ));

  test("04 senet", () =>
    game(
      4,
      async (tab) => {
        await typeOnPc(tab, "SENET\n");
        await expect
          .poll(() => screenText(tab), { timeout: 15_000 })
          .toContain("throwing sticks");
        await tab.waitForTimeout(1_500);
      },
      async (tab, cue) => {
        await cue("Nobody wrote its rules down");
        await pressOnPc(tab, "Space");
        await cue("The game throws the sticks");
      },
    ));

  test("05 vitetris", () =>
    game(
      5,
      async (tab) => {
        await typeOnPc(tab, "VITETRIS\n");
        await tab.waitForTimeout(4_000);
        for (const wait of [1_500, 1_500, 1_500]) {
          await pressOnPc(tab, "Enter");
          await tab.waitForTimeout(wait);
        }
      },
      async (tab, cue) => {
        const drop = async (keys: string[]) => {
          for (const key of keys) {
            await pressOnPc(tab, key);
            await tab.waitForTimeout(300);
          }
        };
        await drop(["ArrowLeft", "ArrowUp", "Space"]);
        await cue("Move and turn each piece");
        await drop(["ArrowRight", "ArrowRight", "ArrowUp", "Space"]);
        await cue("Alexey Pajitnov designed");
        await drop(["ArrowLeft", "ArrowLeft", "ArrowLeft", "Space"]);
      },
    ));

  test("06 sayswho", () =>
    game(
      6,
      async (tab) => {
        await typeOnPc(tab, "SAYSWHO\n");
        await tab.waitForTimeout(6_000);
        await pressOnPc(tab, "Space");
        await tab.waitForTimeout(3_000);
      },
      async (tab, cue) => {
        await pressOnPc(tab, "Space");
        await tab.waitForTimeout(3_000);
        // The blocks light the sequence to remember; the scene watches it.
        await cue("Each round adds");
        await cue("TETRIS Queen, BlockDrop");
      },
    ));
});
