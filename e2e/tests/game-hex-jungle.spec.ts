/**
 * @section N - P2P, File, Call, Game
 * @flow N133 [done] A whole Hex Jungle expedition, played by its computer player through the explorer's keys: Play on the home's row opens the stage, the explorer finds treasure, goes down into the tunnels, and the run ends on its own — the 32nd treasure or the twenty minutes — with its points on the result, saved and a personal best; Scoreboard posts its card, Personal best, in #hex-jungle, and the home's ranking puts the run above the friends' best runs
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import { expect, Page, test } from "@playwright/test";
import { closeUsers, newSignedInUser } from "../helpers/chatUsers";
import {
  autopilot,
  openHome,
  playFromHome,
  provisionGameChannel,
} from "../helpers/retroGames";
import { shot } from "../helpers/screenshots";

const GAME = "hex_jungle";
const SLUG = "hex-jungle";
/** Twenty minutes of play, the result after it, and some to spare. */
const EXPEDITION = 24 * 60_000;

/** How the expedition stands, as the explorer's autopilot last saw it. */
async function jungleSeen(game: Page): Promise<{
  treasures: number;
  underground: boolean;
  phase: number;
  score: number;
} | null> {
  return game.evaluate(() => {
    const seen = (
      window as unknown as {
        __rhcAutopilot?: {
          seen?: {
            treasures: number;
            underground: boolean;
            phase: number;
            score: number;
          };
        };
      }
    ).__rhcAutopilot?.seen;
    return seen
      ? {
          treasures: seen.treasures,
          underground: seen.underground,
          phase: seen.phase,
          score: seen.score,
        }
      : null;
  });
}

test.describe("Hex Jungle", () => {
  test("a whole expedition on autopilot, its personal best in the channel and the ranking (N133)", async ({
    browser,
  }) => {
    test.setTimeout(EXPEDITION + 5 * 60_000);
    const pixel = await newSignedInUser(browser, "jgpix");
    const [rivalA, rivalB] = await Promise.all(
      ["jgbyte", "jglume"].map((name) => newSignedInUser(browser, name)),
    );
    try {
      // The friends' best runs, already in the ranking.
      await provisionGameChannel(rivalA.page.request, GAME, rivalA.nick, {
        p1: 41_000,
        p2: 0,
      });
      await provisionGameChannel(rivalB.page.request, GAME, rivalB.nick, {
        p1: 68_000,
        p2: 0,
      });

      await autopilot(pixel.ctx);
      // In the game's channel before setting out: Scoreboard says the result there.
      await pixel.page.goto(`/c/${SLUG}`);
      await pixel.chat.waitUntilConnected();
      await expect(pixel.page.getByTestId("game-channel-bar")).toBeVisible();
      await openHome(pixel, SLUG);
      await shot(pixel.page, "jungle-home");
      const game = await playFromHome(pixel, GAME);
      // The expedition's tab in front: a tab behind another draws no frames.
      await game.bringToFront();
      await expect
        .poll(() => game.evaluate(() => document.visibilityState))
        .toBe("visible");
      await game.getByTestId("retro-game-start-ai").click();

      const canvas = game.getByTestId(`retro-game-canvas-${GAME}`);
      await expect
        .poll(async () => (await jungleSeen(game))?.treasures ?? 0, {
          timeout: 4 * 60_000,
          intervals: [1_000],
        })
        .toBeGreaterThan(0);
      await shot(canvas, "jungle-first-treasure");

      await expect
        .poll(async () => (await jungleSeen(game))?.underground ?? false, {
          timeout: 8 * 60_000,
          intervals: [250],
        })
        .toBe(true);
      await shot(canvas, "jungle-tunnel");

      const result = game.getByTestId("retro-game-result");
      await expect(result).toBeVisible({ timeout: EXPEDITION });
      await expect(result).toContainText("points");
      await expect(result.getByTestId("retro-game-ended-early")).toHaveCount(0);
      await expect(result.getByTestId("retro-game-recorded")).toBeVisible();
      await expect(
        result.getByTestId("retro-game-personal-best"),
      ).toBeVisible();
      await shot(result, "jungle-result");

      await pixel.page.bringToFront();
      await pixel.page.goto(`/c/${SLUG}`);
      await pixel.chat.waitUntilConnected();
      // Scoreboard's card: the run's points under Personal best.
      const card = pixel.page
        .getByTestId("chat-message-list")
        .locator('[data-testid^="game-result-card-"]')
        .filter({ hasText: `${pixel.nick}: ` });
      await expect(card).toBeVisible({ timeout: 30_000 });
      await expect(card).toContainText("Personal best");
      await expect(card.getByTestId("game-result-score")).toContainText(
        "points",
      );
      await shot(pixel.page, "jungle-channel");

      await openHome(pixel, SLUG);
      await pixel.page.getByTestId("game-home-tab-ranking").click();
      const best = pixel.page.getByTestId("game-community-best");
      await expect(best).toBeVisible();
      const text = await best.innerText();
      // The ranking keeps the five best runs: Pixel's is on it, above any of
      // the friends' still there.
      const at = text.indexOf(pixel.nick);
      expect(at).toBeGreaterThanOrEqual(0);
      for (const rival of [rivalB, rivalA]) {
        if (text.includes(rival.nick))
          expect(at).toBeLessThan(text.indexOf(rival.nick));
      }
      if (text.includes(rivalA.nick) && text.includes(rivalB.nick)) {
        expect(text.indexOf(rivalB.nick)).toBeLessThan(
          text.indexOf(rivalA.nick),
        );
      }
      await shot(pixel.page, "jungle-ranking");
    } finally {
      await closeUsers([pixel, rivalA, rivalB]);
    }
  });
});
