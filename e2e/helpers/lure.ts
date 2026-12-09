/**
 * Lure of the Temptress on ScummVM, read from its picture.
 */
import { Page } from "@playwright/test";
import { pictureMeans } from "./scummvmPicture";

/**
 * True in Diermot's cell, where play begins: the orange straw on its floor,
 * the black beside the narrow room. The introduction's logos, its text on
 * black and its painted scenes have neither together (the title's red
 * lettering sits where the straw does, but with blue in it).
 */
export async function inCell(tab: Page): Promise<boolean> {
  const [straw, left] = await pictureMeans(tab, [
    [0.45, 0.78, 0.2, 0.06],
    [0.0, 0.3, 0.08, 0.4],
  ]);
  return (
    straw[0] > 100 &&
    straw[2] < 70 &&
    straw[0] > straw[1] + 30 &&
    left[0] + left[1] + left[2] < 40
  );
}

/** True while a menu of actions is open: it is drawn at the picture's left edge. */
export async function actionsOpen(tab: Page): Promise<boolean> {
  const [left] = await pictureMeans(tab, [[0.0, 0.3, 0.08, 0.4]]);
  return left[0] + left[1] + left[2] > 60;
}
