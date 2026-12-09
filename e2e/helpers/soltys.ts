/**
 * Soltys on ScummVM, read from its picture.
 */
import { Page } from "@playwright/test";
import { pictureMeans } from "./scummvmPicture";

/**
 * True once play has begun: the panel along the bottom of the picture, its
 * beige line that names what the pointer is on and its row of brown pockets.
 * The credits over the chief's face, LK Avalon's blue logo and the opening
 * scene in the house have neither.
 */
export async function inPlay(tab: Page): Promise<boolean> {
  const [info, pockets] = await pictureMeans(tab, [
    [0.55, 0.825, 0.4, 0.04],
    [0.55, 0.9, 0.4, 0.06],
  ]);
  return (
    info[0] > 190 &&
    info[1] > 150 &&
    info[2] < 160 &&
    pockets[0] > 150 &&
    pockets[1] > 90 &&
    pockets[1] < 150
  );
}

/** True while the chief stands where play starts: his green shirt there. */
export async function chiefAtStart(tab: Page): Promise<boolean> {
  const [shirt] = await pictureMeans(tab, [[0.43, 0.5, 0.04, 0.06]]);
  return shirt[1] > 150 && shirt[1] > shirt[0] + 50;
}

/** True once the shed's door stands open: dark inside, not its wood. */
export async function shedOpen(tab: Page): Promise<boolean> {
  const [door] = await pictureMeans(tab, [[0.335, 0.33, 0.04, 0.12]]);
  return door[0] < 140;
}

/** True while the house's door is shut: its red planks, not the dark inside. */
export async function houseDoorClosed(tab: Page): Promise<boolean> {
  const [door] = await pictureMeans(tab, [[0.06, 0.4, 0.05, 0.15]]);
  return door[0] > 160;
}

/**
 * True once the yard's opening has played out: the panel is up, the chief
 * stands where it leaves him and the house's door has shut behind him. The
 * yard can show him standing a moment before he is thrown out of the house.
 */
export async function yardSettled(tab: Page): Promise<boolean> {
  const settled = async () =>
    (await inPlay(tab)) &&
    (await chiefAtStart(tab)) &&
    (await houseDoorClosed(tab));
  if (!(await settled())) return false;
  await tab.waitForTimeout(1000);
  return settled();
}
