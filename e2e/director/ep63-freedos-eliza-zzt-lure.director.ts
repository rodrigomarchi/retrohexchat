/**
 * Director — EP63, "Eliza, ZZT, Super ZZT and Lure of the Temptress".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/63-freedos-eliza-zzt-lure/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (dos.spec.ts: AC23; dos-classics.spec.ts: AC115–AC118).
 *
 * kestrel's screen is the only camera: the chat's desktop, then the PC's own
 * tab. Every scene is filmable alone: each opens, off camera, what it needs —
 * the DOS Prompt's window, or a PC freshly booted in its tab.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import {
  clickOnPc,
  lureCell,
  mouseDelta,
  openDosPc,
  pressOnPc,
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
  { by: "lumen", says: "I told Eliza I was tired and it asked me to say more" },
  { by: "bytebard", says: "ZZT! my first game editor, it is on the DOS PC" },
  {
    by: "orbit",
    says: "Lure of the Temptress runs too, the dungeon art is lovely",
  },
];

test.describe.configure({ mode: "serial" });

test.describe("EP63 classics on a DOS PC", () => {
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

  /** A sentence to Eliza, and her answer awaited. */
  async function tell(tab: Page, line: string, answer: string) {
    await typeOnPc(tab, `${line}\n`, 40);
    await expect
      .poll(() => screenText(tab), { timeout: 15_000 })
      .toContain(`${line}\n${answer}`);
  }

  /** Off camera: Eliza started, waiting for the first sentence. */
  async function elizaReady(tab: Page) {
    await typeOnPc(tab, "ELIZA\n");
    await expect
      .poll(() => screenText(tab), { timeout: 15_000 })
      .toContain("Please tell me your problem.");
    await tab.waitForTimeout(600);
  }

  async function walk(tab: Page, keys: string[]) {
    for (const key of keys) {
      await pressOnPc(tab, key);
      await tab.waitForTimeout(450);
    }
  }

  test("00 cold open", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await elizaReady(tab);
      await film(tab, shotFor(0), async ({ cue, pace }) => {
        await pace(400);
        await tell(
          tab,
          "I feel tired today",
          "Tell me more about such feelings.",
        );
        await cue("It is Eliza");
        await cue("Here are four classics");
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
      const tab = viewer.getByTestId("dos-tab-adventures");
      await pointAt(viewer, tab);
      await tab.click();
      await expect(viewer.getByTestId("dos-card-eliza")).toBeVisible();
      await cue("Each sheet gives the command");
      const card = viewer.getByTestId("dos-card-eliza");
      await card.scrollIntoViewIfNeeded();
      await pointAt(viewer, card);
      await card.click();
      await expect(viewer.getByTestId("dos-sheet-eliza")).toBeVisible();
      await focus(viewer.getByTestId("dos-command"));
      await cue("Open the PC");
      await focus(null);
    });
  });

  test("02 eliza", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await elizaReady(tab);
      await film(tab, shotFor(2), async ({ cue, pace }) => {
        await pace(400);
        await tell(
          tab,
          "I want a holiday",
          "What would it mean to you if you got a holiday?",
        );
        await cue("It looks for key words");
        await tell(tab, "Why do computers talk", "Why do you ask?");
        await cue("It does not understand you");
        await tell(
          tab,
          "I dream of a beach",
          "What does that dream suggest to you?",
        );
      });
    } finally {
      await tab.close();
    }
  });

  test("03 zzt", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera, the keyboard and colour chosen: the About box is up.
      await typeOnPc(tab, "ZZT\n");
      await expect
        .poll(() => screenText(tab), { timeout: 15_000 })
        .toContain("Game controller:");
      await typeOnPc(tab, "k");
      await tab.waitForTimeout(1_500);
      await typeOnPc(tab, "c");
      await expect
        .poll(() => screenText(tab), { timeout: 15_000 })
        .toContain("About ZZT");
      await tab.waitForTimeout(800);
      await film(tab, shotFor(3), async ({ cue, pace }) => {
        await pace(400);
        await pressOnPc(tab, "Escape");
        await expect
          .poll(() => screenText(tab), { timeout: 15_000 })
          .toContain("Town of ZZT");
        await tab.waitForTimeout(1_200);
        await typeOnPc(tab, "p");
        await expect
          .poll(() => screenText(tab), { timeout: 15_000 })
          .toContain("Health:100");
        await cue("Tim Sweeney made it");
        await walk(tab, ["ArrowUp", "ArrowUp", "ArrowRight", "ArrowRight"]);
        await cue("Its board editor");
        await walk(tab, ["ArrowUp", "ArrowRight", "ArrowRight"]);
      });
    } finally {
      await tab.close();
    }
  });

  test("04 super zzt", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera, the keyboard, colour, and the story's pages.
      await typeOnPc(tab, "SUPERZZT\n");
      await expect
        .poll(() => screenText(tab), { timeout: 15_000 })
        .toContain("Game controller:");
      await typeOnPc(tab, "k");
      await tab.waitForTimeout(1_500);
      await typeOnPc(tab, "c");
      await expect
        .poll(() => screenText(tab), { timeout: 15_000 })
        .toContain("Play Game");
      await typeOnPc(tab, "p");
      for (let page = 0; page < 12; page++) {
        if ((await screenText(tab)).includes("Health")) break;
        await tab.waitForTimeout(2_000);
        await pressOnPc(tab, "Enter");
      }
      await expect
        .poll(() => screenText(tab), { timeout: 15_000 })
        .toContain("Health");
      await tab.waitForTimeout(1_000);
      await film(tab, shotFor(4), async ({ cue, pace }) => {
        await pace(400);
        await walk(tab, ["ArrowRight", "ArrowRight", "ArrowRight", "ArrowUp"]);
        await cue("The world scrolls");
        await walk(tab, [
          "ArrowRight",
          "ArrowRight",
          "ArrowRight",
          "ArrowRight",
        ]);
        await cue("Both games are free");
        await walk(tab, ["ArrowUp", "ArrowRight"]);
      });
    } finally {
      await tab.close();
    }
  });

  test("05 lure of the temptress", async () => {
    test.setTimeout(5 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera, the opening story, to Diermot's cell.
      await lureCell(tab);
      await tab.waitForTimeout(1_500);
      await film(tab, shotFor(5), async ({ cue, pace }) => {
        await pace(600);
        await cue("Click where to go");
        await mouseDelta(tab, 40, 20);
        await clickOnPc(tab);
        await cue("Revolution went on");
        await mouseDelta(tab, -70, 0);
        await clickOnPc(tab);
      });
    } finally {
      await tab.close();
    }
  });
});
