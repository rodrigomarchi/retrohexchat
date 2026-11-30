/**
 * @section N - P2P, File, Call, Game
 * @flow N81 [done] Hex FreeCell on the desktop: opened from the Retro Games folder, played with the mouse (a click on a column's foot moves its card), ended with End from the menu and written down
 * @flow N82 [done] Hex FreeCell on a phone: the table stands up with the mini cards, fits the screen, and a tap moves a card
 * @flow N135 [done] A deal won against the clock by its computer player through the canvas's taps and drags: cards into the free cells and runs between columns, the rest going up by themselves once every column runs down, the cascade; the result's points carry the time bonus and are a personal best, Scoreboard posts that card in #hex-freecell, and the home's ranking puts it above the friends' best games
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

// The foot of the last column as dealt (six cards), on either table: lying
// down (640×480, full cards) on a desktop, standing up (464×760, minis) on a
// phone held upright.
const FOOT_LANDSCAPE = { x: 29 + 7 * 74 + 20, y: 132 + 5 * 18 + 40 };
const FOOT = { x: 14 + 7 * 56 + 20, y: 104 + 5 * 24 + 30 };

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
  // The deal flies out, all 52 cards, for about three seconds.
  await game.waitForTimeout(3500);
  return game.getByTestId("retro-game-canvas-hex_freecell").locator("canvas");
}

test.describe("Hex FreeCell", () => {
  test("is played with the mouse and its game written down", async ({
    browser,
  }) => {
    const user = await newSignedInUser(browser, "frcel");
    try {
      const game = await user.chat.openGameFromFolder("hex_freecell");
      await waitForView(game);
      const canvas = await startAndWaitForTheDeal(game);
      await shot(canvas, "hex-freecell-dealt");

      const before = await pixels(canvas);
      expect(await viewOf(canvas)).toEqual({ width: 640, height: 480 });
      const foot = await pagePoint(canvas, FOOT_LANDSCAPE);
      await game.mouse.click(foot.x, foot.y);
      await game.waitForTimeout(600);
      expect(await pixels(canvas)).not.toBe(before);
      await shot(canvas, "hex-freecell-moved");

      // End is in the menu, over the match it holds.

      await game.getByTestId("game-stage-menu-key").click();

      await game.getByTestId("retro-game-end-match").click();
      const result = game.getByTestId("retro-game-result");
      await expect(result.getByTestId("retro-game-ended-early")).toBeVisible();
      await expect(result.getByTestId("retro-game-recorded")).toBeVisible();
      await shot(result, "hex-freecell-result");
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
        await connect.enterNickname(uniqueNickname("fcph"));
        await connect.registerWithPassword("pass12345");
        await new ChatPage(page).waitUntilConnected();

        await page.goto("/play/hex_freecell");
        await waitForView(page);
        const canvas = await startAndWaitForTheDeal(page);
        // The table stands up on a phone held upright, dealt in the mini cards.
        expect(await viewOf(canvas)).toEqual({ width: 464, height: 760 });
        await expect(canvas).toBeInViewport({ ratio: 1 });
        await shot(page, "hex-freecell-phone");

        const before = await pixels(canvas);
        const scrolled = await page.evaluate(() => window.scrollY);
        const foot = await pagePoint(canvas, FOOT);
        await page.touchscreen.tap(foot.x, foot.y);
        await page.waitForTimeout(600);
        expect(await pixels(canvas)).not.toBe(before);
        expect(await page.evaluate(() => window.scrollY)).toBe(scrolled);
        await shot(canvas, "hex-freecell-phone-tapped");
      } finally {
        await ctx.close();
      }
    });
  });

  test("a deal won against the clock, its record in the channel and the ranking (N135)", async ({
    browser,
  }) => {
    test.setTimeout(12 * 60_000);
    const pixel = await newSignedInUser(browser, "fcpix");
    const [rivalA, rivalB] = await Promise.all(
      ["fcbyte", "fclume"].map((name) => newSignedInUser(browser, name)),
    );
    try {
      await provisionGameChannel(
        rivalA.page.request,
        "hex_freecell",
        rivalA.nick,
        {
          p1: 4_200,
          p2: 0,
        },
      );
      await provisionGameChannel(
        rivalB.page.request,
        "hex_freecell",
        rivalB.nick,
        {
          p1: 5_100,
          p2: 0,
        },
      );
      await autopilot(pixel.ctx);
      await pixel.page.goto("/c/hex-freecell");
      await pixel.chat.waitUntilConnected();
      await openHome(pixel, "hex-freecell");
      const game = await playFromHome(pixel, "hex_freecell");
      await game.bringToFront();
      await game.getByTestId("retro-game-start-ai").click();

      // A card in a free cell, and later the rest going up by themselves.
      const inACell = async () => {
        const seen = await cardTableSeen(game);
        if (!seen) return false;
        const table = JSON.parse(seen.table) as { cells: (number | null)[] };
        return table.cells.some((card) => card !== null);
      };
      await expect
        .poll(inACell, { timeout: 120_000, intervals: [250] })
        .toBe(true);
      await shot(game, "freecell-cell");
      await expect
        .poll(async () => (await cardTableSeen(game))?.phase ?? 0, {
          timeout: 6 * 60_000,
          intervals: [250],
        })
        .toBeGreaterThanOrEqual(2);
      await shot(game, "freecell-finish");

      const result = game.getByTestId("retro-game-result");
      await expect(result).toBeVisible({ timeout: 90_000 });
      await expect(result.getByTestId("retro-game-result-title")).toContainText(
        "Game Finished",
      );
      await expect(
        result.getByTestId("retro-game-personal-best"),
      ).toBeVisible();
      const points = Number(
        (await result.innerText()).match(/(\d+) points/)?.[1],
      );
      // A win's points carry the time bonus: more than its 52 cards are worth.
      expect(points).toBeGreaterThan(52 * 10);
      await shot(result, "freecell-result");

      await pixel.page.bringToFront();
      await pixel.page.goto("/c/hex-freecell");
      await pixel.chat.waitUntilConnected();
      const card = pixel.page
        .getByTestId("chat-message-list")
        .locator('[data-testid^="game-result-card-"]')
        .filter({ hasText: `${pixel.nick}: ${points} points` });
      await expect(card).toBeVisible({ timeout: 30_000 });
      await shot(pixel.page, "freecell-channel");

      await openHome(pixel, "hex-freecell");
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
      await shot(pixel.page, "freecell-ranking");
    } finally {
      await closeUsers([pixel, rivalA, rivalB]);
    }
  });
});
