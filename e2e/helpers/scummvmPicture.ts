/**
 * Colours of a ScummVM game's picture, read from the page: the 4:3 picture
 * ScummVM centres in its canvas, at points given as fractions of its width
 * and height. A take or a spec asks it what the game shows (a room, a
 * prompt) instead of waiting a guessed time.
 */
import { Page } from "@playwright/test";

export type Rgb = [number, number, number];

export async function pictureColours(
  tab: Page,
  points: [number, number][],
): Promise<Rgb[]> {
  const png = (await tab.locator("#canvas").screenshot()).toString("base64");
  return tab.evaluate(
    async ([data, at]) => {
      const image = new Image();
      image.src = `data:image/png;base64,${data}`;
      await image.decode();
      const board = document.createElement("canvas");
      board.width = image.width;
      board.height = image.height;
      const pen = board.getContext("2d")!;
      pen.drawImage(image, 0, 0);
      let x0 = 0;
      let y0 = 0;
      let w = image.width;
      let h = image.height;
      if (w / h > 4 / 3) {
        x0 = (w - (h * 4) / 3) / 2;
        w = (h * 4) / 3;
      } else {
        y0 = (h - (w * 3) / 4) / 2;
        h = (w * 3) / 4;
      }
      return at.map(([fx, fy]) => {
        const d = pen.getImageData(
          Math.floor(x0 + w * fx),
          Math.floor(y0 + h * fy),
          1,
          1,
        ).data;
        return [d[0], d[1], d[2]] as [number, number, number];
      });
    },
    [png, points] as const,
  );
}
