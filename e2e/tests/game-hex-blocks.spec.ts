/**
 * @section N - P2P, File, Call, Game
 * @flow N89 [done] Hex Blocks on the desktop: opened from the Retro Games folder, the count runs out with nothing over the game but the corner key (no pad on a computer), the arrows move the piece and the space bar drops it, ended with End from the menu and written down
 * @flow N139 [done] A Sprint won by its computer player through the keys — each piece turned, slid and dropped where it leaves the well lowest — forty zigzag rows against the clock; the time's points are a personal best, Scoreboard posts that card in #hex-blocks, and the home's ranking puts it above the friends' best Sprints
 * @flow N90 [done] Hex Blocks on a phone: the pad every keyboard game shares stands under the well, none of the well behind it, and fits the screen, a tap on its drop button drops a piece, two fingers hold the cross and a button at once, and the page does not scroll
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import { devices, expect, Locator, Page, test } from "@playwright/test";
import { closeUsers, newSignedInUser } from "../helpers/chatUsers";
import {
  autopilot,
  blocksSeen,
  expectPadUnderGame,
  openHome,
  playFromHome,
  provisionGameChannel,
} from "../helpers/retroGames";
import { e2eBaseURL } from "../helpers/env";
import { shot } from "../helpers/screenshots";
import { waitForView } from "../helpers/liveView";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage, uniqueNickname } from "../pages/ConnectPage";

/** The picture the game draws: its canvas has twice its pixels. */
const viewOf = (canvas: Locator) =>
  canvas.evaluate((c: HTMLCanvasElement) => ({
    width: c.width / 2,
    height: c.height / 2,
  }));

const pixels = (canvas: Locator) =>
  canvas.evaluate((c: HTMLCanvasElement) => c.toDataURL("image/png"));

/** Each step's picture differs from the one before it. */
async function changes(canvas: Locator, act: () => Promise<void>) {
  const before = await pixels(canvas);
  await act();
  await expect.poll(() => pixels(canvas)).not.toBe(before);
}

/** The middle of an element on the page. */
async function centreOf(element: Locator) {
  const box = await element.boundingBox();
  if (!box) throw new Error("the element has no box");
  return { x: box.x + box.width / 2, y: box.y + box.height / 2 };
}

async function startAndWaitForThePiece(game: Page): Promise<Locator> {
  await game.getByTestId("retro-game-start-ai").click();
  await expect(game.getByTestId("game-stage-menu-key")).toBeVisible();
  // The count is three seconds; the server writes down only a match of three
  // seconds or more, so the test plays as long as a person would.
  await game.waitForTimeout(3500);
  return game.getByTestId("retro-game-canvas-hex_blocks").locator("canvas");
}

