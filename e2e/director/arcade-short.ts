/**
 * An arcade Short, as EP38's set its shape: on a phone held upright (the shot
 * list's frame is `phone` — 360x640 CSS at 3x, touch, `camera.ts`), kestrel
 * opens the game from the Start menu (scene 1) and plays it with the pad the
 * static host draws on a touch screen (scene 2) — the phone tour's Arcade walk
 * (tests/mobile-tour.spec.ts, MB37). A Short is this shape with its game and
 * the line #lobby says as the camera arrives (`ArcadeShort`).
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage } from "../pages/ConnectPage";
import {
  DOWNLOAD_MS,
  DoomEngineGame,
  levelStarts,
  mainMenuOnPad,
  newGameOnPad,
  readyDoomOnPhone,
  routeOnPad,
  thumbOnPad,
  titleUrl,
  warmDoom,
} from "./arcade";
import { DIRECTOR_FRAME } from "./camera";
import { Cast, Line } from "./cast";
import { cameraContext, filmCrew, shotFor, turnTipsOff } from "./shots";

export type ArcadeShort = {
  /** The describe's name: "EP39 Short Freedoom on a phone". */
  name: string;
  game: DoomEngineGame;
  /** #lobby's talk before the camera arrives, and the line said as it does. */
  earlier: Line[];
  lively: Line;
  /** How many steps of the game's walk the pad plays: a short walk, then Fire. */
  steps: number;
  /** The sentences the pad and the play start on, when not a shooter's. */
  padCue?: string;
  playCue?: string;
  /** A game with no Fire button ends its walk without one. */
  noFire?: boolean;
};

const PASSWORD = "retro1998";
// kestrel plays: Pixel is the arcade's bot.
const PLAYER = "kestrel";

// #lobby, busy when the camera arrives. nova joins first and owns it.
const CAST = ["nova", "lumen", "bytebard", "dialup_dan"];

export function arcadeShort(short: ArcadeShort) {
  const { game } = short;

  test.describe.configure({ mode: "serial" });

  test.describe(short.name, () => {
    let cast: Cast;
    let ctx: BrowserContext;
    let page: Page;
    let chat: ChatPage;
    // The game's tab, opened on camera in scene 1 and played in scene 2.
    let doom: Page | undefined;

    test.beforeAll(async ({ browser }) => {
      // The set-up loads the game's data once, off camera: up to DOWNLOAD_MS.
      test.setTimeout(DOWNLOAD_MS + 4 * 60_000);
      expect(DIRECTOR_FRAME, "a Short is filmed on a phone").toBe("phone");
      cast = await Cast.assemble(browser, CAST, PASSWORD);
      await cast.command("nova", "/topic Welcome to #lobby — be excellent");
      await cast.command("nova", "/op lumen");
      await cast.command("nova", "/voice bytebard");
      await cast.play(short.earlier);

      ctx = await cameraContext(browser, PLAYER, {
        timezoneId: "Europe/London",
      });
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

      // The game's data is cached, so it opens quickly on camera.
      await warmDoom(ctx, titleUrl(game), game);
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
        `desktop-launcher-window-arcade-${game.category ?? "fps"}`,
        "desktop-launcher-window-arcade",
      ]) {
        const folder = page.getByTestId(id);
        if (await folder.isVisible()) {
          await folder.locator('[data-window-control="close"]').tap();
          await expect(folder).toBeHidden();
        }
      }
    }

    /** Start ▸ Games ▸ Arcade ▸ First-Person Shooters ▸ the game: its sheet. */
    async function doomSheet(pause: (ms: number) => Promise<void>) {
      await chat.startButton.tap();
      await pause(250);
      await chat.startGamesSubmenuTrigger.tap();
      await pause(250);
      await page.getByTestId("start-menu-folder-arcade").tap();
      await pause(250);
      await page
        .getByTestId(`start-menu-folder-arcade-${game.category ?? "fps"}`)
        .tap();
      await pause(250);
      await page.getByTestId(`start-menu-item-game-${game.id}`).tap();
      await expect(page.getByTestId("arcade-game-preview")).toBeVisible();
    }

    /** Play, and the tab's confirm: the game opens at its title in a tab of its own. */
    async function play(): Promise<Page> {
      await page.getByTestId(`solo-game-start-${game.id}`).tap();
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
          await cast.say(short.lively.by, short.lively.says);
          await pace(900);
          // The menus start before their sentence: the walk to the game is long.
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
      // Off camera, when scene 1 did not open it: the game at its title.
      if (!doom || doom.isClosed()) {
        await arcadeClosed();
        await doomSheet((ms) => page.waitForTimeout(ms));
        doom = await play();
      }
      const tab = doom;
      await tab.bringToFront();
      await readyDoomOnPhone(tab, game);
      // Off camera: the main menu, open over the title's demo; the rest of the
      // menus are picked on camera. A game that starts on a map has none.
      await mainMenuOnPad(tab, game);

      await filmCrew(
        { [PLAYER]: tab },
        shotFor(2),
        async ({ cue, focus }) => {
          await cue(short.padCue ?? "A pad appears");
          await focus(tab.locator(".rhc-pad"));
          const level = levelStarts(tab, game);
          await newGameOnPad(tab, game);
          await level;

          await cue(short.playCue ?? "Walk, turn, and fire");
          await focus(null);
          // A short walk, then fire: longer walks on the pad meet a wall.
          await routeOnPad(tab, game, 0, short.steps);
          if (!short.noFire) await thumbOnPad(tab, "Fire", 250);
        },
        { kind: "full", cameras: [PLAYER] },
      );
      await arcadeClosed();
    });
  });
}
