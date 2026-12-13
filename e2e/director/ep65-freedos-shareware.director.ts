/**
 * Director — EP65, "90s shareware on a DOS PC".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/65-freedos-shareware/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (dos.spec.ts: AC23; dos-shareware.spec.ts: AC125–AC133).
 *
 * kestrel's screen is the only camera: the chat's desktop, then the PC's own
 * tab. Every scene is filmable alone: each opens, off camera, what it needs —
 * the DOS Prompt's window, or a PC freshly booted in its tab.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import { holdOnPc, openDosPc } from "../helpers/dosPc";
import { startKroz, startShareware } from "../helpers/dosShareware";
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
    says: "Commander Keen on the DOS PC, the first episode is all there",
  },
  {
    by: "bytebard",
    says: "Duke Nukem II! I had this on four floppies in 1993",
  },
  { by: "orbit", says: "Kroz is pure text and still hard, I died on level 2" },
];

test.describe.configure({ mode: "serial" });

test.describe("EP65 shareware on a DOS PC", () => {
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

  /** Held keys, one after another: how these games are played. */
  async function play(tab: Page, keys: [string, number][]) {
    for (const [key, ms] of keys) {
      await holdOnPc(tab, key, ms);
      await tab.waitForTimeout(250);
    }
  }

  const RUN: [string, number][] = [
    ["ArrowRight", 900],
    ["ArrowRight", 700],
    ["ArrowLeft", 500],
    ["ArrowRight", 900],
  ];

  /** A game started off camera, then played on camera between its cues. */
  async function shareware(
    scene: number,
    start: (tab: Page) => Promise<void>,
    cues: string[],
    keys: [string, number][] = RUN,
  ) {
    test.setTimeout(5 * 60_000);
    const tab = await freshPc();
    try {
      await start(tab);
      await tab.waitForTimeout(1_000);
      await film(tab, shotFor(scene), async ({ cue, pace }) => {
        await pace(400);
        // The first sentence can be short: only a step or two before it.
        await play(tab, keys.slice(0, 2));
        for (const line of cues) {
          await cue(line);
          await play(tab, keys);
        }
      });
    } finally {
      await tab.close();
    }
  }

  test("00 cold open", () =>
    shareware(0, (tab) => startShareware(tab, "duke2"), [
      "The first episode was free",
    ]));

  test("01 where they are", async () => {
    test.setTimeout(3 * 60_000);
    await windowOpen();
    await restCursor(viewer);
    await film(viewer, shotFor(1), async ({ cue, pace, focus }) => {
      await pace(400);
      const tab = viewer.getByTestId("dos-tab-action");
      await pointAt(viewer, tab);
      await tab.click();
      await expect(viewer.getByTestId("dos-card-keen1")).toBeAttached();
      await cue("Each sheet gives the command");
      const card = viewer.getByTestId("dos-card-keen1");
      await card.scrollIntoViewIfNeeded();
      await pointAt(viewer, card);
      await card.click();
      await expect(viewer.getByTestId("dos-sheet-keen1")).toBeVisible();
      await focus(viewer.getByTestId("dos-command"));
      await cue("Most of them are from Apogee");
      await focus(null);
    });
  });

  test("02 commander keen", () =>
    shareware(
      2,
      (tab) => startShareware(tab, "keen1"),
      ["id Software made it"],
      [
        ["ArrowRight", 700],
        ["ArrowDown", 700],
        ["ArrowRight", 700],
      ],
    ));

  test("03 commander keen 4", () =>
    shareware(3, (tab) => startShareware(tab, "keen4"), [
      "Keen has to save the galaxy",
    ]));

  test("04 kroz", () =>
    shareware(
      4,
      startKroz,
      ["Scott Miller made it"],
      [
        ["ArrowRight", 200],
        ["ArrowRight", 200],
        ["ArrowDown", 200],
        ["ArrowRight", 200],
      ],
    ));

  // A hint globe stands just right of Cosmo: touching it opens a hint box
  // that keys cannot close while its text is still being written. He walks
  // left, toward his ship, and back a little.
  test("05 cosmo", () =>
    shareware(
      5,
      (tab) => startShareware(tab, "cosmo"),
      ["He climbs the walls"],
      [
        ["ArrowLeft", 700],
        ["ArrowLeft", 500],
        ["ArrowRight", 300],
        ["ArrowLeft", 600],
        ["ArrowRight", 300],
      ],
    ));

  test("07 secret agent", () =>
    shareware(
      7,
      (tab) => startShareware(tab, "secretag"),
      ["Find the dynamite"],
      [
        ["ArrowRight", 700],
        ["ArrowDown", 700],
        ["ArrowRight", 700],
      ],
    ));

  test("08 duke nukem ii", () =>
    shareware(8, (tab) => startShareware(tab, "duke2"), [
      "Aliens kidnap Duke",
    ]));

  test("09 hocus pocus", () =>
    shareware(9, (tab) => startShareware(tab, "hocus"), [
      "Collect every crystal",
    ]));

  test("10 major stryker", () =>
    shareware(
      10,
      (tab) => startShareware(tab, "stryker"),
      ["Allen Blum made it", "Monster Bash, Raptor"],
      [
        ["ArrowLeft", 600],
        ["ArrowUp", 500],
        ["ArrowRight", 800],
        ["ArrowDown", 500],
      ],
    ));
});
