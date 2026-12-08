/**
 * Wolfenstein 3D's title, as ECWolf reaches it: a red start-up screen, then a
 * blue rating card ("PC-13"), then the title. Esc on the card only skips it,
 * so a key meant for the title's menu must wait for the card to go. How long
 * the card stays varies with the machine; the picture says when it has gone.
 */
import { Locator, Page } from "@playwright/test";

/** True when the picture's top half is the rating card's sky blue. */
async function ratingCardShown(tab: Page, canvas: Locator): Promise<boolean> {
  const png = (await canvas.screenshot()).toString("base64");
  return tab.evaluate(async (data) => {
    const image = new Image();
    image.src = `data:image/png;base64,${data}`;
    await image.decode();
    const board = document.createElement("canvas");
    board.width = image.width;
    board.height = image.height;
    const pen = board.getContext("2d")!;
    pen.drawImage(image, 0, 0);
    // Three points across the top half, inside the picture's own width.
    const points = [0.35, 0.5, 0.65].map(
      (x) =>
        pen.getImageData(
          Math.floor(image.width * x),
          Math.floor(image.height * 0.2),
          1,
          1,
        ).data,
    );
    return points.every(([r, g, b]) => r < 90 && g > 130 && b > 200);
  }, png);
}

/**
 * Waits until the rating card has come and gone, so the title takes Esc.
 * Starts once the engine runs; gives up waiting after `ms` and returns, the
 * card having been missed (a slow screenshot loop can straddle it).
 */
export async function pastRatingCard(tab: Page, ms = 45_000): Promise<void> {
  const canvas = tab.locator("#canvas");
  const until = Date.now() + ms;
  let seen = false;
  while (Date.now() < until) {
    const shown = await ratingCardShown(tab, canvas);
    if (shown) seen = true;
    else if (seen) break;
    await tab.waitForTimeout(250);
  }
  // The title fades in over the card.
  await tab.waitForTimeout(1500);
}
