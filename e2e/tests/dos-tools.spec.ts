/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC64 [done] Doszip Commander on the DOS Prompt's PC: DZ opens its two panels and function-key bar; arrows and Enter open a folder in the left panel, Tab moves to the right one; Alt+X and Enter bring back the prompt
 * @flow AC65 [done] GrafX2 on the PC: its picture and tool bar after the title; a click on the palette picks a colour and a drag draws freehand; Q asks Stay, Save & quit or Discard, and D discards and brings back the prompt
 * @flow AC66 [done] IMGEDIT on the PC opens its editor in a graphics mode and Alt+X brings back the prompt
 * @flow AC67 [done] The hex tools on the PC: BIEW on KERNEL.SYS accepts its first setup with Enter, F2 lists its view modes and Hexadecimal shows the bytes, F10 quits; uHex shows hex and text, Tab moves between them, Esc quits
 * @flow AC68 [done] FoxCalc on the PC: typed 1234*5678 and Enter show 7,006,652; Esc brings back the prompt
 * @flow AC69 [done] FoxType on the PC shows README.TXT a page at a time: Space turns to page 2, Esc brings back the prompt
 * @flow AC70 [done] MySysInf on the PC prints the PC's facts beside a logo: FreeDOS's kernel, its DOS version, its disks and 64 MB of memory
 * @flow AC71 [done] On a phone, the tools by its own keyboard: MYSYSINF typed after a tap on the PC's screen prints the report; FOXCALC opens the calculator and 22/7 then Enter show 3.1428571428571428571428571428
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 *
 * The PC is the static host's (DOS_PC_BASE overrides it).
 */
import { expect, Page, test } from "@playwright/test";
import {
  aimInGraphics,
  buttonOnPc,
  clickOnPc,
  GRAFX2_MICKEYS,
  mouseDelta,
  openDosPc,
  pressOnPc,
  screenRows,
  screenText,
  slowMouseDelta,
  typeOnPc,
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
const lastRow = async (page: Page) =>
  (await screenRows(page)).filter((r) => r).pop() || "";
const scancodes = (page: Page, codes: number[]) =>
  page.evaluate(
    (c) => (window as any).rhcDos.emulator.keyboard_send_scancodes(c, 30),
    codes,
  );
const F2 = [0x3c, 0xbc];
const F10 = [0x44, 0xc4];

/** Freehand, from where the pointer is: a wave of slow steps, the button held. */
export async function doodle(page: Page, steps = 40) {
  await buttonOnPc(page, true);
  await page.waitForTimeout(150);
  for (let t = 0; t < steps; t++)
    await slowMouseDelta(page, 10, Math.sin(t / 2.5) * 16);
  await buttonOnPc(page, false);
  await page.waitForTimeout(500);
}

test("Doszip: two panels, a folder opened, Alt+X leaves (AC64)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "DZ\n");
  await expect
    .poll(() => screenText(page), { timeout: 30_000 })
    .toContain("F10 Exit");
  await shot(page, "dos pc doszip");
  for (let n = 0; n < 3; n++) await pressOnPc(page, "ArrowDown");
  await pressOnPc(page, "Enter");
  await expect.poll(() => screenText(page)).toContain("C:\\FDOS");
  await pressOnPc(page, "Tab");
  await page.waitForTimeout(500);
  await scancodes(page, [0x38, 0x2d, 0xad, 0xb8]);
  await page.waitForTimeout(800);
  await pressOnPc(page, "Enter");
  await expect
    .poll(() => lastRow(page), { timeout: 20_000 })
    .toMatch(/^C:\\[^>]*>$/);
});

test("GrafX2: a colour, a freehand stroke, Q then Discard (AC65)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "GRAFX2\n");
  await expect.poll(() => graphical(page), { timeout: 40_000 }).toBe(true);
  await page.waitForTimeout(20_000);
  // Past its title picture.
  await pressOnPc(page, "Space");
  await page.waitForTimeout(2_000);
  await mouseDelta(page, -3000, 0, 80);
  await mouseDelta(page, 0, 3000, 80);
  await aimInGraphics(page, 265, 172);
  await clickOnPc(page);
  await slowMouseDelta(page, -200 * GRAFX2_MICKEYS.x, 80 * GRAFX2_MICKEYS.y);
  const before = await page.evaluate(() =>
    (
      document.querySelector("#screen_container canvas") as HTMLCanvasElement
    ).toDataURL(),
  );
  await doodle(page);
  const after = await page.evaluate(() =>
    (
      document.querySelector("#screen_container canvas") as HTMLCanvasElement
    ).toDataURL(),
  );
  expect(after).not.toBe(before);
  await shot(page, "dos pc grafx2 drawing");
  await typeOnPc(page, "q");
  await page.waitForTimeout(1_500);
  await shot(page, "dos pc grafx2 quit");
  await typeOnPc(page, "d");
  await expect.poll(() => graphical(page), { timeout: 20_000 }).toBe(false);
  await expect.poll(() => lastRow(page), { timeout: 20_000 }).toBe("C:\\>");
});

