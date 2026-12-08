/**
 * Dreamweb on ScummVM, read from its picture.
 */
import { Page } from "@playwright/test";
import { pictureColours } from "./scummvmPicture";

/**
 * True once play has begun: Ryan's face, pink, at the left of the picture,
 * under the grey bar that names the location. The introduction (the keepers'
 * temple, the credits) shows neither.
 */
export async function inPlay(tab: Page): Promise<boolean> {
  const [face, bar1, bar2] = await pictureColours(tab, [
    [0.2, 0.35],
    [0.5, 0.08],
    [0.7, 0.08],
  ]);
  const pink = face[0] > 200 && face[0] - face[1] > 60 && face[2] > 80;
  const grey = [bar1, bar2].every(
    ([r, g, b]) =>
      r > 45 && r < 120 && Math.abs(r - g) < 12 && Math.abs(g - b) < 12,
  );
  return pink && grey;
}
