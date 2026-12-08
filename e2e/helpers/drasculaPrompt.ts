/**
 * Drascula's quit prompt, "PRESS 'ESC' AGAIN TO EXIT", is a line of bright red
 * letters across the picture, a third of the way down. Counting the red in
 * that band, before and after a key, says whether the prompt came or went
 * (the tavern's own red curtain is there too: compare, never test a bare count).
 */
import { Page } from "@playwright/test";

export async function promptRed(tab: Page): Promise<number> {
  const png = (await tab.locator("#canvas").screenshot()).toString("base64");
  return tab.evaluate(async (data) => {
    const image = new Image();
    image.src = `data:image/png;base64,${data}`;
    await image.decode();
    const board = document.createElement("canvas");
    board.width = image.width;
    board.height = image.height;
    const pen = board.getContext("2d")!;
    pen.drawImage(image, 0, 0);
    const x0 = Math.floor(image.width * 0.3);
    const y0 = Math.floor(image.height * 0.27);
    const band = pen.getImageData(
      x0,
      y0,
      Math.floor(image.width * 0.4),
      Math.floor(image.height * 0.12),
    ).data;
    let red = 0;
    for (let i = 0; i < band.length; i += 4) {
      if (band[i] > 180 && band[i + 1] < 70 && band[i + 2] < 70) red++;
    }
    return red;
  }, png);
}
