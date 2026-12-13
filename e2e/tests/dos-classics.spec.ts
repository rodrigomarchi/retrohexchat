/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC115 [done] Eliza on the DOS Prompt's PC: ELIZA greets as a therapist; I feel, I want, why and dream each get an answer that turns the sentence back; QUIT leaves for the prompt
 * @flow AC116 [done] ZZT on the PC: K for the keyboard, C for colour, Esc closes the About box, P plays the Town of ZZT; the arrow keys walk the smiley face over the board
 * @flow AC117 [done] Super ZZT on the PC: K, C and P start Monster Zoo; Enter turns the story's pages; the arrow keys walk the board
 * @flow AC118 [done] Lure of the Temptress on the PC: LURE plays Revolution's opening story in graphics; Esc skips it to Diermot's cell, and a click walks him across it
 * @flow AC119 [done] On a phone, Eliza by its own keyboard: eliza typed after a tap on the PC's screen, then a sentence about how you feel, and Eliza answers it
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 *
 * The PC is the static host's (DOS_PC_BASE overrides it).
 */
import { expect, Page, test } from "@playwright/test";
import {
  clickOnPc,
  lureCell,
  lureCellShown,
  mouseDelta,
  openDosPc,
  pressOnPc,
  promptBack,
  screenText,
  typeOnPc,
  typeOnPhone,
} from "../helpers/dosPc";
import { shot } from "../helpers/screenshots";

test.describe.configure({ timeout: 5 * 60_000 });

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

/** A sentence to Eliza, and the answer awaited right below it. */
async function tell(page: Page, line: string, answer: string) {
  await typeOnPc(page, `${line}\n`);
  await expect
    .poll(() => screenText(page), { timeout: 15_000 })
    .toContain(`${line}\n${answer}`);
}

test("Eliza: four sentences, four answers, QUIT (AC115)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "ELIZA\n");
  await expect
    .poll(() => screenText(page), { timeout: 15_000 })
    .toContain("I am your personal therapy computer.");
  await tell(page, "I feel tired today", "Tell me more about such feelings.");
  await tell(
    page,
    "I want a holiday",
    "What would it mean to you if you got a holiday?",
  );
  await tell(page, "Why do computers talk", "Why do you ask?");
  await tell(
    page,
    "I dream of a beach",
    "What does that dream suggest to you?",
  );
  await shot(page, "dos pc eliza");
  await typeOnPc(page, "QUIT\n");
  await promptBack(page);
});

test("ZZT: the Town of ZZT, a few steps (AC116)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "ZZT\n");
  await expect
    .poll(() => screenText(page), { timeout: 15_000 })
    .toContain("Game controller:");
  await typeOnPc(page, "k");
  await page.waitForTimeout(1_500);
  await typeOnPc(page, "c");
  await expect
    .poll(() => screenText(page), { timeout: 15_000 })
    .toContain("About ZZT");
  await pressOnPc(page, "Escape");
  await expect
    .poll(() => screenText(page), { timeout: 15_000 })
    .toContain("Town of ZZT");
  await typeOnPc(page, "p");
  await expect
    .poll(() => screenText(page), { timeout: 15_000 })
    .toContain("Health:100");
  await page.waitForTimeout(1_500);
  const board = await screenText(page);
  for (const key of ["ArrowUp", "ArrowUp", "ArrowRight"]) {
    await pressOnPc(page, key);
    await page.waitForTimeout(700);
  }
  await expect.poll(() => screenText(page)).not.toBe(board);
  await shot(page, "dos pc zzt");
});

test("Super ZZT: Monster Zoo, its story, a few steps (AC117)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "SUPERZZT\n");
  await expect
    .poll(() => screenText(page), { timeout: 15_000 })
    .toContain("Game controller:");
  await typeOnPc(page, "k");
  await page.waitForTimeout(1_500);
  await typeOnPc(page, "c");
  await expect
    .poll(() => screenText(page), { timeout: 15_000 })
    .toContain("Play Game");
  await typeOnPc(page, "p");
  // The story's pages, each with Enter, until the board and its health.
  for (let page_ = 0; page_ < 12; page_++) {
    if ((await screenText(page)).includes("Health")) break;
    await page.waitForTimeout(2_000);
    await pressOnPc(page, "Enter");
  }
  await expect
    .poll(() => screenText(page), { timeout: 15_000 })
    .toContain("Health");
  await page.waitForTimeout(1_500);
  const board = await screenText(page);
  for (const key of ["ArrowUp", "ArrowRight", "ArrowRight"]) {
    await pressOnPc(page, key);
    await page.waitForTimeout(700);
  }
  await expect.poll(() => screenText(page)).not.toBe(board);
  await shot(page, "dos pc super zzt");
});

test("Lure of the Temptress: the opening, the cell, a walk (AC118)", async ({
  page,
}) => {
  await openDosPc(page);
  await lureCell(page);
  await page.waitForTimeout(3_000);
  await shot(page, "dos pc lure cell");
  const cell = await picture(page);
  await mouseDelta(page, 40, 20);
  await clickOnPc(page);
  await expect.poll(() => picture(page), { timeout: 10_000 }).not.toBe(cell);
  // Still in the cell, walking: its straw floor is on the screen.
  expect(await lureCellShown(page)).toBe(true);
});

test("on a phone, Eliza from its keyboard (AC119)", async ({ browser }) => {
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
    await typeOnPhone(page, "eliza\n");
    await expect
      .poll(() => screenText(page), { timeout: 15_000 })
      .toContain("Please tell me your problem.");
    await typeOnPhone(page, "i feel happy today\n");
    await expect
      .poll(() => screenText(page), { timeout: 15_000 })
      .toContain("i feel happy today\nTell me more about such feelings.");
    await shot(page, "dos pc eliza on a phone");
  } finally {
    await ctx.close();
  }
});