test.describe("Hex Blocks", () => {
  test("is played with the keyboard, and its game written down", async ({
    browser,
  }) => {
    const user = await newSignedInUser(browser, "blocks");
    try {
      const game = await user.chat.openGameFromFolder("hex_blocks");
      await waitForView(game);
      await expect(game.getByTestId("retro-game-start-ai")).toBeInViewport({
        ratio: 1,
      });
      const canvas = await startAndWaitForThePiece(game);
      expect(await viewOf(canvas)).toEqual({ width: 640, height: 480 });
      // A keyboard plays it on a computer: no pad over the game, only the
      // corner key that opens the menu.
      await expect(game.getByTestId("retro-game-pad")).toBeHidden();
      await expect(game.getByTestId("game-stage-menu-key")).toBeInViewport({
        ratio: 1,
      });
      await shot(game, "hex-blocks-falling");

      await changes(canvas, () => game.keyboard.press("ArrowLeft"));
      await changes(canvas, () => game.keyboard.press("ArrowUp"));
      await changes(canvas, () => game.keyboard.press(" "));
      await changes(canvas, () => game.keyboard.press(" "));
      await shot(canvas, "hex-blocks-dropped");

      // End is in the menu, over the match it holds.

      await game.getByTestId("game-stage-menu-key").click();

      await game.getByTestId("retro-game-end-match").click();
      const result = game.getByTestId("retro-game-result");
      await expect(result.getByTestId("retro-game-ended-early")).toBeVisible();
      await expect(result.getByTestId("retro-game-recorded")).toBeVisible();
      await shot(result, "hex-blocks-result");
    } finally {
      await closeUsers([user]);
    }
  });

  test.describe("on a phone", () => {
    const PIXEL_5 = devices["Pixel 5"];
    test("fits the screen and is played with two fingers on the pad", async ({
      browser,
    }) => {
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
        await connect.enterNickname(uniqueNickname("hbph"));
        await connect.registerWithPassword("pass12345");
        await new ChatPage(page).waitUntilConnected();

        await page.goto("/play/hex_blocks");
        await waitForView(page);
        const canvas = await startAndWaitForThePiece(page);
        // The table stands up on a phone held upright, the pad under it.
        expect(await viewOf(canvas)).toEqual({ width: 400, height: 484 });
        const pad = page.getByTestId("retro-game-pad");
        await expect(canvas).toBeInViewport({ ratio: 1 });
        await expect(pad).toBeInViewport({ ratio: 1 });
        // The bottom of the well, where the pieces land, is never under a thumb.
        await expectPadUnderGame(canvas, pad);
        await shot(page, "hex-blocks-phone");

        const scrolled = await page.evaluate(() => window.scrollY);
        await changes(canvas, () => pad.locator('[data-pad-action=" "]').tap());

        // Two thumbs at once: one holds left on the cross, the other the turn; both sink.
        const left = pad.locator('[data-pad-dir="left"]');
        const turn = pad.locator('[data-pad-action="x"]');
        const [l, t] = [await centreOf(left), await centreOf(turn)];
        const cdp = await ctx.newCDPSession(page);
        await cdp.send("Input.dispatchTouchEvent", {
          type: "touchStart",
          touchPoints: [
            { x: l.x, y: l.y, id: 1 },
            { x: t.x, y: t.y, id: 2 },
          ],
        });
        await expect(left).toHaveAttribute("data-pressed", "");
        await expect(turn).toHaveAttribute("data-pressed", "");
        await shot(page, "hex-blocks-phone-two-fingers");
        await cdp.send("Input.dispatchTouchEvent", {
          type: "touchEnd",
          touchPoints: [],
        });
        await expect(pad.locator("[data-pressed]")).toHaveCount(0);
        expect(await page.evaluate(() => window.scrollY)).toBe(scrolled);
      } finally {
        await ctx.close();
      }
    });
  });

  test("a Sprint won against the clock, its record in the channel and the ranking (N139)", async ({
    browser,
  }) => {
    test.setTimeout(10 * 60_000);
    const pixel = await newSignedInUser(browser, "hbpix");
    const [rivalA, rivalB] = await Promise.all(
      ["hbbyte", "hblume"].map((name) => newSignedInUser(browser, name)),
    );
    try {
      await provisionGameChannel(
        rivalA.page.request,
        "hex_blocks_sprint",
        rivalA.nick,
        { p1: 2_700, p2: 0 },
      );
      await provisionGameChannel(
        rivalB.page.request,
        "hex_blocks_sprint",
        rivalB.nick,
        { p1: 3_300, p2: 0 },
      );
      // A hand as quick as a good player's, on a deal it wins (simulated).
      await autopilot(pixel.ctx, "normal", 2);
      await pixel.page.goto("/c/hex-blocks");
      await pixel.chat.waitUntilConnected();
      await openHome(pixel, "hex-blocks");
      const game = await playFromHome(pixel, "hex_blocks_sprint");
      await game.bringToFront();
      await game.getByTestId("retro-game-start-ai").click();

      // The rows come down as the pieces go in, the clock running.
      await expect
        .poll(async () => (await blocksSeen(game))?.lines ?? 0, {
          timeout: 60_000,
        })
        .toBeGreaterThanOrEqual(10);
      await shot(game, "blocks-sprinting");

      const result = game.getByTestId("retro-game-result");
      await expect(result).toBeVisible({ timeout: 3 * 60_000 });
      const seen = await blocksSeen(game);
      expect(seen?.won).toBe(true);
      expect(seen?.lines).toBeGreaterThanOrEqual(40);
      await expect(result.getByTestId("retro-game-result-title")).toContainText(
        "Game Finished",
      );
      await expect(
        result.getByTestId("retro-game-personal-best"),
      ).toBeVisible();
      const points = Number(
        (await result.innerText()).match(/(\d+) points/)?.[1],
      );
      // Under two minutes: more than either friend's Sprint.
      expect(points).toBeGreaterThan(3_300);
      await shot(result, "blocks-result");

      await pixel.page.bringToFront();
      await pixel.page.goto("/c/hex-blocks");
      await pixel.chat.waitUntilConnected();
      const card = pixel.page
        .getByTestId("chat-message-list")
        .locator('[data-testid^="game-result-card-"]')
        .filter({ hasText: `${pixel.nick}: ${points} points` });
      await expect(card).toBeVisible({ timeout: 30_000 });
      await shot(pixel.page, "blocks-channel");

      await openHome(pixel, "hex-blocks");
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
      await shot(pixel.page, "blocks-ranking");
    } finally {
      await closeUsers([pixel, rivalA, rivalB]);
    }
  });
});
