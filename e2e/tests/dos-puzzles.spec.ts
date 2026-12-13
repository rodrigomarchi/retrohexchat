/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC141 [done] GNU Chess on the DOS Prompt's PC: GNUCHESS, level 1; e2e4 is played on the text board and the computer answers with its move; hint suggests one
 * @flow AC142 [done] Four in a Row on the PC: ROW4, 1 to play the computer; 4 drops an X into column 4 and the computer answers with an O
 * @flow AC143 [done] Senet on the PC: SENET's board of three rows and its throwing sticks; Space moves the selected piece
 * @flow AC144 [done] Vitetris on the PC: VITETRIS, Enter through the menu into a game; a piece falls, the arrows move and turn it, Space drops it
 * @flow AC146 [done] SaysWho on the PC: SAYSWHO, Space past the opening; the four blocks light a sequence and the arrow keys answer it
 * @flow AC147 [done] On a phone, GNU Chess by its own keyboard: gnuchess, 1 and e2e4 typed after a tap on the PC's screen, and the computer answers
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 *
 * The PC is the static host's (DOS_PC_BASE overrides it).
 */
import { expect, Page, test } from "@playwright/test";
import {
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

async function chessMove(page: Page, move: string, type = typeOnPc) {
  await type(page, `${move}\n`);
  await expect
    .poll(() => screenText(page), { timeout: 30_000 })
    .toMatch(/My move is: [a-h][1-8][a-h][1-8]/);
}

test("GNU Chess: e2e4, an answer, a hint (AC141)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "GNUCHESS\n");
  await page.waitForTimeout(4_000);
  await typeOnPc(page, "1\n");
  await expect
    .poll(() => screenText(page), { timeout: 15_000 })
    .toContain("Your move is?");
  await chessMove(page, "e2e4");
  await typeOnPc(page, "hint\n");
  await expect
    .poll(() => screenText(page), { timeout: 30_000 })
    .toMatch(/try [a-h][1-8][a-h][1-8]/);
  await shot(page, "dos pc gnu chess");
});

test("Four in a Row: an X and the computer's O (AC142)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "ROW4\n");
  await page.waitForTimeout(4_000);
  await typeOnPc(page, "1");
  await expect
    .poll(() => screenText(page), { timeout: 15_000 })
    .toContain("Four in a row");
  await page.waitForTimeout(1_500);
  await typeOnPc(page, "4");
  await expect
    .poll(
      async () => (await screenText(page)).match(/│ [XO] │/g)?.length ?? 0,
      {
        timeout: 15_000,
      },
    )
    .toBeGreaterThanOrEqual(2);
  await shot(page, "dos pc four in a row");
});

test("Senet: a throw and a move (AC143)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "SENET\n");
  // A text-mode game: the board, the sticks and a line saying whose turn it is.
  await expect
    .poll(() => screenText(page), { timeout: 15_000 })
    .toContain("throwing sticks");
  await page.waitForTimeout(2_000);
  const board = await screenText(page);
  await pressOnPc(page, "Space");
  await expect
    .poll(() => screenText(page), { timeout: 10_000 })
    .not.toBe(board);
  await shot(page, "dos pc senet");
});

test("Vitetris: a piece moved, turned and dropped (AC144)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "VITETRIS\n");
  await page.waitForTimeout(4_000);
  for (const wait of [1_500, 1_500, 2_500]) {
    await pressOnPc(page, "Enter");
    await page.waitForTimeout(wait);
  }
  const well = await screenText(page);
  for (const key of ["ArrowLeft", "ArrowUp", "Space"]) {
    await pressOnPc(page, key);
    await page.waitForTimeout(600);
  }
  await expect.poll(() => screenText(page)).not.toBe(well);
  await shot(page, "dos pc vitetris");
});

test("SaysWho: a sequence and an answer (AC146)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "SAYSWHO\n");
  await page.waitForTimeout(6_000);
  await pressOnPc(page, "Space");
  await page.waitForTimeout(3_000);
  await pressOnPc(page, "Space");
  await page.waitForTimeout(4_000);
  await expect.poll(() => graphical(page)).toBe(true);
  const blocks = await picture(page);
  await pressOnPc(page, "ArrowUp");
  await expect.poll(() => picture(page), { timeout: 10_000 }).not.toBe(blocks);
  await shot(page, "dos pc sayswho");
});

test("on a phone, GNU Chess from its keyboard (AC147)", async ({ browser }) => {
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
    await typeOnPhone(page, "gnuchess\n");
    await page.waitForTimeout(4_000);
    await typeOnPhone(page, "1\n");
    await expect
      .poll(() => screenText(page), { timeout: 15_000 })
      .toContain("Your move is?");
    await chessMove(page, "e2e4", (p, text) => typeOnPhone(p, text));
    await shot(page, "dos pc gnu chess on a phone");
  } finally {
    await ctx.close();
  }
});
