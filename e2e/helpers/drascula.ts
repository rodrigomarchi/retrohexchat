/**
 * Drascula on ScummVM, read from its picture.
 *
 * Its quit prompt, "PRESS 'ESC' AGAIN TO EXIT", is a line of bright red
 * letters across the picture, a third of the way down. Counting the red in
 * that band, before and after a key, says whether the prompt came or went
 * (the tavern's own red curtain is there too: compare, never test a bare count).
 */
import { Page } from "@playwright/test";
import { pictureColours } from "./scummvmPicture";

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

/**
 * True once play has begun in the tavern, the first room: the wooden floor
 * across the middle of the picture and the grey-blue wall at its top right.
 * The introduction never shows both (the studio's logo lies on a wooden
 * table, but in the dark). Points are fractions of the 4:3 picture, which
 * ScummVM centres in its canvas.
 */
export async function inTavern(tab: Page): Promise<boolean> {
  const [w1, w2, w3, wall1, wall2] = await pictureColours(tab, [
    [0.4, 0.65],
    [0.6, 0.62],
    [0.75, 0.6],
    [0.9, 0.3],
    [0.85, 0.2],
  ]);
  const wood = [w1, w2, w3].every(
    ([r, g, b]) =>
      r > 100 &&
      r < 180 &&
      g > 60 &&
      g < 125 &&
      b > 20 &&
      b < 80 &&
      r > g &&
      g > b,
  );
  const wall = [wall1, wall2].every(
    ([r, g, b]) => b > r && g > r && r > 60 && r < 140,
  );
  return wood && wall;
}

/**
 * True once the introduction is on screen: it opens on a full moon (then the
 * studio's card), whose animations read Esc on every frame. Before it the
 * picture is black while ScummVM starts the game, and a key pressed then is
 * lost. A tenth of the picture's middle in bright grey or white is the moon.
 */
export async function introShowing(tab: Page): Promise<boolean> {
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
    const middle = pen.getImageData(
      Math.floor(image.width * 0.3),
      Math.floor(image.height * 0.2),
      Math.floor(image.width * 0.4),
      Math.floor(image.height * 0.6),
    ).data;
    let bright = 0;
    for (let i = 0; i < middle.length; i += 4) {
      if (middle[i] > 170 && middle[i + 1] > 170 && middle[i + 2] > 170)
        bright++;
    }
    return bright > middle.length / 4 / 10;
  }, png);
}
