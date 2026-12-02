/**
 * @section MB - Mobile & Touch
 * @flow MB28 [done] A Retro Game's page tells a touch screen how to play with the on-screen pad, and a desk how to play with the keys
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import { Page, devices, expect, test } from "@playwright/test";
import { shot } from "../helpers/screenshots";

const { defaultBrowserType: _browser, ...DESKTOP_CHROME } =
  devices["Desktop Chrome"];

async function openControls(page: Page) {
  await page.goto("/games/hex-pong");
  const play = page.getByTestId("game-home-play");
  await expect(play).toBeVisible();
  return play;
}

test.describe("Hex Pong's page on a 360px phone", () => {
  test.use({
    viewport: { width: 360, height: 640 },
    isMobile: true,
    hasTouch: true,
  });

  test("says how to play with the pad, not the keys", async ({ page }) => {
    const play = await openControls(page);
    const touch = play.getByTestId("game-controls-touch");
    await expect(touch).toBeVisible();
    await expect(touch).toHaveText("Move: ↑ ↓ on screen");
    await expect(play.getByTestId("game-controls")).toBeHidden();
    await touch.scrollIntoViewIfNeeded();
    await shot(page, "phone-controls");
  });
});

test.describe("Hex Pong's page on a desk", () => {
  test.use({ ...DESKTOP_CHROME, viewport: { width: 1280, height: 800 } });

  test("says how to play with the keys", async ({ page }) => {
    const play = await openControls(page);
    await expect(play.getByTestId("game-controls")).toHaveText(
      "Arrow keys or W/S to move paddle",
    );
    await expect(play.getByTestId("game-controls-touch")).toBeHidden();
    await shot(play, "desk-controls");
  });
});
