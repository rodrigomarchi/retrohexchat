/**
 * @section M - Admin, Server Operations, Bots
 * @flow M20 [done] The Arcade desktop icon opens a folder per category, a category's window shows its game cards, a card opens the game's sheet, which launches a WASM session through a noopener anchor at its own address, and Back returns to the category
 * @flow M43 [done] DOOM played on a desktop with the keyboard: Play opens the game in its own tab, Esc and Enter go through its menus into a game of the player's own (not the title's demo), W walks, the arrows turn, Ctrl fires, and End session closes the Arcade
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

  test("DOOM played on a desktop with the keyboard (M43)", async ({
    browser,
  }) => {
    test.setTimeout(3 * 60_000);
    const user = await knownSignedInUser(browser, ADMIN_NICK, ADMIN_PW);

    try {
      await user.chat.openArcadeFolder();
      await user.chat.openCategoryOf(
        user.chat.arcadeFolderWindow,
        "arcade-game-doom_shareware",
      );
      await user.page
        .getByTestId("desktop-launcher-window-arcade-fps")
        .getByTestId("arcade-game-doom_shareware")
        .click();
      await user.page.getByTestId("solo-game-start-doom_shareware").click();
      const popupPromise = user.page.waitForEvent("popup");
      await user.page.getByTestId("open-tab-confirm-open").click();
      const doom = await popupPromise;
      await doom.waitForLoadState("domcontentloaded");
      expect(new URL(doom.url()).host).toBe("static.retrohexchat.app");

      const canvas = doom.locator("#canvas");
      await expect(canvas).toBeVisible({ timeout: 60_000 });
      await expect(doom.getByText(/Downloading/)).toHaveCount(0, {
        timeout: 90_000,
      });
      // The engine ignores input while it sets up.
      await doom.waitForTimeout(4000);
      await shot(doom, "doom-title");

      // Esc opens the main menu over the title's demo (Enter alone does not);
      // Enter picks New Game, the episode and the skill. The engine says
      // "Delayed pointer lock requested." when a game of the player's starts —
      // never for the demo, whose picture moves just the same.
      const started = doom.waitForEvent("console", {
        predicate: (m) => m.text().includes("Delayed pointer lock requested"),
        timeout: 15_000,
      });
      await hold(doom, "Escape", 150);
      await doom.waitForTimeout(500);
      for (let i = 0; i < 3; i++) {
        await hold(doom, "Enter", 150);
        await doom.waitForTimeout(500);
      }
      await started;
      await doom.waitForTimeout(1500);
      await shot(doom, "doom-in-level");

      // W walks forward (the up arrow only moves through the menus), and
      // walking changes the picture; so does turning.
      let before = await canvasPicture(canvas);
      await hold(doom, "w", 1200);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      before = await canvasPicture(canvas);
      await hold(doom, "ArrowLeft", 600);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await hold(doom, "Control", 250);
      await doom.waitForTimeout(400);
      await shot(doom, "doom-played");

      await doom.close();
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
