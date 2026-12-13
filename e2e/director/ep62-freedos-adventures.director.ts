/**
 * Director — EP62, "Adventures on a DOS PC".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/62-freedos-adventures/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (dos.spec.ts: AC23; dos-adventures.spec.ts: AC109–AC113).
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
  { by: "lumen", says: "Zork is on the DOS PC, I got eaten by a grue already" },
  {
    by: "bytebard",
    says: "Beyond the Titanic: the iceberg comes fast, then you have to survive",
  },
  {
    by: "orbit",
    says: "The Mistral Report is a spy game in 3D, made in Brazil",
  },
];

test.describe.configure({ mode: "serial" });

test.describe("EP62 adventures on a DOS PC", () => {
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

  const lastRow = async (tab: Page) =>
    (await screenText(tab))
      .split("\n")
      .filter((r) => r.trim())
      .pop();

  /** A sentence typed at an adventure's prompt, and its answer awaited. */
  async function say(tab: Page, line: string, answer: string | RegExp) {
    await typeOnPc(tab, `${line}\n`, 45);
    await expect
      .poll(() => screenText(tab), { timeout: 15_000 })
      .toMatch(answer);
  }

  const picture = (tab: Page) =>
    tab.evaluate(() =>
      (
        document.querySelector("#screen_container canvas") as HTMLCanvasElement
      ).toDataURL(),
    );

  test("00 cold open", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera, Zork played to the open trap door, with no light.
      await typeOnPc(tab, "ZORK1\n");
      await expect
        .poll(() => screenText(tab), { timeout: 20_000 })
        .toContain("West of House");
      for (const [line, answer] of [
        ["n", "North of House"],
        ["e", "Behind House"],
        ["open window", "you open the window"],
        ["enter", "Kitchen"],
        ["w", "Living Room"],
        ["move rug", "closed trap door"],
        ["open trap door", "rickety staircase"],
      ])
        await say(tab, line, answer);
      await film(tab, shotFor(0), async ({ cue, pace }) => {
        await pace(500);
        await say(tab, "d", "You are likely to be eaten by a grue.");
        await cue("This is Zork");
        await cue("It runs on a DOS PC");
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
      await expect(viewer.getByTestId("dos-card-zork")).toBeVisible();
      await cue("Each sheet gives the command");
      const card = viewer.getByTestId("dos-card-zork");
      await pointAt(viewer, card);
      await card.click();
      await expect(viewer.getByTestId("dos-sheet-zork")).toBeVisible();
      await focus(viewer.getByTestId("dos-command"));
      await cue("Open the PC");
      await focus(null);
    });
  });

  test("02 zork", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      await film(tab, shotFor(2), async ({ cue, pace }) => {
        await pace(400);
        await typeOnPc(tab, "zork1\n", 60);
        await expect
          .poll(() => screenText(tab), { timeout: 20_000 })
          .toContain("West of House");
        await cue("Open the mailbox");
        await say(tab, "open mailbox", "reveals a leaflet");
        await say(tab, "read leaflet", "WELCOME TO ZORK!");
        await cue("Four friends wrote");
        await say(tab, "n", "North of House");
        await cue("Infocom sold it");
        await say(tab, "e", "Behind House");
      });
    } finally {
      await tab.close();
    }
  });

  test("03 beyond the titanic", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera, colour, one drive, and the two title screens.
      await typeOnPc(tab, "TITANIC\n");
      await tab.waitForTimeout(5_000);
      await typeOnPc(tab, "y");
      await tab.waitForTimeout(2_000);
      await typeOnPc(tab, "1");
      await tab.waitForTimeout(2_000);
      await pressOnPc(tab, "Space");
      await tab.waitForTimeout(2_000);
      await pressOnPc(tab, "Space");
      await expect.poll(() => lastRow(tab), { timeout: 20_000 }).toMatch(/^»/);
      await film(tab, shotFor(3), async ({ cue, pace }) => {
        await pace(800);
        await cue("Look around");
        await say(tab, "l", /Ship's Fore/);
        await say(tab, "i", "You have nothing of interest.");
        await say(tab, "ex deck", /»\s*$/);
        await cue("Then the ship strikes");
        for (let move = 0; move < 6; move++) {
          if ((await screenText(tab)).includes("struck an iceburg")) break;
          await say(tab, "l", /»\s*$/);
        }
        await expect.poll(() => screenText(tab)).toContain("struck an iceburg");
      });
    } finally {
      await tab.close();
    }
  });

  test("04 supernova", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera, colour, the title screens and a code name.
      await typeOnPc(tab, "NOVA\n");
      await tab.waitForTimeout(5_000);
      await typeOnPc(tab, "c");
      await tab.waitForTimeout(2_000);
      await pressOnPc(tab, "Space");
      await tab.waitForTimeout(2_000);
      await pressOnPc(tab, "Space");
      await tab.waitForTimeout(2_000);
      await typeOnPc(tab, "kestrel\n");
      await expect
        .poll(() => screenText(tab), { timeout: 20_000 })
        .toContain("bartender");
      await film(tab, shotFor(4), async ({ cue, pace }) => {
        await pace(800);
        await cue("You start as a miner");
        await say(tab, "i", "a rusty key");
        await cue("Type CLUE");
        await say(tab, "clue", "A clue costs 25 points");
        await cue("The bartender has a question");
        // He asks after a move or a few, when the game decides.
        for (let move = 0; move < 6; move++) {
          if ((await screenText(tab)).includes("What'll you have to drink"))
            break;
          await say(tab, move ? "l" : "n", /»\s*│?\s*$/m);
          await tab.waitForTimeout(400);
        }
        await expect
          .poll(() => screenText(tab))
          .toContain("What'll you have to drink");
      });
    } finally {
      await tab.close();
    }
  });

  test("05 the mistral report", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera, no sound, and the main menu ready for keys.
      await typeOnPc(tab, "MISTRAL\n");
      await expect
        .poll(() => screenText(tab), { timeout: 20_000 })
        .toContain("Select Sound Driver");
      await typeOnPc(tab, "4");
      await expect.poll(() => graphical(tab), { timeout: 20_000 }).toBe(true);
      await tab.waitForTimeout(6_000);
      await film(tab, shotFor(5), async ({ cue, pace }) => {
        await pace(800);
        const menu = await picture(tab);
        await pressOnPc(tab, "Enter");
        await expect
          .poll(() => picture(tab), { timeout: 20_000 })
          .not.toBe(menu);
        await cue("Choose Investigate");
        for (let step = 0; step < 3; step++) {
          // Each press waits for the menu: a quick one is lost.
          await pressOnPc(tab, "ArrowDown");
          await tab.waitForTimeout(700);
        }
        await pressOnPc(tab, "Enter");
        await cue("Stay along the walls");
        for (const key of ["ArrowUp", "ArrowLeft", "ArrowUp"]) {
          await pressOnPc(tab, key);
          await tab.waitForTimeout(500);
        }
        await cue("Daniel Monteiro made it");
        await pressOnPc(tab, "ArrowUp");
      });
    } finally {
      await tab.close();
    }
  });

  test("06 ivan", async () => {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      // Off camera, a hero named, the story read, and New Attnam entered.
      await typeOnPc(tab, "IVAN\n");
      await expect.poll(() => graphical(tab), { timeout: 30_000 }).toBe(true);
      await tab.waitForTimeout(4_000);
      await typeOnPc(tab, "1");
      await tab.waitForTimeout(3_000);
      await typeOnPc(tab, "kestrel\n");
      await tab.waitForTimeout(4_000);
      await pressOnPc(tab, "Enter");
      await tab.waitForTimeout(2_500);
      await pressOnPc(tab, "Space");
      await tab.waitForTimeout(2_500);
      await pressOnPc(tab, "Escape");
      await tab.waitForTimeout(3_000);
      await typeOnPc(tab, ">");
      await tab.waitForTimeout(8_000);
      await film(tab, shotFor(6), async ({ cue, pace }) => {
        await pace(800);
        for (const key of ["ArrowUp", "ArrowUp", "ArrowRight"]) {
          await pressOnPc(tab, key);
          await tab.waitForTimeout(700);
        }
        await cue("Its name is Latin");
        for (const key of ["ArrowRight", "ArrowRight", "ArrowUp"]) {
          await pressOnPc(tab, key);
          await tab.waitForTimeout(700);
        }
        await cue("It even tracks each arm");
        for (const key of ["ArrowRight", "ArrowDown", "ArrowRight"]) {
          await pressOnPc(tab, key);
          await tab.waitForTimeout(700);
        }
      });
    } finally {
      await tab.close();
    }
  });
});
