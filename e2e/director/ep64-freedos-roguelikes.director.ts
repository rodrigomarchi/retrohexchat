/**
 * Director — EP64, "Roguelikes on a DOS PC".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/64-freedos-roguelikes/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (dos.spec.ts: AC23; dos-roguelikes.spec.ts: AC120–AC123).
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
  {
    by: "lumen",
    says: "NetHack on the DOS PC, my archeologist died on level 3",
  },
  { by: "bytebard", says: "Moria! I bought a torch in town and met an orc" },
  { by: "orbit", says: "Noudar is a 3D dungeon, it runs smooth on the PC" },
];

test.describe.configure({ mode: "serial" });

test.describe("EP64 roguelikes on a DOS PC", () => {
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

  const graphical = (tab: Page) =>
    tab.evaluate(
      () =>
        getComputedStyle(
          document.querySelector("#screen_container canvas") as HTMLElement,
        ).display !== "none",
    );

  async function walk(tab: Page, keys: string[], gap = 450) {
    for (const key of keys) {
      if (key.length === 1) await typeOnPc(tab, key);
      else await pressOnPc(tab, key);
      await tab.waitForTimeout(gap);
    }
  }

  /** Off camera: NetHack started, a name given, a character picked. */
  async function nethackStory(tab: Page) {
    await typeOnPc(tab, "NETHACK\n");
    await expect
      .poll(() => screenText(tab), { timeout: 20_000 })
      .toContain("Who are you?");
    await typeOnPc(tab, "kestrel\n");
    await expect
      .poll(() => screenText(tab), { timeout: 15_000 })
      .toContain("Shall I pick");
    await typeOnPc(tab, "y");
    await expect
      .poll(() => screenText(tab), { timeout: 15_000 })
      .toContain("Is this ok?");
    await typeOnPc(tab, "y");
    await expect
      .poll(() => screenText(tab), { timeout: 15_000 })
      .toContain("--More--");
    await tab.waitForTimeout(800);
  }

  /** The story's pages, each ended by --More--; Dlvl is drawn under them. */
  async function nethackLevel(tab: Page) {
    for (let more = 0; more < 6; more++) {
      if (!(await screenText(tab)).includes("--More--")) break;
      await pressOnPc(tab, "Enter");
      await tab.waitForTimeout(1_200);
    }
    await expect
      .poll(() => screenText(tab), { timeout: 15_000 })
      .not.toContain("--More--");
  }

  const AROUND = [
    "ArrowRight",
    "ArrowRight",
    "ArrowDown",
    "ArrowLeft",
    "ArrowUp",
  ];

  test("00 cold open", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await nethackStory(tab);
      await nethackLevel(tab);
      await film(tab, shotFor(0), async ({ cue, pace }) => {
        await pace(400);
        await walk(tab, AROUND.slice(0, 3), 600);
        await cue("This is NetHack");
        await walk(tab, AROUND.slice(3), 600);
        await cue("Here are four dungeons");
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
      await expect(viewer.getByTestId("dos-card-nethack")).toBeAttached();
      await cue("Each sheet gives the command");
      const card = viewer.getByTestId("dos-card-nethack");
      await card.scrollIntoViewIfNeeded();
      await pointAt(viewer, card);
      await card.click();
      await expect(viewer.getByTestId("dos-sheet-nethack")).toBeVisible();
      await focus(viewer.getByTestId("dos-command"));
      await cue("Open the PC");
      await focus(null);
    });
  });

  test("02 nethack", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await nethackStory(tab);
      await film(tab, shotFor(2), async ({ cue, pace }) => {
        await pace(1500);
        await nethackLevel(tab);
        await cue("Every level is new");
        await walk(tab, AROUND.slice(0, 3), 600);
        await cue("It grew from Rogue");
        await walk(tab, AROUND.slice(3), 600);
      });
    } finally {
      await tab.close();
    }
  });

  test("03 umoria", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera, a human warrior made and named.
      await typeOnPc(tab, "MORIA\n");
      await tab.waitForTimeout(6_000);
      await pressOnPc(tab, "Escape");
      const asked = (prompt: string) =>
        expect
          .poll(() => screenText(tab), { timeout: 15_000 })
          .toContain(prompt);
      await asked("Choose a race");
      await typeOnPc(tab, "a");
      await asked("Choose a sex");
      await typeOnPc(tab, "m");
      await asked("ESC to accept characteristics");
      await pressOnPc(tab, "Escape");
      await asked("Choose a class");
      await typeOnPc(tab, "a");
      await asked("Class       : Warrior");
      await tab.waitForTimeout(1_500);
      await typeOnPc(tab, "kestrel\n");
      await asked("Press any key to continue");
      await film(tab, shotFor(3), async ({ cue, pace }) => {
        await pace(400);
        await pressOnPc(tab, "Space");
        await asked("Town level");
        await cue("Buy food and torches");
        await walk(tab, ["l", "l", "l", "j"], 550);
        await cue("Robert Koeneke wrote Moria");
        await walk(tab, ["l", "l", "k", "l"], 550);
      });
    } finally {
      await tab.close();
    }
  });

  test("04 dungeon crawl", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera, a name, a human fighter and a short sword.
      await typeOnPc(tab, "LINCRAWL\n");
      await tab.waitForTimeout(6_000);
      await typeOnPc(tab, "kestrel\n");
      await tab.waitForTimeout(2_000);
      await typeOnPc(tab, "a");
      await tab.waitForTimeout(2_000);
      await typeOnPc(tab, "a");
      await tab.waitForTimeout(2_000);
      await film(tab, shotFor(4), async ({ cue, pace }) => {
        await pace(400);
        await typeOnPc(tab, "a");
        await expect
          .poll(() => screenText(tab), { timeout: 15_000 })
          .toContain("Welcome, kestrel the Human Fighter.");
        await cue("Choose a species");
        await walk(tab, ["j", "j", "h", "h"], 550);
        await cue("Your first heroes");
        await walk(tab, ["k", "l", "l"], 550);
      });
    } finally {
      await tab.close();
    }
  });

  test("05 dungeons of noudar", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera, no sound, the title and the story.
      await typeOnPc(tab, "NOUDAR\n");
      await expect
        .poll(() => screenText(tab), { timeout: 20_000 })
        .toContain("Please select a sound driver");
      await typeOnPc(tab, "4");
      await expect.poll(() => graphical(tab), { timeout: 20_000 }).toBe(true);
      await tab.waitForTimeout(4_000);
      await pressOnPc(tab, "Enter");
      await tab.waitForTimeout(4_000);
      await pressOnPc(tab, "Enter");
      await tab.waitForTimeout(4_000);
      await film(tab, shotFor(5), async ({ cue, pace }) => {
        await pace(400);
        await walk(tab, ["ArrowUp", "ArrowUp"], 900);
        await cue("You are an old knight");
        await walk(tab, ["ArrowLeft", "ArrowUp", "ArrowUp"], 900);
        await cue("Daniel Monteiro made it");
        await walk(tab, ["ArrowRight", "ArrowUp"], 900);
      });
    } finally {
      await tab.close();
    }
  });
});
