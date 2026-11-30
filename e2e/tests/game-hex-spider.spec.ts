/**
 * @section N - P2P, File, Call, Game
 * @flow N83 [done] Hex Spider on the desktop: opened from the Retro Games folder, played with the mouse (a click on the stock deals a row), ended with End from the menu and written down
 * @flow N84 [done] Hex Spider on a phone: the table stands up with the mini cards, fits the screen, and a tap on the stock deals a row
 * @flow N136 [done] A one-suit game won suit by suit by its computer player through the canvas's taps and drags, on a deal the page names: rows dealt from the deck, each whole suit going to its place, the eighth ending the game with the cascade; the result's points are a personal best, Scoreboard posts that card in #hex-spider, and the home's ranking puts it above the friends' best games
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

// The stock's next deal, at the bottom right, on either table: lying down
// (720×540, full cards) on a desktop, standing up (464×760, minis) on a
// phone held upright.
const STOCK_LANDSCAPE = { x: 13 + 9 * 70 + 20, y: 540 - 8 - 88 + 20 };
const STOCK = { x: 3 + 9 * 46 + 20, y: 760 - 8 - 62 + 20 };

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
  // The deal flies out, 54 cards, for about three seconds.
  await game.waitForTimeout(3500);
  return game.getByTestId("retro-game-canvas-hex_spider").locator("canvas");
}

test.describe("Hex Spider", () => {
  test("is played with the mouse and its game written down", async ({
    browser,
  }) => {
    const user = await newSignedInUser(browser, "spidr");
    try {
      const game = await user.chat.openGameFromFolder("hex_spider");
      await waitForView(game);
      const canvas = await startAndWaitForTheDeal(game);
      await shot(canvas, "hex-spider-dealt");

      const before = await pixels(canvas);
      expect(await viewOf(canvas)).toEqual({ width: 720, height: 540 });
      const stock = await pagePoint(canvas, STOCK_LANDSCAPE);
      await game.mouse.click(stock.x, stock.y);
      await game.waitForTimeout(600);
      expect(await pixels(canvas)).not.toBe(before);
      await shot(canvas, "hex-spider-row-dealt");

      // End is in the menu, over the match it holds.

      await game.getByTestId("game-stage-menu-key").click();

      await game.getByTestId("retro-game-end-match").click();
      const result = game.getByTestId("retro-game-result");
      await expect(result.getByTestId("retro-game-ended-early")).toBeVisible();
      await expect(result.getByTestId("retro-game-recorded")).toBeVisible();
      await shot(result, "hex-spider-result");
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
        await connect.enterNickname(uniqueNickname("spph"));
        await connect.registerWithPassword("pass12345");
        await new ChatPage(page).waitUntilConnected();

        await page.goto("/play/hex_spider");
        await waitForView(page);
        const canvas = await startAndWaitForTheDeal(page);
        // The table stands up on a phone held upright, dealt in the mini cards.
        expect(await viewOf(canvas)).toEqual({ width: 464, height: 760 });
        await expect(canvas).toBeInViewport({ ratio: 1 });
        await shot(page, "hex-spider-phone");

        const before = await pixels(canvas);
        const scrolled = await page.evaluate(() => window.scrollY);
        const stock = await pagePoint(canvas, STOCK);
        await page.touchscreen.tap(stock.x, stock.y);
        await page.waitForTimeout(600);
        expect(await pixels(canvas)).not.toBe(before);
        expect(await page.evaluate(() => window.scrollY)).toBe(scrolled);
        await shot(canvas, "hex-spider-phone-tapped");
      } finally {
        await ctx.close();
      }
    });
  });

  // A deal the player wins (found by simulating it over the game's own rules).
  const WINNING_DEAL = 4;

  test("a one-suit game won suit by suit, its record in the channel and the ranking (N136)", async ({
    browser,
  }) => {
    test.setTimeout(15 * 60_000);
    const pixel = await newSignedInUser(browser, "sppix");
    const [rivalA, rivalB] = await Promise.all(
      ["spbyte", "splume"].map((name) => newSignedInUser(browser, name)),
    );
    try {
      await provisionGameChannel(
        rivalA.page.request,
        "hex_spider",
        rivalA.nick,
        { p1: 700, p2: 0 },
      );
      await provisionGameChannel(
        rivalB.page.request,
        "hex_spider",
        rivalB.nick,
        { p1: 900, p2: 0 },
      );
      await autopilot(pixel.ctx, "hard", WINNING_DEAL);
      await pixel.page.goto("/c/hex-spider");
      await pixel.chat.waitUntilConnected();
      await openHome(pixel, "hex-spider");
      const game = await playFromHome(pixel, "hex_spider");
      await game.bringToFront();
      await game.getByTestId("retro-game-start-ai").click();

      type Table = { stock: number[]; foundations: number[][] };
      const table = async () => {
        const seen = await cardTableSeen(game);
        return seen ? (JSON.parse(seen.table) as Table) : null;
      };
      // A row dealt from the deck, then a suit put away, then the game won.
      await expect
        .poll(async () => (await table())?.stock.length ?? 50, {
          timeout: 120_000,
        })
        .toBeLessThan(50);
      await shot(game, "spider-dealt-row");
      await expect
        .poll(async () => (await table())?.foundations.length ?? 0, {
          timeout: 180_000,
        })
        .toBeGreaterThan(0);
      await shot(game, "spider-first-suit");

      const result = game.getByTestId("retro-game-result");
      await expect(result).toBeVisible({ timeout: 8 * 60_000 });
      await expect(result.getByTestId("retro-game-result-title")).toContainText(
        "Game Finished",
      );
      await expect(result.getByTestId("retro-game-ended-early")).toHaveCount(0);
      await expect(
        result.getByTestId("retro-game-personal-best"),
      ).toBeVisible();
      const points = Number(
        (await result.innerText()).match(/(\d+) points/)?.[1],
      );
      // 500 to start, a point a move, and 100 for each of the eight suits.
      expect(points).toBeGreaterThan(500);
      await shot(result, "spider-result");

      await pixel.page.bringToFront();
      await pixel.page.goto("/c/hex-spider");
      await pixel.chat.waitUntilConnected();
      const card = pixel.page
        .getByTestId("chat-message-list")
        .locator('[data-testid^="game-result-card-"]')
        .filter({ hasText: `${pixel.nick}: ${points} points` });
      await expect(card).toBeVisible({ timeout: 30_000 });
      await shot(pixel.page, "spider-channel");

      await openHome(pixel, "hex-spider");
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
      await shot(pixel.page, "spider-ranking");
    } finally {
      await closeUsers([pixel, rivalA, rivalB]);
    }
  });
});
