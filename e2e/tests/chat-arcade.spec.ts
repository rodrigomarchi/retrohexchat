/**
 * @section M - Admin, Server Operations, Bots
 * @flow M20 [done] The Arcade desktop icon opens a folder per category, a category's window shows its game cards, a card opens the game's sheet, which launches a WASM session through a noopener anchor at its own address, and Back returns to the category
 * @flow M43 [done] Every DOOM-engine game (DOOM, Freedoom 1 and 2, FreeDM, Chex Quest, HacX, REKKR) played on a desktop with the keyboard: Play opens the game in its own tab, Esc and Enter go through its menus into a game of the player's own (not the title's demo), W walks, the arrows turn, Ctrl fires, and End session closes the Arcade
 * @flow M44 [done] LibreQuake played on a desktop with the keyboard: Play opens it in its own tab, its data loads whole (LibreQuake's own paks, not plain Quake), Enter picks Solo and New Game into a game of the player's own, W walks, the arrows turn, Ctrl fires, and End session closes the Arcade
 * @flow M45 [done] Wolfenstein 3D played on a desktop with the keyboard: Play opens it in its own tab, ECWolf loads the shareware episode's own data files, Esc and Enter go from its title through New Game, the episode and the skill into Floor 1, the up arrow walks, the left arrow turns, Ctrl fires, and End session closes the Arcade
 * @flow M46 [done] Quake shareware played on a desktop with the keyboard: Play opens it in its own tab, its shareware pak loads whole (all 339 files), Esc and Enter go from the title's demo through Single Player and New Game into the start hall, W walks, the arrows turn, Ctrl fires, and End session closes the Arcade
 * @flow M47 [done] The Quake II demo played on a desktop with the keyboard: Play opens it in its own tab, the demo's pak loads whole (all 1106 files), Esc and Enter go from the title's demo through Game and Easy into Outer Base, W walks, the arrows turn, Ctrl fires, and End session closes the Arcade
 * @flow M51 [done] Flight of the Amazon Queen played on a desktop with the mouse: Play from the Adventures folder opens it in its own tab, its voices and music decode (no MP3 warning), Esc skips the introduction a scene at a time into Joe's hotel room (read from the picture), a left click walks Joe, and Look at from the panel then the chest makes him say what he sees, and End session closes the Arcade
 * @flow M53 [done] Soltys played on a desktop with the mouse: Play from the Adventures folder opens it in its own tab, Esc skips the opening credits into the chief's yard (read from the picture), the line in the panel names what the pointer is on, a left click on the shed's door walks the chief to it, a right click opens it, and End session closes the Arcade
 * @flow M52 [done] Lure of the Temptress played on a desktop with the mouse: Play from the Adventures folder opens it in its own tab, Esc skips the introduction into Diermot's cell (read from the picture), a right click opens a menu of actions, the down arrow moves it to Status and a left click picks it, a left click walks Diermot, Esc asks whether to quit and N stays, and End session closes the Arcade
 * @flow M50 [done] Dreamweb played on a desktop with the mouse: Play from the Adventures folder opens it in its own tab, Esc skips the introduction a part at a time into Eden's bedroom (read from the picture), a click on the jeans names them in the bottom-left box, the disk icon leads to ScummVM's save list, a new save takes a typed name once per key, and End session closes the Arcade
 * @flow M49 [done] Drascula played on a desktop with the mouse: Play from the Adventures folder opens it in its own tab, ScummVM loads its data, Esc skips the introduction into the tavern, a right click opens and closes the verbs and inventory, a left click walks John Hacker, Esc asks to press it again to exit and N stays, and End session closes the Arcade
 * @flow M48 [done] Beneath a Steel Sky played on a desktop with the mouse: Play from the Adventures folder opens it in its own tab, ScummVM loads its CD data whole, Esc skips the comic-book introduction, a left click walks Foster along the gantry, a right click uses, and End session closes the Arcade
 * @flow M40 [done] Play on an arcade game's public page opens the Arcade on that game for a member; a visitor browses the Arcade's folders and is asked to sign in only on picking a game
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import {
  Browser,
  BrowserContext,
  Locator,
  Page,
  test,
  expect,
} from "@playwright/test";
import { ConnectPage } from "../pages/ConnectPage";
import { ChatPage } from "../pages/ChatPage";
import { adminNick, adminPassword } from "../helpers/env";
import { shot } from "../helpers/screenshots";
import { pastRatingCard } from "../helpers/wolfensteinTitle";
import { inTavern, promptRed } from "../helpers/drascula";
import { inPlay } from "../helpers/dreamweb";
import { inPlay as fotaqInPlay } from "../helpers/fotaq";
import { actionsOpen, inCell } from "../helpers/lure";
import {
  chiefAtStart,
  inPlay as soltysInPlay,
  shedOpen,
} from "../helpers/soltys";
import { pictureBox, pictureMeans } from "../helpers/scummvmPicture";

const ADMIN_NICK = adminNick();
const ADMIN_PW = adminPassword();

type TestUser = {
  chat: ChatPage;
  ctx: BrowserContext;
  page: Page;
};

async function knownSignedInUser(
  browser: Browser,
  nick: string,
  password: string,
  locale?: string,
): Promise<TestUser> {
  const ctx = await browser.newContext(
    locale ? { locale: locale.replace("_", "-") } : {},
  );
  const page: Page = await ctx.newPage();
  const connect = new ConnectPage(page);
  const chat = new ChatPage(page);

  await connect.open(locale);
  await connect.signIn(nick, password);
  await chat.waitUntilConnected();

  return { chat, ctx, page };
}

// What the game's canvas shows now, to tell a picture that moved from one that
// did not.
function canvasPicture(canvas: Locator): Promise<Buffer> {
  return canvas.screenshot();
}

// A key held long enough for the engine's tic to see it, as a person presses it.
async function hold(page: Page, key: string, ms: number) {
  await page.keyboard.down(key);
  await page.waitForTimeout(ms);
  await page.keyboard.up(key);
}

test.describe("In-chat Arcade", () => {
  test("the Arcade's folders lead to DOOM's sheet, which launches it", async ({
    browser,
  }) => {
    const user = await knownSignedInUser(
      browser,
      ADMIN_NICK,
      ADMIN_PW,
      "pt_BR",
    );

    try {
      // The Arcade is a folder of categories; the browsing needs no session.
      await user.chat.openArcadeFolder();
      await expect(
        user.chat.arcadeFolderGrid.getByTestId(
          "desktop-launcher-item-folder-arcade-fps",
        ),
      ).toBeVisible();
      await expect(
        user.chat.arcadeFolderGrid.getByTestId(
          "desktop-launcher-item-folder-arcade-adventure",
        ),
      ).toBeVisible();
      await expect(user.chat.arcadeWindow).toHaveCount(0);
      await shot(user.chat.arcadeFolderWindow, "arcade-folder");

      await user.chat.openCategoryOf(
        user.chat.arcadeFolderWindow,
        "arcade-game-doom_shareware",
      );
      const fps = user.page.getByTestId("desktop-launcher-window-arcade-fps");
      const doomCard = fps.getByTestId("arcade-game-doom_shareware");
      await expect(doomCard).toBeInViewport();
      await shot(fps, "arcade-fps-cards");

      await doomCard.click();
      await expect(user.chat.arcadeWindow).toBeVisible();
      await expect(user.page.getByTestId("arcade-game-preview")).toBeVisible();
      await expect(
        user.page.getByTestId("solo-game-start-doom_shareware"),
      ).toBeVisible();
      // The same sheet as the game's public page: its screenshot, its keys,
      // and the help topic one click away.
      const preview = user.page.getByTestId("arcade-game-preview");
      await expect(preview.locator('img[src*="doom-shareware"]')).toBeVisible();
      await expect(
        preview.getByTestId("game-controls").locator("kbd").first(),
      ).toBeVisible();
      await expect(preview.getByTestId("arcade-how-to-play")).toBeVisible();
      await shot(user.chat.arcadeWindow, "doom-game-preview");
      await preview.getByTestId("game-controls").scrollIntoViewIfNeeded();
      await shot(user.chat.arcadeWindow, "doom-game-preview-keys");

      // The game opens through an anchor with `rel="noopener"`, which is what
      // buys it an event loop of its own — measured at 1203 ms against 12 ms.
      // The address is ours and shareable; where the bundle lives is a
      // redirect away.
      const start = user.page.getByTestId("solo-game-start-doom_shareware");
      await expect(start).toHaveAttribute(
        "href",
        "/play/arcade/doom_shareware",
      );
      await expect(start).toHaveAttribute("target", "_blank");
      await expect(start).toHaveAttribute("rel", "noopener");

      // The first click only asks. The domain call that starts the game is held
      // with the tab rather than fired beside it, so at this point nothing has
      // begun — a reader who cancels here has not started a game.
      await start.click();
      const confirm = user.page.getByTestId("open-tab-confirm-open");
      await expect(confirm).toBeVisible();
      await expect(
        user.page.getByTestId("arcade-playing-state"),
      ).not.toBeVisible();

      const popupPromise = user.page.waitForEvent("popup");
      await confirm.click();
      const gameWindow = await popupPromise;
      await gameWindow.waitForLoadState("domcontentloaded");

      // Confirming did both: the tab opened and the server was told.
      await expect(user.page.getByTestId("arcade-playing-state")).toBeVisible();
      expect(await gameWindow.evaluate(() => window.opener === null)).toBe(
        true,
      );
      await expect(user.page.getByTestId("arcade-reopen")).toBeVisible();
      await shot(user.chat.arcadeWindow, "doom-session-started");

      // Back ends the session and puts the game's category in front again.
      await user.page.getByTestId("arcade-back").click();
      await expect(user.chat.arcadeWindow).toHaveCount(0);
      await expect(doomCard).toBeInViewport();
      await user.page.mouse.move(16, 16);
      await shot(fps, "arcade-returned-to-category");
    } finally {
      await user.ctx.close();
    }
  });

  // Each DOOM-engine game's way from its title into a game of the player's
  // own: Esc opens the main menu over the title's demo (Enter alone does not),
  // then Enter picks New Game and whatever that game asks next (an episode,
  // the skill). FreeDM starts on MAP01 by itself (`-warp 1`).
  const DOOM_ENGINE_GAMES = [
    { id: "doom_shareware", menu: ["Escape", "Enter", "Enter", "Enter"] },
    { id: "freedoom1", menu: ["Escape", "Enter", "Enter", "Enter"] },
    { id: "freedoom2", menu: ["Escape", "Enter", "Enter"] },
    { id: "freedm", menu: [] },
    { id: "chex_quest", menu: ["Escape", "Enter", "Enter"] },
    { id: "hacx", menu: ["Escape", "Enter", "Enter"] },
    { id: "rekkr", menu: ["Escape", "Enter", "Enter", "Enter"] },
  ];

  for (const game of DOOM_ENGINE_GAMES) {
    test(`${game.id} played on a desktop with the keyboard (M43)`, async ({
      browser,
    }) => {
      test.setTimeout(5 * 60_000);
      const user = await knownSignedInUser(browser, ADMIN_NICK, ADMIN_PW);

      try {
        await user.chat.openArcadeFolder();
        await user.chat.openCategoryOf(
          user.chat.arcadeFolderWindow,
          `arcade-game-${game.id}`,
        );
        await user.page
          .getByTestId("desktop-launcher-window-arcade-fps")
          .getByTestId(`arcade-game-${game.id}`)
          .click();
        await user.page.getByTestId(`solo-game-start-${game.id}`).click();
        const popupPromise = user.page.waitForEvent("popup");
        await user.page.getByTestId("open-tab-confirm-open").click();
        const tab = await popupPromise;
        // The engine says "Delayed pointer lock requested." when a game of the
        // player's starts — never for the title's demo, whose picture moves
        // just the same.
        const started = tab.waitForEvent("console", {
          predicate: (m) => m.text().includes("Delayed pointer lock requested"),
          timeout: 120_000,
        });
        await tab.waitForLoadState("domcontentloaded");
        expect(new URL(tab.url()).host).toBe("static.retrohexchat.app");

        // The canvas shows once the game's data is in: Freedoom's 10 MB
        // (gzipped) come from Helsinki, slowly from far away.
        const canvas = tab.locator("#canvas");
        await expect(canvas).toBeVisible({ timeout: 150_000 });
        await expect(tab.getByText(/Downloading/)).toHaveCount(0, {
          timeout: 150_000,
        });
        // The engine ignores input while it sets up.
        await tab.waitForTimeout(4000);
        await shot(tab, `${game.id}-title`);

        for (const key of game.menu) {
          await hold(tab, key, 150);
          await tab.waitForTimeout(500);
        }
        await started;
        await tab.waitForTimeout(1500);
        await shot(tab, `${game.id}-in-level`);

        // W walks forward (the up arrow only moves through the menus), and
        // walking changes the picture; so does turning.
        let before = await canvasPicture(canvas);
        await hold(tab, "w", 1200);
        expect((await canvasPicture(canvas)).equals(before)).toBe(false);
        before = await canvasPicture(canvas);
        await hold(tab, "ArrowLeft", 600);
        expect((await canvasPicture(canvas)).equals(before)).toBe(false);
        await hold(tab, "Control", 250);
        await tab.waitForTimeout(400);
        await shot(tab, `${game.id}-played`);

        await tab.close();
        await user.page.bringToFront();
        await user.page.getByTestId("solo-session-end").click();
        await expect(user.chat.arcadeWindow).toHaveCount(0);
      } finally {
        await user.ctx.close();
      }
    });
  }

  test("LibreQuake played on a desktop with the keyboard (M44)", async ({
    browser,
  }) => {
    // FTEQW fetches LibreQuake's ~110 MB (gzipped) before it starts: minutes
    // from far from Helsinki.
    test.setTimeout(15 * 60_000);
    const user = await knownSignedInUser(browser, ADMIN_NICK, ADMIN_PW);

    try {
      await user.chat.openArcadeFolder();
      await user.chat.openCategoryOf(
        user.chat.arcadeFolderWindow,
        "arcade-game-librequake",
      );
      await user.page
        .getByTestId("desktop-launcher-window-arcade-fps")
        .getByTestId("arcade-game-librequake")
        .click();
      await user.page.getByTestId("solo-game-start-librequake").click();
      const popupPromise = user.page.waitForEvent("popup");
      await user.page.getByTestId("open-tab-confirm-open").click();
      const tab = await popupPromise;
      // "LibreQuake Initialized" only once its own paks are in: with a pak cut
      // short, FTE starts plain Quake and says "Quake Initialized".
      const loaded = tab.waitForEvent("console", {
        predicate: (m) => m.text().includes("LibreQuake Initialized"),
        timeout: 12 * 60_000,
      });
      // A game of the player's own: the title shows only the menu.
      const started = tab.waitForEvent("console", {
        predicate: (m) => m.text().includes("joined the server"),
        timeout: 13 * 60_000,
      });
      await tab.waitForLoadState("domcontentloaded");
      expect(new URL(tab.url()).host).toBe("static.retrohexchat.app");

      await loaded;
      const canvas = tab.locator("#canvas");
      await expect(canvas).toBeVisible();
      await tab.waitForTimeout(3000);
      await shot(tab, "librequake-title");

      // The title opens on the main menu: Enter picks Solo, then New Game.
      for (const key of ["Enter", "Enter"]) {
        await hold(tab, key, 150);
        await tab.waitForTimeout(500);
      }
      await started;
      await tab.waitForTimeout(1500);
      await shot(tab, "librequake-in-level");

      let before = await canvasPicture(canvas);
      await hold(tab, "w", 1200);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      before = await canvasPicture(canvas);
      await hold(tab, "ArrowLeft", 600);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await hold(tab, "Control", 250);
      await tab.waitForTimeout(400);
      await shot(tab, "librequake-played");

      await tab.close();
      await user.page.bringToFront();
      await user.page.getByTestId("solo-session-end").click();
      await expect(user.chat.arcadeWindow).toHaveCount(0);
    } finally {
      await user.ctx.close();
    }
  });

  test("Wolfenstein 3D played on a desktop with the keyboard (M45)", async ({
    browser,
  }) => {
    test.setTimeout(6 * 60_000);
    const user = await knownSignedInUser(browser, ADMIN_NICK, ADMIN_PW);

    try {
      await user.chat.openArcadeFolder();
      await user.chat.openCategoryOf(
        user.chat.arcadeFolderWindow,
        "arcade-game-wolfenstein_3d",
      );
      await user.page
        .getByTestId("desktop-launcher-window-arcade-fps")
        .getByTestId("arcade-game-wolfenstein_3d")
        .click();
      await user.page.getByTestId("solo-game-start-wolfenstein_3d").click();
      const popupPromise = user.page.waitForEvent("popup");
      await user.page.getByTestId("open-tab-confirm-open").click();
      const tab = await popupPromise;
      // ECWolf names each data file it loads: the shareware episode's own.
      const loaded = tab.waitForEvent("console", {
        predicate: (m) => m.text().includes("VSWAP.WL1"),
        timeout: 3 * 60_000,
      });
      const looping = tab.waitForEvent("console", {
        predicate: (m) => m.text().includes("DemoLoop: Starting"),
        timeout: 3 * 60_000,
      });
      // A game of the player's own: the demo loop never says it.
      const started = tab.waitForEvent("console", {
        predicate: (m) => m.text().includes("MAP01"),
        timeout: 4 * 60_000,
      });
      await tab.waitForLoadState("domcontentloaded");
      expect(new URL(tab.url()).host).toBe("static.retrohexchat.app");

      await loaded;
      await looping;
      const canvas = tab.locator("#canvas");
      await expect(canvas).toBeVisible();
      // The PC-13 card, then the title: Esc on the card only skips it.
      await pastRatingCard(tab);
      await shot(tab, "wolfenstein-title");

      // Esc opens the menu over the title; Enter picks New Game, the first
      // episode and the default skill.
      for (const key of ["Escape", "Enter", "Enter", "Enter"]) {
        await hold(tab, key, 150);
        await tab.waitForTimeout(600);
      }
      await started;
      await tab.waitForTimeout(2500);
      await shot(tab, "wolfenstein-in-level");

      let before = await canvasPicture(canvas);
      await hold(tab, "ArrowUp", 1000);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      before = await canvasPicture(canvas);
      await hold(tab, "ArrowLeft", 500);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await hold(tab, "Control", 250);
      await tab.waitForTimeout(400);
      await shot(tab, "wolfenstein-played");

      await tab.close();
      await user.page.bringToFront();
      await user.page.getByTestId("solo-session-end").click();
      await expect(user.chat.arcadeWindow).toHaveCount(0);
    } finally {
      await user.ctx.close();
    }
  });

  test("Quake shareware played on a desktop with the keyboard (M46)", async ({
    browser,
  }) => {
    test.setTimeout(8 * 60_000);
    const user = await knownSignedInUser(browser, ADMIN_NICK, ADMIN_PW);

    try {
      await user.chat.openArcadeFolder();
      await user.chat.openCategoryOf(
        user.chat.arcadeFolderWindow,
        "arcade-game-quake_shareware",
      );
      await user.page
        .getByTestId("desktop-launcher-window-arcade-fps")
        .getByTestId("arcade-game-quake_shareware")
        .click();
      await user.page.getByTestId("solo-game-start-quake_shareware").click();
      const popupPromise = user.page.waitForEvent("popup");
      await user.page.getByTestId("open-tab-confirm-open").click();
      const tab = await popupPromise;
      // The shareware pak, whole: id's 1.06 release holds 339 files.
      const loaded = tab.waitForEvent("console", {
        predicate: (m) => m.text().includes("pak0.pak (339 files)"),
        timeout: 5 * 60_000,
      });
      // A game of the player's own: the title's demo never says it.
      const started = tab.waitForEvent("console", {
        predicate: (m) => m.text().includes("entered the game"),
        timeout: 6 * 60_000,
      });
      await tab.waitForLoadState("domcontentloaded");
      expect(new URL(tab.url()).host).toBe("static.retrohexchat.app");

      await loaded;
      const canvas = tab.locator("#canvas");
      await expect(canvas).toBeVisible();
      await tab.waitForTimeout(4000);
      await shot(tab, "quake-title");

      // Esc opens the main menu over the demo; Enter picks Single Player,
      // then New Game, into the start hall.
      for (const key of ["Escape", "Enter", "Enter", "Enter"]) {
        await hold(tab, key, 150);
        await tab.waitForTimeout(600);
      }
      await started;
      await tab.waitForTimeout(2000);
      await shot(tab, "quake-in-level");

      let before = await canvasPicture(canvas);
      await hold(tab, "w", 1000);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      before = await canvasPicture(canvas);
      await hold(tab, "ArrowLeft", 500);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await hold(tab, "Control", 250);
      await tab.waitForTimeout(400);
      await shot(tab, "quake-played");

      await tab.close();
      await user.page.bringToFront();
      await user.page.getByTestId("solo-session-end").click();
      await expect(user.chat.arcadeWindow).toHaveCount(0);
    } finally {
      await user.ctx.close();
    }
  });

  test("The Quake II demo played on a desktop with the keyboard (M47)", async ({
    browser,
  }) => {
    test.setTimeout(8 * 60_000);
    const user = await knownSignedInUser(browser, ADMIN_NICK, ADMIN_PW);

    try {
      await user.chat.openArcadeFolder();
      await user.chat.openCategoryOf(
        user.chat.arcadeFolderWindow,
        "arcade-game-quake2_shareware",
      );
      await user.page
        .getByTestId("desktop-launcher-window-arcade-fps")
        .getByTestId("arcade-game-quake2_shareware")
        .click();
      await user.page.getByTestId("solo-game-start-quake2_shareware").click();
      const popupPromise = user.page.waitForEvent("popup");
      await user.page.getByTestId("open-tab-confirm-open").click();
      const tab = await popupPromise;
      // The demo's pak, whole: id's 3.14 demo holds 1106 files.
      const loaded = tab.waitForEvent("console", {
        predicate: (m) => m.text().includes("pak0.pak' (1106 files)"),
        timeout: 5 * 60_000,
      });
      // A game of the player's own: the title's demo never changes map.
      const started = tab.waitForEvent("console", {
        predicate: (m) => m.text().includes("Changing map"),
        timeout: 6 * 60_000,
      });
      await tab.waitForLoadState("domcontentloaded");
      expect(new URL(tab.url()).host).toBe("static.retrohexchat.app");

      await loaded;
      const canvas = tab.locator("#canvas");
      await expect(canvas).toBeVisible();
      await tab.waitForTimeout(4000);
      await shot(tab, "quake2-title");

      // Esc opens the main menu over the demo; Enter picks Game, then Easy,
      // into Outer Base.
      for (const key of ["Escape", "Enter", "Enter"]) {
        await hold(tab, key, 150);
        await tab.waitForTimeout(600);
      }
      await started;
      await tab.waitForTimeout(2000);
      await shot(tab, "quake2-in-level");

      let before = await canvasPicture(canvas);
      await hold(tab, "w", 1000);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      before = await canvasPicture(canvas);
      await hold(tab, "ArrowLeft", 500);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await hold(tab, "Control", 250);
      await tab.waitForTimeout(400);
      await shot(tab, "quake2-played");

      await tab.close();
      await user.page.bringToFront();
      await user.page.getByTestId("solo-session-end").click();
      await expect(user.chat.arcadeWindow).toHaveCount(0);
    } finally {
      await user.ctx.close();
    }
  });

  test("Beneath a Steel Sky played on a desktop with the mouse (M48)", async ({
    browser,
  }) => {
    // ScummVM fetches the CD's 72 MB SKY.DSK before the game starts: minutes
    // from far from Helsinki.
    test.setTimeout(15 * 60_000);
    const user = await knownSignedInUser(browser, ADMIN_NICK, ADMIN_PW);

    try {
      await user.chat.openArcadeFolder();
      await user.chat.openCategoryOf(
        user.chat.arcadeFolderWindow,
        "arcade-game-scummvm_bass",
      );
      await user.page
        .getByTestId("desktop-launcher-window-arcade-adventure")
        .getByTestId("arcade-game-scummvm_bass")
        .click();
      await user.page.getByTestId("solo-game-start-scummvm_bass").click();
      const popupPromise = user.page.waitForEvent("popup");
      await user.page.getByTestId("open-tab-confirm-open").click();
      const tab = await popupPromise;
      // The sky engine names the data it read: the whole CD index and disk.
      const loaded = tab.waitForEvent("console", {
        predicate: (m) => m.text().includes("Found BASS version"),
        timeout: 12 * 60_000,
      });
      await tab.waitForLoadState("domcontentloaded");
      expect(new URL(tab.url()).host).toBe("static.retrohexchat.app");

      await loaded;
      const canvas = tab.locator("#canvas");
      await expect(canvas).toBeVisible();
      await tab.waitForTimeout(3000);
      await shot(tab, "bass-intro");

      // Esc skips the comic-book introduction into the first scene.
      await hold(tab, "Escape", 150);
      await tab.waitForTimeout(12_000);
      await shot(tab, "bass-gantry");

      // A left click on the gantry walks Foster there.
      const box = (await canvas.boundingBox())!;
      const before = await canvasPicture(canvas);
      await tab.mouse.click(box.x + box.width * 0.3, box.y + box.height * 0.47);
      await tab.waitForTimeout(3000);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      // A right click uses what is under the pointer.
      await tab.mouse.click(box.x + box.width * 0.6, box.y + box.height * 0.3, {
        button: "right",
      });
      await tab.waitForTimeout(1500);
      await shot(tab, "bass-played");

      await tab.close();
      await user.page.bringToFront();
      await user.page.getByTestId("solo-session-end").click();
      await expect(user.chat.arcadeWindow).toHaveCount(0);
    } finally {
      await user.ctx.close();
    }
  });

  test("Drascula played on a desktop with the mouse (M49)", async ({
    browser,
  }) => {
    // ScummVM fetches the 33 MB packet.001 before the game starts.
    test.setTimeout(15 * 60_000);
    const user = await knownSignedInUser(browser, ADMIN_NICK, ADMIN_PW);

    try {
      await user.chat.openArcadeFolder();
      await user.chat.openCategoryOf(
        user.chat.arcadeFolderWindow,
        "arcade-game-scummvm_drascula",
      );
      await user.page
        .getByTestId("desktop-launcher-window-arcade-adventure")
        .getByTestId("arcade-game-scummvm_drascula")
        .click();
      await user.page.getByTestId("solo-game-start-scummvm_drascula").click();
      const popupPromise = user.page.waitForEvent("popup");
      await user.page.getByTestId("open-tab-confirm-open").click();
      const tab = await popupPromise;
      const running = tab.waitForEvent("console", {
        predicate: (m) => m.text().includes("Running Drascula"),
        timeout: 12 * 60_000,
      });
      await tab.waitForLoadState("domcontentloaded");
      expect(new URL(tab.url()).host).toBe("static.retrohexchat.app");

      await running;
      const canvas = tab.locator("#canvas");
      await expect(canvas).toBeVisible();
      await tab.waitForTimeout(20_000);
      await shot(tab, "drascula-intro");

      // Esc skips the long introduction into the tavern, where play begins.
      // The introduction looks for it only between its scenes: 8 s in, a
      // press was lost; 20 s in, it is taken.
      await hold(tab, "Escape", 150);
      await expect.poll(() => inTavern(tab), { timeout: 15_000 }).toBe(true);
      await shot(tab, "drascula-tavern");

      // The picture is 4:3 in the middle of the canvas.
      const box = (await canvas.boundingBox())!;
      const at = (fx: number, fy: number) => ({
        x: box.x + box.width * (0.125 + 0.75 * fx),
        y: box.y + box.height * fy,
      });
      // Drascula reads a button while it is down: an instant click is lost.
      const press = async (
        p: { x: number; y: number },
        button: "left" | "right",
      ) => {
        await tab.mouse.move(p.x, p.y);
        await tab.mouse.down({ button });
        await tab.waitForTimeout(200);
        await tab.mouse.up({ button });
      };
      // A right click opens the verbs and the inventory; another closes them
      // with no verb chosen, the pointer an arrow again.
      await press(at(0.5, 0.72), "right");
      await tab.waitForTimeout(1500);
      await shot(tab, "drascula-inventory");
      await press(at(0.5, 0.72), "right");
      await tab.waitForTimeout(1500);
      // A left click on the floor walks John Hacker there.
      await press(at(0.5, 0.72), "left");
      await tab.waitForTimeout(3500);
      await shot(tab, "drascula-walked");

      // Esc in play asks to press it again to exit; any other key stays.
      const calm = await promptRed(tab);
      await hold(tab, "Escape", 150);
      await tab.waitForTimeout(1500);
      expect(await promptRed(tab)).toBeGreaterThan(calm + 200);
      await shot(tab, "drascula-quit-prompt");
      await hold(tab, "n", 150);
      await tab.waitForTimeout(1500);
      expect(await promptRed(tab)).toBeLessThan(calm + 200);
      await shot(tab, "drascula-stayed");

      await tab.close();
      await user.page.bringToFront();
      await user.page.getByTestId("solo-session-end").click();
      await expect(user.chat.arcadeWindow).toHaveCount(0);
    } finally {
      await user.ctx.close();
    }
  });

  test("Dreamweb played on a desktop with the mouse (M50)", async ({
    browser,
  }) => {
    test.setTimeout(20 * 60_000);
    const user = await knownSignedInUser(browser, ADMIN_NICK, ADMIN_PW);

    try {
      await user.chat.openArcadeFolder();
      await user.chat.openCategoryOf(
        user.chat.arcadeFolderWindow,
        "arcade-game-scummvm_dreamweb",
      );
      await user.page
        .getByTestId("desktop-launcher-window-arcade-adventure")
        .getByTestId("arcade-game-scummvm_dreamweb")
        .click();
      await user.page.getByTestId("solo-game-start-scummvm_dreamweb").click();
      const popupPromise = user.page.waitForEvent("popup");
      await user.page.getByTestId("open-tab-confirm-open").click();
      const tab = await popupPromise;
      const running = tab.waitForEvent("console", {
        predicate: (m) => m.text().includes("Running DreamWeb"),
        timeout: 15 * 60_000,
      });
      await tab.waitForLoadState("domcontentloaded");
      expect(new URL(tab.url()).host).toBe("static.retrohexchat.app");
      await running;
      const canvas = tab.locator("#canvas");
      await expect(canvas).toBeVisible();
      await tab.waitForTimeout(6000);
      await shot(tab, "dreamweb-intro");

      // Esc skips the introduction a part at a time, into Eden's bedroom.
      await expect
        .poll(
          async () => {
            if (await inPlay(tab)) return true;
            await hold(tab, "Escape", 150);
            await tab.waitForTimeout(6000);
            return inPlay(tab);
          },
          { timeout: 3 * 60_000, intervals: [0] },
        )
        .toBe(true);
      await shot(tab, "dreamweb-bedroom");

      const box = (await canvas.boundingBox())!;
      const at = (fx: number, fy: number) => ({
        x: box.x + box.width * (0.125 + 0.75 * fx),
        y: box.y + box.height * fy,
      });
      const press = async (p: { x: number; y: number }) => {
        await tab.mouse.move(p.x, p.y);
        await tab.mouse.down();
        await tab.waitForTimeout(200);
        await tab.mouse.up();
      };
      // A click on the jeans by the bed: the box at the bottom left names
      // them and what the click does.
      let before = await canvasPicture(canvas);
      await press(at(0.62, 0.75));
      await tab.waitForTimeout(2500);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await shot(tab, "dreamweb-jeans");
      await press(at(0.55, 0.4));
      await tab.waitForTimeout(2500);
      await shot(tab, "dreamweb-bed");

      // The disk icon at the top right: its options, then Save, then
      // ScummVM's save list, whose new save takes a typed name.
      await press(at(0.873, 0.164));
      await tab.waitForTimeout(2000);
      await press(at(0.6875, 0.472));
      await tab.waitForTimeout(2000);
      await press(at(0.323, 0.417));
      await tab.waitForTimeout(2500);
      await shot(tab, "dreamweb-save-list");
      await tab.mouse.click(
        box.x + box.width * 0.084,
        box.y + box.height * 0.154,
      );
      await tab.waitForTimeout(1500);
      before = await canvasPicture(canvas);
      await tab.keyboard.type("ryan", { delay: 150 });
      await tab.waitForTimeout(1000);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await shot(tab, "dreamweb-save-named");

      await tab.close();
      await user.page.bringToFront();
      await user.page.getByTestId("solo-session-end").click();
      await expect(user.chat.arcadeWindow).toHaveCount(0);
    } finally {
      await user.ctx.close();
    }
  });

  test("Flight of the Amazon Queen played on a desktop with the mouse (M51)", async ({
    browser,
  }) => {
    test.setTimeout(20 * 60_000);
    const user = await knownSignedInUser(browser, ADMIN_NICK, ADMIN_PW);

    try {
      await user.chat.openArcadeFolder();
      await user.chat.openCategoryOf(
        user.chat.arcadeFolderWindow,
        "arcade-game-scummvm_fotaq",
      );
      await user.page
        .getByTestId("desktop-launcher-window-arcade-adventure")
        .getByTestId("arcade-game-scummvm_fotaq")
        .click();
      await user.page.getByTestId("solo-game-start-scummvm_fotaq").click();
      const popupPromise = user.page.waitForEvent("popup");
      await user.page.getByTestId("open-tab-confirm-open").click();
      const tab = await popupPromise;
      const running = tab.waitForEvent("console", {
        predicate: (m) =>
          m.text().includes("Running Flight of the Amazon Queen"),
        timeout: 15 * 60_000,
      });
      const silent = tab.waitForEvent("console", {
        predicate: (m) => m.text().includes("MP3 support not compiled in"),
        timeout: 60 * 60_000,
      });
      await tab.waitForLoadState("domcontentloaded");
      expect(new URL(tab.url()).host).toBe("static.retrohexchat.app");
      await running;
      const canvas = tab.locator("#canvas");
      await expect(canvas).toBeVisible();
      await tab.waitForTimeout(5000);
      await shot(tab, "fotaq-title");

      // Esc skips the introduction a scene at a time, into Joe's hotel room.
      await expect
        .poll(
          async () => {
            if (await fotaqInPlay(tab)) return true;
            await hold(tab, "Escape", 150);
            await tab.waitForTimeout(4000);
            return fotaqInPlay(tab);
          },
          { timeout: 3 * 60_000, intervals: [0] },
        )
        .toBe(true);
      await shot(tab, "fotaq-room");
      // Its voices and music decode: the engine has MP3.
      expect(
        await Promise.race([
          silent.then(() => "silent"),
          tab.waitForTimeout(100).then(() => "ok"),
        ]),
      ).toBe("ok");

      const box = (await canvas.boundingBox())!;
      const at = (fx: number, fy: number) => ({
        x: box.x + box.width * (0.125 + 0.75 * fx),
        y: box.y + box.height * fy,
      });
      const press = async (p: { x: number; y: number }) => {
        await tab.mouse.move(p.x, p.y);
        await tab.mouse.down();
        await tab.waitForTimeout(160);
        await tab.mouse.up();
      };
      // A left click walks Joe across the room and back.
      let before = await canvasPicture(canvas);
      await press(at(0.7, 0.72));
      await tab.waitForTimeout(3000);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await shot(tab, "fotaq-walked");
      await press(at(0.3, 0.72));
      await tab.waitForTimeout(3000);
      // Look at, from the panel, then the chest: Joe says what he sees, in
      // words over the picture.
      await press(at(0.31, 0.93));
      await tab.waitForTimeout(800);
      before = await canvasPicture(canvas);
      await press(at(0.55, 0.5));
      await tab.waitForTimeout(3000);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await shot(tab, "fotaq-look-at-chest");

      await tab.close();
      await user.page.bringToFront();
      await user.page.getByTestId("solo-session-end").click();
      await expect(user.chat.arcadeWindow).toHaveCount(0);
    } finally {
      await user.ctx.close();
    }
  });

  test("Lure of the Temptress played on a desktop with the mouse (M52)", async ({
    browser,
  }) => {
    test.setTimeout(20 * 60_000);
    const user = await knownSignedInUser(browser, ADMIN_NICK, ADMIN_PW);

    try {
      await user.chat.openArcadeFolder();
      await user.chat.openCategoryOf(
        user.chat.arcadeFolderWindow,
        "arcade-game-scummvm_lure",
      );
      await user.page
        .getByTestId("desktop-launcher-window-arcade-adventure")
        .getByTestId("arcade-game-scummvm_lure")
        .click();
      await user.page.getByTestId("solo-game-start-scummvm_lure").click();
      const popupPromise = user.page.waitForEvent("popup");
      await user.page.getByTestId("open-tab-confirm-open").click();
      const tab = await popupPromise;
      const running = tab.waitForEvent("console", {
        predicate: (m) => m.text().includes("Running Lure of the Temptress"),
        timeout: 15 * 60_000,
      });
      await tab.waitForLoadState("domcontentloaded");
      expect(new URL(tab.url()).host).toBe("static.retrohexchat.app");
      await running;
      const canvas = tab.locator("#canvas");
      await expect(canvas).toBeVisible();
      await tab.waitForTimeout(5000);
      await shot(tab, "lure-title");

      // Esc skips the introduction (one pressed in a fade is lost), into
      // Diermot's cell; one pressed in the cell asks to quit, N stays.
      await expect
        .poll(
          async () => {
            if (await inCell(tab)) return true;
            await hold(tab, "Escape", 150);
            await tab.waitForTimeout(3000);
            await hold(tab, "n", 150);
            await tab.waitForTimeout(1000);
            return inCell(tab);
          },
          { timeout: 3 * 60_000, intervals: [0] },
        )
        .toBe(true);
      await shot(tab, "lure-cell");

      const r = await pictureBox(tab);
      const at = (fx: number, fy: number) => ({
        x: r.x + r.width * fx,
        y: r.y + r.height * fy,
      });
      const press = async (
        p: { x: number; y: number },
        button: "left" | "right" = "left",
      ) => {
        await tab.mouse.move(p.x, p.y);
        await tab.mouse.down({ button });
        await tab.waitForTimeout(160);
        await tab.mouse.up({ button });
      };
      // A right click on the floor: Look and Status. The down arrow lights
      // Status, a left click picks it: the cell's name and what Diermot
      // carries, in a box over the picture.
      await press(at(0.5, 0.85), "right");
      await expect.poll(() => actionsOpen(tab)).toBe(true);
      await shot(tab, "lure-actions");
      await hold(tab, "ArrowDown", 150);
      await tab.waitForTimeout(600);
      let before = await canvasPicture(canvas);
      await tab.mouse.down();
      await tab.waitForTimeout(160);
      await tab.mouse.up();
      await expect.poll(() => actionsOpen(tab)).toBe(false);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await shot(tab, "lure-status");
      await press(at(0.5, 0.5));
      await tab.waitForTimeout(800);

      // A left click walks Diermot to the torch.
      before = await canvasPicture(canvas);
      await press(at(0.62, 0.8));
      await tab.waitForTimeout(3000);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await shot(tab, "lure-walked");

      // Esc asks whether to quit; N stays in the cell.
      before = await canvasPicture(canvas);
      await hold(tab, "Escape", 150);
      await tab.waitForTimeout(1200);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await shot(tab, "lure-quit-prompt");
      await hold(tab, "n", 150);
      await tab.waitForTimeout(1200);
      expect(await inCell(tab)).toBe(true);

      await tab.close();
      await user.page.bringToFront();
      await user.page.getByTestId("solo-session-end").click();
      await expect(user.chat.arcadeWindow).toHaveCount(0);
    } finally {
      await user.ctx.close();
    }
  });

  test("Soltys played on a desktop with the mouse (M53)", async ({
    browser,
  }) => {
    test.setTimeout(20 * 60_000);
    const user = await knownSignedInUser(browser, ADMIN_NICK, ADMIN_PW);

    try {
      await user.chat.openArcadeFolder();
      await user.chat.openCategoryOf(
        user.chat.arcadeFolderWindow,
        "arcade-game-scummvm_soltys",
      );
      await user.page
        .getByTestId("desktop-launcher-window-arcade-adventure")
        .getByTestId("arcade-game-scummvm_soltys")
        .click();
      await user.page.getByTestId("solo-game-start-scummvm_soltys").click();
      const popupPromise = user.page.waitForEvent("popup");
      await user.page.getByTestId("open-tab-confirm-open").click();
      const tab = await popupPromise;
      const running = tab.waitForEvent("console", {
        predicate: (m) => m.text().includes("Running Sołtys"),
        timeout: 15 * 60_000,
      });
      await tab.waitForLoadState("domcontentloaded");
      expect(new URL(tab.url()).host).toBe("static.retrohexchat.app");
      await running;
      const canvas = tab.locator("#canvas");
      await expect(canvas).toBeVisible();
      await tab.waitForTimeout(5000);
      await shot(tab, "soltys-credits");

      // Esc skips the opening credits, a screen at a time, into the yard.
      await expect
        .poll(
          async () => {
            if (await soltysInPlay(tab)) return true;
            await hold(tab, "Escape", 150);
            await tab.waitForTimeout(3000);
            return soltysInPlay(tab);
          },
          { timeout: 3 * 60_000, intervals: [0] },
        )
        .toBe(true);
      // A voice from the house sends the chief off before he takes orders.
      await tab.waitForTimeout(7000);
      await shot(tab, "soltys-yard");

      const r = await pictureBox(tab);
      const at = (fx: number, fy: number) => ({
        x: r.x + r.width * fx,
        y: r.y + r.height * fy,
      });
      const press = async (
        p: { x: number; y: number },
        button: "left" | "right" = "left",
      ) => {
        await tab.mouse.move(p.x, p.y);
        await tab.mouse.down({ button });
        await tab.waitForTimeout(160);
        await tab.mouse.up({ button });
      };
      // The panel's line names the shed's door under the pointer: its words
      // darken the line, blank over the sky.
      const nameLine = async () =>
        (await pictureMeans(tab, [[0.55, 0.825, 0.4, 0.04]]))[0];
      await tab.mouse.move(at(0.6, 0.1).x, at(0.6, 0.1).y);
      await tab.waitForTimeout(600);
      const blank = await nameLine();
      await tab.mouse.move(at(0.36, 0.4).x, at(0.36, 0.4).y);
      await tab.waitForTimeout(600);
      const named = await nameLine();
      expect(named[0] + named[1] + named[2]).toBeLessThan(
        blank[0] + blank[1] + blank[2] - 6,
      );
      await shot(tab, "soltys-names-the-door");
      // A left click walks the chief to it, once the voice from the house
      // has had its say (Esc closes the line); a right click opens it.
      expect(await chiefAtStart(tab)).toBe(true);
      await expect
        .poll(
          async () => {
            await hold(tab, "Escape", 150);
            await tab.waitForTimeout(1000);
            await press(at(0.36, 0.4));
            await tab.waitForTimeout(3000);
            return chiefAtStart(tab);
          },
          { timeout: 60_000, intervals: [0] },
        )
        .toBe(false);
      await shot(tab, "soltys-walked");
      await press(at(0.36, 0.4), "right");
      await expect.poll(() => shedOpen(tab), { timeout: 10_000 }).toBe(true);
      await shot(tab, "soltys-shed-open");
      expect(await soltysInPlay(tab)).toBe(true);

      await tab.close();
      await user.page.bringToFront();
      await user.page.getByTestId("solo-session-end").click();
      await expect(user.chat.arcadeWindow).toHaveCount(0);
    } finally {
      await user.ctx.close();
    }
  });

  test("Play on a game's public page opens the Arcade on that game (M40)", async ({
    browser,
  }) => {
    const user = await knownSignedInUser(browser, ADMIN_NICK, ADMIN_PW);

    try {
      // A member reads the game's page on the same desktop; Play is a patch
      // to the desktop's own address, which opens the Arcade on the game.
      await user.page.goto("/games/freedoom1");
      await expect(user.page.locator("#game-heading")).toHaveText(
        "Freedoom: Phase 1",
      );
      await user.page.getByTestId("game-play").click();

      await expect(user.chat.arcadeWindow).toBeVisible();
      await expect(
        user.page.getByTestId("solo-game-start-freedoom1"),
      ).toBeVisible();
      // In front of the chat the patch brought forward, not behind it.
      const box = await user.chat.arcadeWindow.boundingBox();
      expect(box).not.toBeNull();
      const onTop = await user.page.evaluate(
        ([x, y]) =>
          Boolean(
            document
              .elementFromPoint(x, y)
              ?.closest('[data-testid="arcade-games-window"]'),
          ),
        [box!.x + box!.width / 2, box!.y + box!.height / 2],
      );
      expect(onTop).toBe(true);
      await shot(user.page, "arcade-opened-from-game-page");
    } finally {
      await user.ctx.close();
    }
  });

  test("a visitor browses the Arcade, and a game asks for an account (M40)", async ({
    page,
  }) => {
    await page.goto("/chat");
    const chat = new ChatPage(page);

    // The folders are a catalogue: open to anyone, nothing asked.
    await chat.openArcadeFolder();
    await expect(
      page.locator('[data-testid="document-window-connect"]'),
    ).toHaveCount(0);

    // Picking a game is what needs a nickname that keeps scores.
    await chat.openArcadeGame("hacx");
    await expect(
      page.locator('[data-testid="document-window-connect"]'),
    ).toBeVisible();
    await expect(page).toHaveURL(
      /\/connect\?(?=.*signup=games)(?=.*return_to=%2F%3Farcade%3Dhacx)/,
    );
    await shot(page, "visitor-arcade-asks-to-sign-in");
  });
});
