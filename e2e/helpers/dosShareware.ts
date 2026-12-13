/**
 * The DOS PC's shareware games, from the prompt to their first level: the
 * keys each one was found to need (Apogee's and id's games read the keyboard
 * port and miss a key that is not held).
 */
import { Page } from "@playwright/test";
import { holdOnPc, pressOnPc, screenText, typeOnPc } from "./dosPc";

/** A step of a game's start: a key held (or pressed), then a wait in ms. */
type Step = [key: string, wait: number, how?: "hold" | "press" | "long"];

/** The way from the prompt to the first level, as the PC was found to need. */
export const SHAREWARE: Record<
  string,
  { command: string; start: number; steps: Step[]; walk: string }
> = {
  keen1: {
    command: "KEEN1",
    start: 9_000,
    steps: [
      ["Enter", 3_000],
      ["Enter", 4_000],
      ["Enter", 4_000],
    ],
    walk: "ArrowRight",
  },
  keen4: {
    command: "KEEN4",
    start: 11_000,
    steps: [
      ["Enter", 4_000],
      ["Space", 6_000],
      ["Enter", 6_000, "long"],
      ["Enter", 7_000, "long"],
      ["Enter", 10_000, "long"],
    ],
    walk: "ArrowRight",
  },
  cosmo: {
    command: "COSMO",
    start: 9_000,
    steps: [
      ["Enter", 3_000],
      ["b", 4_000],
      ["Enter", 3_000],
      ["Enter", 5_000],
      // The first level opens with a hint box, a moment after the level
      // is drawn: any key closes it.
      ["Enter", 4_000],
      ["Enter", 4_000],
      ["Enter", 3_000],
    ],
    walk: "ArrowRight",
  },
  crystal: {
    command: "CRYSTAL",
    start: 9_000,
    steps: [
      ["Enter", 3_000],
      ["b", 4_000],
      ["Enter", 2_500],
      ["Enter", 2_500],
      ["Enter", 2_500],
      ["Enter", 2_500],
      ["Enter", 5_000],
    ],
    walk: "ArrowRight",
  },
  secretag: {
    command: "SECRETAG",
    start: 9_000,
    steps: [
      ["Enter", 3_000],
      ["b", 4_000],
      ["Enter", 5_000],
    ],
    walk: "ArrowRight",
  },
  duke2: {
    command: "DUKE2",
    start: 11_000,
    steps: [
      ["Enter", 5_000],
      ["Enter", 5_000],
      ["Enter", 3_000],
      ["Enter", 4_000],
      ["Enter", 6_000],
    ],
    walk: "ArrowRight",
  },
  hocus: {
    command: "HOCUS",
    start: 6_000,
    steps: [
      ["ArrowDown", 500, "press"],
      ["ArrowDown", 500, "press"],
      ["ArrowDown", 500, "press"],
      ["Enter", 10_000, "press"],
      ["Enter", 6_000],
      ["Enter", 3_000],
      ["Enter", 4_000],
      ["Enter", 6_000],
    ],
    walk: "ArrowRight",
  },
  stryker: {
    command: "STRYKER",
    start: 11_000,
    steps: [
      ["Enter", 5_000],
      ["Enter", 5_000],
      ["Enter", 3_000],
      ["Enter", 4_000],
      ["Enter", 4_000],
      ["Enter", 6_000],
    ],
    walk: "ArrowLeft",
  },
};

/** Off the prompt and into a game's first level, by its steps. */
export async function startShareware(page: Page, id: string) {
  const game = SHAREWARE[id];
  await typeOnPc(page, `${game.command}\n`);
  await page.waitForTimeout(game.start);
  for (const [key, wait, how = "hold"] of game.steps) {
    if (how === "press") await pressOnPc(page, key);
    else await holdOnPc(page, key, how === "long" ? 600 : 300);
    await page.waitForTimeout(wait);
  }
}

/** Kingdom of Kroz, from the prompt to its first level (colour, novice). */
export async function startKroz(page: Page) {
  await typeOnPc(page, "KINGDOM\n");
  await page.waitForTimeout(5_000);
  for (const key of ["c", "n", "n"]) {
    await typeOnPc(page, key);
    await page.waitForTimeout(1_500);
  }
  // The story's pages, each waiting for a key, until the level and its Score.
  for (let page_ = 0; page_ < 6; page_++) {
    if ((await screenText(page)).includes("Score")) return;
    await holdOnPc(page, "Space");
    await page.waitForTimeout(2_500);
  }
}