test("IMGEDIT opens its editor and Alt+X leaves (AC66)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "IMGEDIT\n");
  // It draws its editor in a graphics mode.
  await expect.poll(() => graphical(page), { timeout: 30_000 }).toBe(true);
  await page.waitForTimeout(3_000);
  await shot(page, "dos pc imgedit");
  await scancodes(page, [0x38, 0x2d, 0xad, 0xb8]);
  await expect.poll(() => graphical(page), { timeout: 20_000 }).toBe(false);
  await expect.poll(() => lastRow(page), { timeout: 20_000 }).toBe("C:\\>");
});

test("BIEW's view modes and uHex's two sides (AC67)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "BIEW C:\\KERNEL.SYS\n");
  await expect
    .poll(() => screenText(page), { timeout: 40_000 })
    .toContain("Accept changes");
  await pressOnPc(page, "Enter");
  await expect.poll(() => screenText(page)).toContain("10Quit");
  await scancodes(page, F2);
  await expect.poll(() => screenText(page)).toContain("Hexadecimal mode");
  // The list opens on the current mode (Binary): one down is Hexadecimal.
  await pressOnPc(page, "ArrowDown");
  await pressOnPc(page, "Enter");
  // Hexadecimal: an offset, then the bytes apart, as 00000000: EB 1B 43 ...
  await expect.poll(() => screenText(page)).toMatch(/00000000:\s+EB 1B 43/);
  await shot(page, "dos pc biew hex");
  await scancodes(page, F10);
  await expect.poll(() => lastRow(page), { timeout: 20_000 }).toBe("C:\\>");

  await typeOnPc(page, "UHEX C:\\KERNEL.SYS\n");
  await expect
    .poll(() => screenText(page), { timeout: 20_000 })
    .toContain("KERNEL.SYS (46256 bytes)");
  await pressOnPc(page, "Tab");
  await page.waitForTimeout(500);
  await pressOnPc(page, "Escape");
  await expect.poll(() => lastRow(page), { timeout: 20_000 }).toBe("C:\\>");
});

test("FoxCalc: a sum typed, its result, Esc (AC68)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "FOXCALC\n");
  await page.waitForTimeout(4_000);
  await typeOnPc(page, "1234*5678");
  await pressOnPc(page, "Enter");
  await expect.poll(() => screenText(page)).toContain("7,006,652");
  await shot(page, "dos pc foxcalc");
  await pressOnPc(page, "Escape");
  await expect.poll(() => lastRow(page), { timeout: 20_000 }).toBe("C:\\>");
});

test("FoxType: README a page at a time, Esc (AC69)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "FOXTYPE C:\\README.TXT\n");
  await expect.poll(() => graphical(page), { timeout: 20_000 }).toBe(true);
  await page.waitForTimeout(2_000);
  await shot(page, "dos pc foxtype");
  await pressOnPc(page, "Space");
  await page.waitForTimeout(1_500);
  await pressOnPc(page, "Escape");
  await expect.poll(() => graphical(page), { timeout: 20_000 }).toBe(false);
  await expect.poll(() => lastRow(page), { timeout: 20_000 }).toBe("C:\\>");
});

test("MySysInf prints the PC's facts (AC70)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "MYSYSINF\n");
  await expect
    .poll(() => screenText(page), { timeout: 20_000 })
    .toContain("Reported DOS version");
  const text = await screenText(page);
  expect(text).toContain("FreeDOS (kernel");
  expect(text).toContain("64MB RAM");
  await shot(page, "dos pc mysysinf");
  await expect.poll(() => lastRow(page), { timeout: 20_000 }).toBe("C:\\>");
});

test("on a phone, MySysInf and FoxCalc by its keyboard (AC71)", async ({
  browser,
}) => {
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
    await page.keyboard.type("mysysinf", { delay: 60 });
    await page.keyboard.press("Enter");
    await expect
      .poll(() => screenText(page), { timeout: 20_000 })
      .toContain("Reported DOS version");
    await shot(page, "dos pc mysysinf on a phone");
    await page.keyboard.type("foxcalc", { delay: 60 });
    await page.keyboard.press("Enter");
    await page.waitForTimeout(4_000);
    await page.keyboard.type("22/7", { delay: 200 });
    await page.keyboard.press("Enter");
    // A phone's keyboard types symbols with Shift unreliably: a division
    // needs none, and shows the calculator's long digits.
    await expect
      .poll(() => screenText(page))
      .toContain("3.1428571428571428571428571428");
    await shot(page, "dos pc foxcalc on a phone");
  } finally {
    await ctx.close();
  }
});
