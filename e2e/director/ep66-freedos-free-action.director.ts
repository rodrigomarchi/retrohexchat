/**
 * Director — EP66, "Free action games on a DOS PC".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/66-freedos-free-action/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (dos.spec.ts: AC23; dos-action.spec.ts: AC135–AC139).
 *
 * kestrel's screen is the only camera: the chat's desktop, then the PC's own
 * tab. Every scene is filmable alone: each opens, off camera, what it needs —
 * the DOS Prompt's window, or a PC freshly booted in its tab.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import {
  holdOnPc,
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
  { by: "lumen", says: "Sopwith on the DOS PC! X to speed up, comma to climb" },
  {
    by: "bytebard",
    says: "Ken's Labyrinth, by the man who wrote the Duke 3D engine",
  },
  {
    by: "orbit",
    says: "Zmiy is a snake game made of text, harder than it looks",
  },
];

test.describe.configure({ mode: "serial" });

test.describe("EP66 free action on a DOS PC", () => {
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
      // An empty key is a pause: the plane climbing, for instance.
      if (key) await holdOnPc(tab, key, ms);
      else await tab.waitForTimeout(ms);
      await tab.waitForTimeout(250);
    }
  }

  /** Off camera: Sopwith, one player, novice, the plane on its runway. */
  async function sopwithRunway(tab: Page) {
    await typeOnPc(tab, "SOPWITH\n");
    await tab.waitForTimeout(6_000);
    await typeOnPc(tab, "s");
    await tab.waitForTimeout(3_000);
    await typeOnPc(tab, "n");
    // The plane takes keys a few seconds after the runway is drawn.
    await tab.waitForTimeout(9_000);
  }

  /**
   * Take off, climb and level out: a short comma lifts the nose and a short
   * slash brings it back (held longer, a comma loops the plane into the
   * ground). Then level flight on the throttle.
   */
  const TAKE_OFF: [string, number][] = [
    ["x", 1_200],
    [",", 300],
    ["", 1_000],
    ["/", 250],
  ];
  const CRUISE: [string, number][] = [["x", 700]];

  /** A game started off camera, then played on camera between its cues. */
  async function game(
    scene: number,
    start: (tab: Page) => Promise<void>,
    first: [string, number][],
    cues: [string, [string, number][]][],
  ) {
    test.setTimeout(4 * 60_000);
    const tab = await freshPc();
    try {
      await start(tab);
      await tab.waitForTimeout(800);
      await film(tab, shotFor(scene), async ({ cue, pace }) => {
        await pace(400);
        await play(tab, first);
        for (const [line, keys] of cues) {
          await cue(line);
          await play(tab, keys);
        }
      });
    } finally {
      await tab.close();
    }
  }

  test("00 cold open", () =>
    game(0, sopwithRunway, TAKE_OFF, [
      ["Every game in this video", CRUISE],
      ["Here are five of them", [["x", 400]]],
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
      await expect(viewer.getByTestId("dos-card-sopwith")).toBeAttached();
      await cue("Each sheet gives the command");
      const card = viewer.getByTestId("dos-card-sopwith");
      await card.scrollIntoViewIfNeeded();
      await pointAt(viewer, card);
      await card.click();
      await expect(viewer.getByTestId("dos-sheet-sopwith")).toBeVisible();
      await focus(viewer.getByTestId("dos-command"));
      await cue("The cards show each game");
      await focus(null);
    });
  });

  test("02 sopwith", () =>
    game(2, sopwithRunway, TAKE_OFF, [
      ["Press X to speed up", CRUISE],
      ["Bomb the enemy", CRUISE],
      ["David Clark released it", CRUISE],
    ]));

  test("03 kens labyrinth", () =>
    game(
      3,
      async (tab) => {
        await typeOnPc(tab, "KENLAB\n");
        await tab.waitForTimeout(8_000);
        for (const wait of [3_000, 6_000, 6_000]) {
          await pressOnPc(tab, "Enter");
          await tab.waitForTimeout(wait);
        }
      },
      [["ArrowUp", 1_200]],
      [
        [
          "Ken Silverman wrote it",
          [
            ["ArrowLeft", 500],
            ["ArrowUp", 1_200],
          ],
        ],
        [
          "He went on to write",
          [
            ["ArrowRight", 600],
            ["ArrowUp", 1_000],
          ],
        ],
      ],
    ));

  test("04 pong", () =>
    game(
      4,
      async (tab) => {
        await typeOnPc(tab, "EMPONG\n");
        await tab.waitForTimeout(8_000);
        await pressOnPc(tab, "Enter");
        await tab.waitForTimeout(1_500);
      },
      [["ArrowUp", 500]],
      [
        [
          "Play against the computer",
          [
            ["ArrowDown", 700],
            ["ArrowUp", 400],
          ],
        ],
        [
          "Mateusz Viste wrote it",
          [
            ["ArrowDown", 500],
            ["ArrowUp", 600],
          ],
        ],
      ],
    ));

  test("05 zmiy", async () => {
    test.setTimeout(3 * 60_000);
    const tab = await freshPc();
    try {
      // The snake sets off as soon as the game starts: it starts on camera,
      // and is steered round a square so it does not reach a wall.
      await film(tab, shotFor(5), async ({ cue, pace }) => {
        await pace(300);
        await typeOnPc(tab, "ZMIY\n", 60);
        await expect
          .poll(() => screenText(tab), { timeout: 15_000 })
          .toContain("SCORE:");
        // One turn after another round the square, never back on itself.
        const square = ["ArrowDown", "ArrowLeft", "ArrowUp", "ArrowRight"];
        let turn = 0;
        const steer = async (turns: number) => {
          for (let step = 0; step < turns; step++) {
            await tab.waitForTimeout(500);
            await pressOnPc(tab, square[turn++ % 4]);
          }
        };
        await steer(2);
        await cue("Turn before the walls");
        await steer(3);
        await cue("It runs even on the first PCs");
        await steer(3);
        await cue("Liero, Scorched Earth");
        await steer(4);
      });
    } finally {
      await tab.close();
    }
  });
});
