/**
 * Flight of the Amazon Queen on ScummVM, read from its picture.
 */
import { Page } from "@playwright/test";
import { pictureMeans } from "./scummvmPicture";

/**
 * True once play has begun: the room above, a black strip, and the panel of
 * verbs and inventory along the bottom of the picture. The introduction's
 * scenes fill the picture (the hotel lobby's grey floor runs to its bottom
 * edge) or leave its bottom black.
 */
export async function inPlay(tab: Page): Promise<boolean> {
  const [gap, panel, room] = await pictureMeans(tab, [
    [0.05, 0.765, 0.9, 0.02],
    [0.02, 0.84, 0.4, 0.12],
    [0.1, 0.2, 0.8, 0.4],
  ]);
  const sum = (c: number[]) => c[0] + c[1] + c[2];
  return (
    sum(gap) < 30 && sum(panel) > 200 && panel[2] >= panel[0] && sum(room) > 90
  );
}
