/**
 * @section N - P2P, File, Call, Game
 * @flow N79 [done] Hex Solitaire on the desktop: opened from the Retro Games folder, played with the mouse (a click on the stock turns a card), ended with End from the menu and written down
 * @flow N80 [done] Hex Solitaire on a phone: the table stands up, fits the screen below the menu's key, and a tap on the stock turns a card
 * @flow N134 [done] Dealt until won, by its computer player through the canvas's taps and drags: a deal with no way on is ended with End — written down as it stood, Ended early — and Play again deals another; a won deal's cards cascade, its points come up as a personal best, Scoreboard posts its card in #hex-solitaire (and none for the deals given up), and the home's ranking puts it above the friends' best games
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import { devices, expect, Locator, Page, test } from "@playwright/test";
import { closeUsers, newSignedInUser } from "../helpers/chatUsers";
import {
  autopilot,
  cardTableSeen,
  openHome,
  playFromHome,
  provisionGameChannel,
} from "../helpers/retroGames";
import { e2eBaseURL } from "../helpers/env";
import { shot } from "../helpers/screenshots";
import { waitForView } from "../helpers/liveView";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage, uniqueNickname } from "../pages/ConnectPage";

// The middle of the stock, on either table: lying down (640×480) on a
// desktop, standing up (464×720) on a phone held upright.
const STOCK = { x: 34, y: 72 };
const STOCK_LANDSCAPE = { x: 80, y: 72 };

/** The picture the game draws: its canvas has twice its pixels. */
const viewOf = (canvas: Locator) =>
  canvas.evaluate((c: HTMLCanvasElement) => ({
    width: c.width / 2,
    height: c.height / 2,
  }));

/** Where a point of the table is on the page, fitted into its canvas and centred. */
async function pagePoint(canvas: Locator, point: { x: number; y: number }) {
  const box = await canvas.boundingBox();
  if (!box) throw new Error("the canvas has no box");
  const view = await viewOf(canvas);
  const scale = Math.min(box.width / view.width, box.height / view.height);
  return {
    x: box.x + (box.width - view.width * scale) / 2 + point.x * scale,
    y: box.y + (box.height - view.height * scale) / 2 + point.y * scale,
  };
}

const pixels = (canvas: Locator) =>
  canvas.evaluate((c: HTMLCanvasElement) => c.toDataURL("image/png"));

async function startAndWaitForTheDeal(game: Page): Promise<Locator> {
  await game.getByTestId("retro-game-start-ai").click();
  await expect(game.getByTestId("game-stage-menu-key")).toBeVisible();
  // The deal flies out for about a second and a half.
  await game.waitForTimeout(2500);
  return game.getByTestId("retro-game-canvas-hex_solitaire").locator("canvas");
}

