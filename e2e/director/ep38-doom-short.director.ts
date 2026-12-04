/**
 * Director — the EP38 Short, "DOOM from 1993, free and legal, on your phone".
 *
 * Films a YouTube Short: the shot list's frame is `phone`, so the browser is a
 * phone held upright (360x640 CSS at 3x, touch — `camera.ts`). The script
 * lives in `retro_hex_chat_videos/episodes/38-doom-short/script.md`;
 * its beats are the phone tour spec's Arcade walk (tests/mobile-tour.spec.ts,
 * MB37): Start ▸ Games ▸ Arcade, DOOM's sheet, Play, and the game played with
 * the pad the static host draws on a touch screen.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage } from "../pages/ConnectPage";
import {
  DOOM_TITLE,
  mainMenuOnPad,
  newGameOnPad,
  doomRouteOnPad,
  thumbOnPad,
  readyDoomOnPhone,
  warmDoom,
} from "./arcade";
import { DIRECTOR_FRAME } from "./camera";
import { Cast, Line } from "./cast";
import { cameraContext, filmCrew, shotFor, turnTipsOff } from "./shots";

const PASSWORD = "retro1998";
// kestrel plays: Pixel is the arcade's bot.
const PLAYER = "kestrel";

// #lobby, busy when the camera arrives. nova joins first and owns it.
const CAST = ["nova", "lumen", "bytebard", "dialup_dan"];
const EARLIER: Line[] = [
  { by: "bytebard", says: "anyone else still have a 56k modem somewhere?" },
  { by: "dialup_dan", says: "mine is next to the zip drive 😄" },
  { by: "lumen", says: "just beat E1M3 in the arcade without saving" },
  { by: "bytebard", says: "no way, the secret exit too?" },
];
const LIVELY: Line = {
  by: "lumen",
  says: "DOOM on the train again? 🔫",
  then: 0,
};

test.describe.configure({ mode: "serial" });

test.describe("EP38 Short DOOM on a phone", () => {
  let cast: Cast;
  let ctx: BrowserContext;
  let page: Page;
  let chat: ChatPage;
  // The game's tab, opened on camera in scene 1 and played in scene 2.
  let doom: Page | undefined;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(4 * 60_000);
    expect(DIRECTOR_FRAME, "a Short is filmed on a phone").toBe("phone");
    cast = await Cast.assemble(browser, CAST, PASSWORD);
    await cast.command("nova", "/topic Welcome to #lobby — be excellent");
    await cast.command("nova", "/op lumen");
    await cast.command("nova", "/voice bytebard");
    await cast.play(EARLIER);

    ctx = await cameraContext(browser, PLAYER, { timezoneId: "Europe/London" });
    page = await ctx.newPage();
    const connect = new ConnectPage(page);
    chat = new ChatPage(page);
    await connect.open();
    await connect.signIn(PLAYER, PASSWORD);
    await chat.waitUntilConnected();
    await turnTipsOff(page, PLAYER);
    await chat.waitUntilConnected();
    await chat.switchToTab("#lobby");
    await chatInView();

    // DOOM's 7.5 MB are cached, so the game opens quickly on camera.
    await warmDoom(ctx, DOOM_TITLE);
    await page.bringToFront();
  });

  test.afterAll(async () => {
    await cast?.dismiss();
    await ctx?.close();
  });

  /**
   * Off camera: the channel's lines in view. On a phone the conversations and
   * the people are drawers over the chat, and one opens on its own after a join.
   */
  async function chatInView() {
    for (const drawer of ["conversations", "nicklist"]) {
      const toggle = page.getByTestId(`conversation-toolbar-${drawer}`);
      // A drawer can reopen under the tap while the tab switch it follows
      // is still being drawn: tap again until it stays shut.
      await expect(async () => {
        if ((await toggle.getAttribute("aria-pressed")) === "true") {
          await toggle.tap();
        }
        await expect(toggle).toHaveAttribute("aria-pressed", "false", {
          timeout: 1500,
        });
      }).toPass({ timeout: 15_000 });
    }
  }

  /** Off camera: no game in progress, the Arcade and its folders shut. */
  async function arcadeClosed() {
    if (doom && !doom.isClosed()) await doom.close();
    doom = undefined;
    await page.bringToFront();
    const window = page.getByTestId("arcade-games-window");
    if (await window.isVisible()) {
      const end = page.getByTestId("solo-session-end");
      if (await end.isVisible()) await end.tap();
      else await window.locator('[data-window-control="close"]').tap();
      await expect(window).toBeHidden();
    }
    for (const id of [
      "desktop-launcher-window-arcade-fps",
      "desktop-launcher-window-arcade",
    ]) {
      const folder = page.getByTestId(id);
      if (await folder.isVisible()) {
        await folder.locator('[data-window-control="close"]').tap();
        await expect(folder).toBeHidden();
      }
    }
  }

  /** Start ▸ Games ▸ Arcade ▸ First-Person Shooters ▸ DOOM: its sheet. */
  async function doomSheet(pause: (ms: number) => Promise<void>) {
    await chat.startButton.tap();
    await pause(250);
    await chat.startGamesSubmenuTrigger.tap();
    await pause(250);
    await page.getByTestId("start-menu-folder-arcade").tap();
    await pause(250);
    await page.getByTestId("start-menu-folder-arcade-fps").tap();
    await pause(250);
    await page.getByTestId("start-menu-item-game-doom_shareware").tap();
    await expect(page.getByTestId("arcade-game-preview")).toBeVisible();
  }

  /** Play, and the tab's confirm: DOOM opens at its title in a tab of its own. */
  async function play(): Promise<Page> {
    await page.getByTestId("solo-game-start-doom_shareware").tap();
    const popup = ctx.waitForEvent("page");
    await page.getByTestId("open-tab-confirm-open").tap();
    return popup;
  }

  test("01 free, and legal", async () => {
    await arcadeClosed();
    await chatInView();
    await filmCrew(
      { [PLAYER]: page },
      shotFor(1),
      async ({ cue, follow, pace }) => {
        await cast.say(LIVELY.by, LIVELY.says);
        await pace(900);
        // The menus start before their sentence: the walk to DOOM is long.
        await doomSheet(pace);

        await cue("free to play");
        await pace(300);
        doom = await play();
        await follow(doom);
      },
      { kind: "full", cameras: [PLAYER] },
    );
  });

  test("02 thumbs on the pad", async () => {
    // Off camera, when scene 1 did not open it: DOOM at its title.
    if (!doom || doom.isClosed()) {
      await arcadeClosed();
      await doomSheet((ms) => page.waitForTimeout(ms));
      doom = await play();
    }
    const game = doom;
    await game.bringToFront();
    await readyDoomOnPhone(game);
    // Off camera: the main menu, open over the title's demo; New Game, the
    // episode and the skill are picked on camera.
    await mainMenuOnPad(game);

    await filmCrew(
      { [PLAYER]: game },
      shotFor(2),
      async ({ cue, focus }) => {
        await cue("A pad appears");
        await focus(game.locator(".rhc-pad"));
        await newGameOnPad(game);

        await cue("Walk, turn, and fire");
        await focus(null);
        // Walk in and turn towards the window, then fire: a second walk on the
        // pad runs into the pillar beside it.
        await doomRouteOnPad(game, 0, 2);
        await thumbOnPad(game, "Fire", 250);
      },
      { kind: "full", cameras: [PLAYER] },
    );
    await arcadeClosed();
  });
});
