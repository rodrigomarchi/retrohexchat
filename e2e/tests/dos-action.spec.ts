/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC135 [done] Sopwith on the DOS Prompt's PC: SOPWITH, S for one player, N for novice; X held speeds the plane down the runway and a comma held pulls its nose up into the sky
 * @flow AC136 [done] Ken's Labyrinth on the PC: KENLAB, Enter past the introduction and into the first episode; the 3D maze, and a held arrow walks and turns
 * @flow AC137 [done] Empong on the PC: EMPONG, Enter on Play vs CPU; the ball in play, and a held arrow moves the paddle
 * @flow AC138 [done] Smiley on the PC: SMILEY, Space launches the smiley; a held arrow moves the paddle
 * @flow AC139 [done] Zmiy on the PC: ZMIY starts the snake; the arrow keys turn it
 * @flow AC140 [done] On a phone, Sopwith by its own keyboard: sopwith, s and n typed after a tap on the PC's screen; eight taps of x, a comma and a slash fly the plane off the runway and level it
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

/** A held key changed the picture (the game took it). */
async function moves(page: Page, key: string, ms = 900) {
  const before = await picture(page);
  await holdOnPc(page, key, ms);
  await expect.poll(() => picture(page), { timeout: 10_000 }).not.toBe(before);
}

test("Sopwith: the plane takes off (AC135)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "SOPWITH\n");
  await page.waitForTimeout(6_000);
  await typeOnPc(page, "s");
  await page.waitForTimeout(3_000);
  await typeOnPc(page, "n");
  await page.waitForTimeout(5_000);
  await expect.poll(() => graphical(page)).toBe(true);
  await moves(page, "x", 1_500);
  await moves(page, ",", 700);
  await page.waitForTimeout(2_000);
  await shot(page, "dos pc sopwith");
});

test("Ken's Labyrinth: the first maze (AC136)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "KENLAB\n");
  await page.waitForTimeout(8_000);
  for (const wait of [3_000, 6_000, 6_000]) {
    await pressOnPc(page, "Enter");
    await page.waitForTimeout(wait);
  }
  await expect.poll(() => graphical(page)).toBe(true);
  await moves(page, "ArrowUp", 1_200);
  await moves(page, "ArrowLeft", 600);
  await shot(page, "dos pc kens labyrinth");
});

test("Empong: a game against the computer (AC137)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "EMPONG\n");
  await page.waitForTimeout(8_000);
  await pressOnPc(page, "Enter");
  await page.waitForTimeout(3_000);
  await expect.poll(() => graphical(page)).toBe(true);
  await moves(page, "ArrowUp", 600);
  await shot(page, "dos pc empong");
});

test("Smiley: the smiley launched (AC138)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "SMILEY\n");
  await page.waitForTimeout(8_000);
  await pressOnPc(page, "Space");
  await page.waitForTimeout(1_000);
  await expect.poll(() => graphical(page)).toBe(true);
  await moves(page, "ArrowLeft", 600);
  await shot(page, "dos pc smiley");
});

test("Zmiy: the snake turns (AC139)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "ZMIY\n");
  // A text-mode game: the snake sets off at once to the right, and is
  // turned before the wall.
  await expect
    .poll(() => screenText(page), { timeout: 15_000 })
    .toContain("SCORE:");
  await page.waitForTimeout(1_000);
  for (const key of ["ArrowDown", "ArrowLeft", "ArrowUp", "ArrowRight"]) {
    await pressOnPc(page, key);
    await page.waitForTimeout(700);
  }
  expect(await screenText(page)).not.toContain("GAME OVER");
  await shot(page, "dos pc zmiy");
});

test("on a phone, Sopwith flown with letters (AC140)", async ({ browser }) => {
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
    await typeOnPhone(page, "sopwith\n");
    await page.waitForTimeout(6_000);
    await typeOnPhone(page, "s");
    await page.waitForTimeout(3_000);
    await typeOnPhone(page, "n");
    await page.waitForTimeout(5_000);
    const runway = await picture(page);
    // A phone's taps are short: eight speed the plane off the runway, one
    // comma lifts the nose and one slash levels it.
    await typeOnPhone(page, "xxxxxxxx", 120);
    await page.waitForTimeout(1_500);
    await typeOnPhone(page, ",");
    await page.waitForTimeout(1_500);
    await typeOnPhone(page, "/");
    await expect
      .poll(() => picture(page), { timeout: 10_000 })
      .not.toBe(runway);
    await page.waitForTimeout(2_000);
    await shot(page, "dos pc sopwith on a phone");
  } finally {
    await ctx.close();
  }
});
