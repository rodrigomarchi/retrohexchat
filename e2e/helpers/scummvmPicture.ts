/**
 * A ScummVM game's picture, read from the page: the 4:3 picture ScummVM
 * centres in its canvas, black around it.
 * A take or a spec then asks what the game shows (a room, a prompt) instead
 * of waiting a guessed time, and points at fractions of the picture itself.
 */
import { Page } from "@playwright/test";

export type Rgb = [number, number, number];
export type Box = { x: number; y: number; width: number; height: number };

/** The canvas's pixels and, in them, the picture's box (device pixels). */
/** A rectangle of the picture: left, top, width, height, as fractions. */
export type Rect = [number, number, number, number];

async function read(tab: Page, points: [number, number][], rects: Rect[] = []) {
  const png = (await tab.locator("#canvas").screenshot()).toString("base64");
  return tab.evaluate(
    async ([data, at, rects]) => {
      const image = new Image();
      image.src = `data:image/png;base64,${data}`;
      await image.decode();
      const W = image.width;
      const H = image.height;
      const board = document.createElement("canvas");
      board.width = W;
      board.height = H;
      const pen = board.getContext("2d")!;
      pen.drawImage(image, 0, 0);
      const px = pen.getImageData(0, 0, W, H).data;
      // ScummVM centres its 4:3 picture in the canvas, whatever the canvas's
      // shape (measured: 1020x810 for Drascula on a phone, 1020x1440 for
      // Dreamweb, a desktop's 16:9).
      let width = W;
      let height = H;
      if (W / H > 4 / 3) width = (H * 4) / 3;
      else height = (W * 3) / 4;
      const left = (W - width) / 2;
      const top = (H - height) / 2;
      const box = { x: left, y: top, width, height };
      const colours = at.map(([fx, fy]) => {
        const x = Math.min(W - 1, Math.floor(box.x + box.width * fx));
        const y = Math.min(H - 1, Math.floor(box.y + box.height * fy));
        const i = (y * W + x) * 4;
        return [px[i], px[i + 1], px[i + 2]] as [number, number, number];
      });
      const means = rects.map(([fx, fy, fw, fh]) => {
        const x0 = Math.floor(box.x + box.width * fx);
        const y0 = Math.floor(box.y + box.height * fy);
        const x1 = Math.floor(box.x + box.width * (fx + fw));
        const y1 = Math.floor(box.y + box.height * (fy + fh));
        let r = 0;
        let g = 0;
        let b = 0;
        let n = 0;
        for (let y = y0; y < y1; y += 2) {
          for (let x = x0; x < x1; x += 2) {
            const i = (y * W + x) * 4;
            r += px[i];
            g += px[i + 1];
            b += px[i + 2];
            n++;
          }
        }
        return [r / n, g / n, b / n] as [number, number, number];
      });
      return { box, colours, means, W };
    },
    [png, points, rects] as const,
  );
}

/** Colours at points given as fractions of the picture's width and height. */
export async function pictureColours(
  tab: Page,
  points: [number, number][],
): Promise<Rgb[]> {
  return (await read(tab, points)).colours;
}

/** The mean colour of each rectangle of the picture: steadier than a pixel. */
export async function pictureMeans(tab: Page, rects: Rect[]): Promise<Rgb[]> {
  return (await read(tab, [], rects)).means;
}

/** The picture's box on the page, in CSS pixels, to click or tap into. */
export async function pictureBox(tab: Page): Promise<Box> {
  const canvas = (await tab.locator("#canvas").boundingBox())!;
  const { box, W } = await read(tab, []);
  const scale = canvas.width / W;
  return {
    x: canvas.x + box.x * scale,
    y: canvas.y + box.y * scale,
    width: box.width * scale,
    height: box.height * scale,
  };
}