test.describe("Hex Solitaire", () => {
  test("is played with the mouse and its game written down", async ({
    browser,
  }) => {
    const user = await newSignedInUser(browser, "solit");
    try {
      const game = await user.chat.openGameFromFolder("hex_solitaire");
      await waitForView(game);
      const canvas = await startAndWaitForTheDeal(game);
      await shot(canvas, "hex-solitaire-dealt");

      const before = await pixels(canvas);
      expect(await viewOf(canvas)).toEqual({ width: 640, height: 480 });
      const stock = await pagePoint(canvas, STOCK_LANDSCAPE);
      await game.mouse.click(stock.x, stock.y);
      await game.waitForTimeout(600);
      expect(await pixels(canvas)).not.toBe(before);
      await shot(canvas, "hex-solitaire-stock-turned");

      // End is in the menu, over the match it holds.

      await game.getByTestId("game-stage-menu-key").click();

      await game.getByTestId("retro-game-end-match").click();
      const result = game.getByTestId("retro-game-result");
      await expect(result.getByTestId("retro-game-ended-early")).toBeVisible();
      await expect(result.getByTestId("retro-game-recorded")).toBeVisible();
      await shot(result, "hex-solitaire-result");
    } finally {
      await closeUsers([user]);
    }
  });

  test.describe("on a phone", () => {
    const PIXEL_5 = devices["Pixel 5"];
    test("fits the screen and is played by touch", async ({ browser }) => {
      const ctx = await browser.newContext({
        viewport: PIXEL_5.viewport,
        userAgent: PIXEL_5.userAgent,
        deviceScaleFactor: PIXEL_5.deviceScaleFactor,
        isMobile: PIXEL_5.isMobile,
        hasTouch: PIXEL_5.hasTouch,
        baseURL: e2eBaseURL(),
      });
      try {
        const page = await ctx.newPage();
        const connect = new ConnectPage(page);
        await connect.open();
        await connect.enterNickname(uniqueNickname("solph"));
        await connect.registerWithPassword("pass12345");
        await new ChatPage(page).waitUntilConnected();

        await page.goto("/play/hex_solitaire");
        await waitForView(page);
        const canvas = await startAndWaitForTheDeal(page);
        // The table stands up on a phone held upright, the cards as big as it allows.
        expect(await viewOf(canvas)).toEqual({ width: 464, height: 720 });
        await expect(canvas).toBeInViewport({ ratio: 1 });
        // The menu's key covers nothing of the table: it covered the clock.
        const box = (await canvas.boundingBox())!;
        const scale = Math.min(box.width / 464, box.height / 720);
        const picture = {
          x: box.x + (box.width - 464 * scale) / 2,
          y: box.y + (box.height - 720 * scale) / 2,
          width: 464 * scale,
          height: 720 * scale,
        };
        const key = (await page
          .getByTestId("game-stage-menu-key")
          .boundingBox())!;
        const apart =
          key.y + key.height <= picture.y ||
          key.x >= picture.x + picture.width ||
          key.x + key.width <= picture.x;
        expect(apart).toBe(true);
        await shot(page, "hex-solitaire-phone");

        const before = await pixels(canvas);
        const scrolled = await page.evaluate(() => window.scrollY);
        const stock = await pagePoint(canvas, STOCK);
        await page.touchscreen.tap(stock.x, stock.y);
        await page.waitForTimeout(600);
        expect(await pixels(canvas)).not.toBe(before);
        expect(await page.evaluate(() => window.scrollY)).toBe(scrolled);
        await shot(canvas, "hex-solitaire-phone-tapped");
      } finally {
        await ctx.close();
      }
    });
  });

  test("dealt until won, the win a personal best in the channel and the ranking (N134)", async ({
    browser,
  }) => {
    test.setTimeout(45 * 60_000);
    const pixel = await newSignedInUser(browser, "solpix");
    const [rivalA, rivalB] = await Promise.all(
      ["solbyte", "sollume"].map((name) => newSignedInUser(browser, name)),
    );
    try {
      await provisionGameChannel(
        rivalA.page.request,
        "hex_solitaire",
        rivalA.nick,
        {
          p1: 2_400,
          p2: 0,
        },
      );
      await provisionGameChannel(
        rivalB.page.request,
        "hex_solitaire",
        rivalB.nick,
        {
          p1: 3_100,
          p2: 0,
        },
      );
      await autopilot(pixel.ctx);
      await pixel.page.goto("/c/hex-solitaire");
      await pixel.chat.waitUntilConnected();
      await openHome(pixel, "hex-solitaire");
      const game = await playFromHome(pixel, "hex_solitaire");
      await game.bringToFront();
      const result = game.getByTestId("retro-game-result");

      let won = false;
      let lost = 0;
      for (let deal = 0; deal < 30 && !won; deal++) {
        await game.getByTestId("retro-game-start-ai").click();
        // Until the deal is won, or nothing has moved for eight seconds.
        let last = "";
        let still = 0;
        for (;;) {
          await game.waitForTimeout(1_000);
          const seen = await cardTableSeen(game);
          if (!seen) continue;
          if (seen.won || (await result.isVisible())) {
            won = true;
            break;
          }
          still = seen.phase === 1 && seen.table === last ? still + 1 : 0;
          last = seen.table;
          if (still >= 8) break;
        }
        if (won) break;
        lost++;
        if (lost === 1) await shot(game, "solitaire-stuck");
        await game.getByTestId("game-stage-menu-key").click();
        await game.getByTestId("retro-game-end-match").click();
        await expect(
          result.getByTestId("retro-game-ended-early"),
        ).toBeVisible();
        await expect(result.getByTestId("retro-game-recorded")).toBeVisible();
        await game.getByTestId("retro-game-play-again").click();
        await expect(game.getByTestId("retro-game-start-ai")).toBeVisible();
      }
      expect(won).toBe(true);
      await shot(game, "solitaire-won");

      await expect(result).toBeVisible({ timeout: 60_000 });
      await expect(result.getByTestId("retro-game-result-title")).toContainText(
        "Game Finished",
      );
      await expect(result.getByTestId("retro-game-ended-early")).toHaveCount(0);
      await expect(
        result.getByTestId("retro-game-personal-best"),
      ).toBeVisible();
      await shot(result, "solitaire-result");

      await pixel.page.bringToFront();
      await pixel.page.goto("/c/hex-solitaire");
      await pixel.chat.waitUntilConnected();
      // Scoreboard's card is the win's, with its points; a deal given up is
      // not news.
      const points = (await result.innerText()).match(/(\d+) points/)?.[1];
      const cards = pixel.page
        .getByTestId("chat-message-list")
        .locator('[data-testid^="game-result-card-"]')
        .filter({ hasText: `${pixel.nick}: ` });
      await expect(
        cards.filter({ hasText: `${pixel.nick}: ${points} points` }),
      ).toBeVisible({
        timeout: 30_000,
      });
      await expect(cards.filter({ hasText: "Ended early" })).toHaveCount(0);
      await shot(pixel.page, "solitaire-channel");

      await openHome(pixel, "hex-solitaire");
      await pixel.page.getByTestId("game-home-tab-ranking").click();
      const best = pixel.page.getByTestId("game-community-best");
      await expect(best).toBeVisible();
      const text = await best.innerText();
      const at = text.indexOf(pixel.nick);
      expect(at).toBeGreaterThanOrEqual(0);
      for (const rival of [rivalB, rivalA]) {
        if (text.includes(rival.nick))
          expect(at).toBeLessThan(text.indexOf(rival.nick));
      }
      // The deals given up are among the latest games, as they ended.
      if (lost > 0) {
        await expect(pixel.page.getByTestId("game-home-ranking")).toContainText(
          "Ended early",
        );
      }
      await shot(pixel.page, "solitaire-ranking");
    } finally {
      await closeUsers([pixel, rivalA, rivalB]);
    }
  });
});
