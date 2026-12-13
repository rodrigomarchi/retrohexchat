/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC125 [done] Commander Keen 1 on the DOS Prompt's PC: KEEN1, Enter held past the title and the menu's New Game; the map of Mars, and a held arrow walks Keen
 * @flow AC126 [done] Commander Keen 4 on the PC: KEEN4, Enter and Space held past the title, New Game, Begin Normal Game; the Shadowlands map, and a held arrow walks Keen
 * @flow AC127 [done] Kingdom of Kroz on the PC: KINGDOM, C for colour, N twice, Space past the story; the first level drawn in text, and the arrow keys walk
 * @flow AC128 [done] Cosmo's Cosmic Adventure on the PC: COSMO, Enter, B for a new game, Enter past the story; the first level, and a held arrow walks Cosmo
 * @flow AC129 [done] Crystal Caves on the PC: CRYSTAL, Enter, B for a new game, Enter past the ship's log; the first cave, and a held arrow walks Mylo
 * @flow AC130 [done] Secret Agent on the PC: SECRETAG, Enter, B for a new game, Enter; the island map, and a held arrow walks the agent
 * @flow AC131 [done] Duke Nukem II on the PC: DUKE2, Enter held past the title, Start a New Game, the first episode and a skill; the first level, and a held arrow walks Duke
 * @flow AC132 [done] Hocus Pocus on the PC: HOCUS, the setup's Save and Exit, Enter held past the title, a new game, the first episode and a skill; the first level, and a held arrow walks Hocus
 * @flow AC134 [done] On a phone, Kroz by its own keyboard: kingdom, c, n, n and spaces typed after a tap on the PC's screen reach the first level; I, J, K and M walk the smiley face up, left, right and down
 * @flow AC133 [done] Major Stryker on the PC: STRYKER, Enter held past the title, Begin New Game, the Lava Planet and a skill; the first stage scrolls, and a held arrow flies the ship
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 *
 * The PC is the static host's (DOS_PC_BASE overrides it).
 */
import { expect, Page, test } from "@playwright/test";
import {
  holdOnPc,
  openDosPc,
  pressOnPc,
  screenText,
  typeOnPc,
  typeOnPhone,
} from "../helpers/dosPc";
import { SHAREWARE, startShareware } from "../helpers/dosShareware";
import { shot } from "../helpers/screenshots";

test.describe.configure({ timeout: 4 * 60_000 });

const graphical = (page: Page) =>
  page.evaluate(
    () =>
      getComputedStyle(
        document.querySelector("#screen_container canvas") as HTMLElement,
      ).display !== "none",
  );
const picture = (page: Page) =>
  page.evaluate(() =>
    (
      document.querySelector("#screen_container canvas") as HTMLCanvasElement
    ).toDataURL(),
  );

const NAMES: Record<string, string> = {
  keen1: "Commander Keen 1 (AC125)",
  keen4: "Commander Keen 4 (AC126)",
  cosmo: "Cosmo's Cosmic Adventure (AC128)",
  crystal: "Crystal Caves (AC129)",
  secretag: "Secret Agent (AC130)",
  duke2: "Duke Nukem II (AC131)",
  hocus: "Hocus Pocus (AC132)",
  stryker: "Major Stryker (AC133)",
};

for (const [id, name] of Object.entries(NAMES)) {
  test(`${name}: into the first level, a held arrow moves`, async ({
    page,
  }) => {
    await openDosPc(page);
    await startShareware(page, id);
    await expect.poll(() => graphical(page)).toBe(true);
    await shot(page, `dos pc ${id}`);
    const before = await picture(page);
    await holdOnPc(page, SHAREWARE[id].walk, 900);
    await expect
      .poll(() => picture(page), { timeout: 10_000 })
      .not.toBe(before);
  });
}

test("Kingdom of Kroz: the first level, a few steps (AC127)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "KINGDOM\n");
  await page.waitForTimeout(5_000);
  for (const key of ["c", "n", "n"]) {
    await typeOnPc(page, key);
    await page.waitForTimeout(1_500);
  }
  // The story's pages, each waiting for a key, until the level and its Score.
  for (let page_ = 0; page_ < 6; page_++) {
    if ((await screenText(page)).includes("Score")) break;
    await holdOnPc(page, "Space");
    await page.waitForTimeout(2_500);
  }
  await expect
    .poll(() => screenText(page), { timeout: 15_000 })
    .toContain("Score");
  await page.waitForTimeout(1_500);
  const board = await screenText(page);
  for (const key of ["ArrowRight", "ArrowRight", "ArrowDown"]) {
    await pressOnPc(page, key);
    await page.waitForTimeout(700);
  }
  await expect.poll(() => screenText(page)).not.toBe(board);
  await shot(page, "dos pc kroz");
});

test("on a phone, Kroz played with letters (AC134)", async ({ browser }) => {
  const ctx = await browser.newContext({
    viewport: { width: 360, height: 640 },
    deviceScaleFactor: 3,
    isMobile: true,
    hasTouch: true,
  });
  const page = await ctx.newPage();
  try {
    await openDosPc(page);
    await page.tap("#stage");
    await typeOnPhone(page, "kingdom\n");
    await page.waitForTimeout(5_000);
    for (const key of ["c", "n", "n"]) {
      await typeOnPhone(page, key);
      await page.waitForTimeout(1_500);
    }
    for (let page_ = 0; page_ < 6; page_++) {
      if ((await screenText(page)).includes("Score")) break;
      await typeOnPhone(page, " ");
      await page.waitForTimeout(2_500);
    }
    await expect
      .poll(() => screenText(page), { timeout: 15_000 })
      .toContain("Score");
    await page.waitForTimeout(1_500);
    // Letters walk (I up, J left, K right, M down): a phone has no arrows.
    const at = async () => {
      const rows = (await screenText(page)).split("\n");
      const row = rows.findIndex((r) => r.includes("☺"));
      return [row, rows[row]?.indexOf("☺")];
    };
    const [row, column] = await at();
    await typeOnPhone(page, "kk");
    await expect.poll(at, { timeout: 5_000 }).toEqual([row, column + 2]);
    await typeOnPhone(page, "i");
    await expect.poll(at, { timeout: 5_000 }).toEqual([row - 1, column + 2]);
    await shot(page, "dos pc kroz on a phone");
  } finally {
    await ctx.close();
  }
});
