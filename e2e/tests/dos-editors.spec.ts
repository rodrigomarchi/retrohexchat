/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC72 [done] FreeDOS Edit on the DOS Prompt's PC: EDIT NOTE.TXT opens the file, typed text goes in, Alt+X asks to save and Enter (Yes) saves and leaves; TYPE NOTE.TXT prints what was written
 * @flow AC73 [done] MSEdit on the PC: typed text goes in; Alt then Enter opens its File menu, and X leaves without asking
 * @flow AC74 [done] Blocek on the PC: from its folder, BLOCEK opens in a graphics mode; F1 makes a new file and typed text is drawn; Esc asks Really quit? and Y leaves
 * @flow AC75 [done] Pico on the PC: typed text goes in and its keys are listed at the bottom; Ctrl+X asks to save the modified buffer and N leaves
 * @flow AC76 [done] MinEd on the PC: typed text goes straight in; Esc then Q asks to save the modified text and N leaves
 * @flow AC77 [done] e3 on the PC: from its folder, E3 shows its keys and asks for a file name; NOTE.TXT opens it, typed text goes in; Ctrl+K Q asks SAVE? and N leaves
 * @flow AC78 [done] FED on the PC: from its folder, FED opens a new file, typed text goes in; Ctrl+Q asks to abandon the changes and Y leaves
 * @flow AC79 [done] OSPEDIT on the PC: OSPEDIT NOTE.TXT opens a window, typed text goes in; Alt+X asks to save the changed file and N leaves
 * @flow AC80 [done] On a phone, writing by its own keyboard: EDIT NOTE.TXT typed after a tap on the PC's screen opens the file and typed words go in; on a fresh PC, PICO opens and typed words go in
 * @flow AC81 [done] Vim on the PC: VIM NOTE.TXT opens the file; i starts Insert mode and typed text goes in; Esc, then :q! and Enter leave without saving
 * @flow AC82 [done] Elvis on the PC: from its folder, ELVIS opens; i inserts typed text; Esc, then :q! and Enter leave
 * @flow AC83 [done] Freemacs on the PC: from its folder, the first EMACS offers to build its .ED files, Y builds them and any key leaves; EMACS again opens the *scratch* buffer and typed text goes in; Ctrl+X Ctrl+C leaves
 * @flow AC84 [done] TDE on the PC: TDER NOTE.TXT opens the file, typed text goes in; F3 asks to abandon the changes and Y leaves
 * @flow AC85 [done] SETEDIT on the PC: SETEDIT NOTE.TXT opens after its About box and Tip of the day (Enter each); typed text goes in; Alt+X asks to save and N leaves
 * @flow AC86 [done] MBEDIT on the PC: from its folder, MBEDIT NOTE.TXT opens in command mode; I inserts typed text, Esc returns; Q then A asks to abort and Y leaves
 * @flow AC87 [done] On a phone, Vim by its own keyboard: VIM typed after a tap on the PC's screen opens it, i starts Insert mode and typed words go in
 * @flow AC88 [done] A real keyboard types into Vim one letter per key: the browser's key events, not scancodes, reach the PC a byte at a time, so a program reading the keyboard port itself takes no key twice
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
  screenRows,
  screenText,
  typeOnPc,
} from "../helpers/dosPc";
import { shot } from "../helpers/screenshots";

test.describe.configure({ timeout: 4 * 60_000 });

const TEXT = "Hello from DOS";
const graphical = (page: Page) =>
  page.evaluate(
    () =>
      getComputedStyle(
        document.querySelector("#screen_container canvas") as HTMLElement,
      ).display !== "none",
  );
const lastRow = async (page: Page) =>
  (await screenRows(page)).filter((r) => r).pop() || "";
const ctrl = (page: Page, code: number) =>
  page.evaluate(
    (c) =>
      (window as any).rhcDos.emulator.keyboard_send_scancodes(
        [0x1d, c, c | 0x80, 0x9d],
        30,
      ),
    code,
  );
// The prompt back, in the folder the command was typed from.
const promptIn = (page: Page, folder = "") =>
  expect
    .poll(() => lastRow(page), { timeout: 20_000 })
    .toBe(folder ? `C:\\${folder}>` : "C:\\>");

test("EDIT writes a file, saves it on the way out, TYPE prints it (AC72)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "EDIT NOTE.TXT\n");
  await expect
    .poll(() => screenText(page), { timeout: 20_000 })
    .toContain("NOTE.TXT");
  await typeOnPc(page, TEXT);
  await expect.poll(() => screenText(page)).toContain(TEXT);
  await shot(page, "dos pc edit");
  await pressOnPc(page, "Alt+X");
  await expect.poll(() => screenText(page)).toContain("Save it now?");
  await pressOnPc(page, "Enter");
  await promptIn(page);
  await typeOnPc(page, "TYPE NOTE.TXT\n");
  await expect
    .poll(async () => (await screenRows(page)).filter((r) => r).slice(-2)[0])
    .toBe(TEXT);
});

test("MSEdit: text in, Alt and Enter for File, X out (AC73)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "MSEDIT\n");
  await expect
    .poll(() => screenText(page), { timeout: 60_000 })
    .toContain("F1=Help");
  await typeOnPc(page, TEXT);
  await expect.poll(() => screenText(page)).toContain(TEXT);
  await shot(page, "dos pc msedit");
  await pressOnPc(page, "Alt");
  await page.waitForTimeout(800);
  await pressOnPc(page, "Enter");
  await expect.poll(() => screenText(page)).toContain("Save As");
  await typeOnPc(page, "x");
  await promptIn(page);
});

test("Blocek: F1 for a new file, typed text drawn, Esc out (AC74)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "CD \\APPS\\BLOCEK\n");
  await typeOnPc(page, "BLOCEK\n");
  await expect.poll(() => graphical(page), { timeout: 40_000 }).toBe(true);
  await page.waitForTimeout(15_000);
  await pressOnPc(page, "F1");
  await page.waitForTimeout(2_000);
  const before = await page.evaluate(() =>
    (
      document.querySelector("#screen_container canvas") as HTMLCanvasElement
    ).toDataURL(),
  );
  await typeOnPc(page, TEXT);
  await page.waitForTimeout(1_500);
  const after = await page.evaluate(() =>
    (
      document.querySelector("#screen_container canvas") as HTMLCanvasElement
    ).toDataURL(),
  );
  expect(after).not.toBe(before);
  await shot(page, "dos pc blocek");
  await pressOnPc(page, "Escape");
  // "Really quit? Changes will not be saved."
  await page.waitForTimeout(1_500);
  await typeOnPc(page, "y");
  await expect.poll(() => graphical(page), { timeout: 20_000 }).toBe(false);
  await promptIn(page, "APPS\\BLOCEK");
});

test("Pico: text in, Ctrl+X asks to save, N out (AC75)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "PICO\n");
  await expect
    .poll(() => screenText(page), { timeout: 20_000 })
    .toContain("^G Get Help");
  await typeOnPc(page, TEXT);
  await expect.poll(() => screenText(page)).toContain(TEXT);
  await shot(page, "dos pc pico");
  await ctrl(page, 0x2d);
  await expect.poll(() => screenText(page)).toContain("Save modified buffer");
  await typeOnPc(page, "n");
  await promptIn(page);
});

test("MinEd: text in, Esc then Q asks to save, N out (AC76)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "MINED\n");
  await expect
    .poll(() => screenText(page), { timeout: 20_000 })
    .toContain("New file");
  await typeOnPc(page, TEXT);
  await expect.poll(() => screenText(page)).toContain(TEXT);
  await shot(page, "dos pc mined");
  await pressOnPc(page, "Escape");
  await page.waitForTimeout(500);
  await typeOnPc(page, "q");
  await expect.poll(() => screenText(page)).toContain("Save modified text?");
  await typeOnPc(page, "n");
  await promptIn(page);
});

test("e3: its keys, a file name, text in, Ctrl+K Q and N out (AC77)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "CD \\APPS\\E3\n");
  await typeOnPc(page, "E3\n");
  await expect
    .poll(() => screenText(page), { timeout: 20_000 })
    .toContain("Enter filename or leave with RETURN");
  await shot(page, "dos pc e3 keys");
  await typeOnPc(page, "NOTE.TXT\n");
  await expect.poll(() => screenText(page)).toContain("NOTE.TXT");
  await typeOnPc(page, TEXT);
  await expect.poll(() => screenText(page)).toContain(TEXT);
  await ctrl(page, 0x25);
  await page.waitForTimeout(300);
  await typeOnPc(page, "q");
  await expect.poll(() => screenText(page)).toContain("SAVE? Y/n");
  await typeOnPc(page, "n");
  await promptIn(page, "APPS\\E3");
});

test("FED: text in, Ctrl+Q asks to abandon, Y out (AC78)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "CD \\APPS\\FED\n");
  await typeOnPc(page, "FED\n");
  await expect
    .poll(() => screenText(page), { timeout: 20_000 })
    .toContain("new file");
  await typeOnPc(page, TEXT);
  await expect.poll(() => screenText(page)).toContain(TEXT);
  await shot(page, "dos pc fed");
  await ctrl(page, 0x10);
  await expect.poll(() => screenText(page)).toContain("Abandon Changes?");
  await typeOnPc(page, "y");
  await promptIn(page, "APPS\\FED");
});

test("OSPEDIT: a window, text in, Alt+X asks to save, N out (AC79)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "OSPEDIT NOTE.TXT\n");
  await expect
    .poll(() => screenText(page), { timeout: 20_000 })
    .toContain("NOTE.TXT");
  await typeOnPc(page, TEXT);
  await expect.poll(() => screenText(page)).toContain(TEXT);
  await shot(page, "dos pc ospedit");
  await pressOnPc(page, "Alt+X");
  await expect.poll(() => screenText(page)).toContain("has been modified");
  await typeOnPc(page, "n");
  await promptIn(page);
});

for (const [command, ready] of [
  ["edit note.txt", "note.txt"],
  ["pico", "^G Get Help"],
] as const) {
  test(`on a phone, ${command.split(" ")[0]} takes words from its keyboard (AC80)`, async ({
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
      await page.keyboard.type(command, { delay: 60 });
      await page.keyboard.press("Enter");
      await expect
        .poll(() => screenText(page), { timeout: 20_000 })
        .toContain(ready);
      await page.waitForTimeout(1_000);
      await page.keyboard.type("written on my phone", { delay: 80 });
      await expect
        .poll(() => screenText(page))
        .toContain("written on my phone");
      await shot(page, `dos pc ${command.split(" ")[0]} on a phone`);
    } finally {
      await ctx.close();
    }
  });
}

test("Vim: i, text, Esc and :q! (AC81)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "VIM NOTE.TXT\n");
  await expect
    .poll(() => screenText(page), { timeout: 20_000 })
    .toContain('"NOTE.TXT" [New File]');
  await typeOnPc(page, "i");
  await typeOnPc(page, TEXT);
  await expect.poll(() => screenText(page)).toContain(TEXT);
  await shot(page, "dos pc vim");
  await pressOnPc(page, "Escape");
  await typeOnPc(page, ":q!\n");
  await promptIn(page);
});

test("Elvis: i, text, Esc and :q! (AC82)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "CD \\APPS\\ELVIS\n");
  await typeOnPc(page, "ELVIS\n");
  await expect
    .poll(() => screenText(page), { timeout: 20_000 })
    .toContain("Command");
  await typeOnPc(page, "i");
  await typeOnPc(page, TEXT);
  await expect.poll(() => screenText(page)).toContain(TEXT);
  await shot(page, "dos pc elvis");
  await pressOnPc(page, "Escape");
  await typeOnPc(page, ":q!\n");
  await promptIn(page, "APPS\\ELVIS");
});

test("Freemacs: its .ED files built, then *scratch*, Ctrl+X Ctrl+C (AC83)", async ({
  page,
}) => {
  test.setTimeout(6 * 60_000);
  await openDosPc(page);
  await typeOnPc(page, "CD \\APPS\\EMACS\n");
  await typeOnPc(page, "EMACS\n");
  await expect
    .poll(() => screenText(page), { timeout: 30_000 })
    .toContain("Are you ready to build the .ED files");
  await typeOnPc(page, "y");
  await expect
    .poll(() => screenText(page), { timeout: 240_000 })
    .toContain("Press any key to exit");
  await typeOnPc(page, " ");
  await promptIn(page, "APPS\\EMACS");
  await typeOnPc(page, "EMACS\n");
  await expect
    .poll(() => screenText(page), { timeout: 120_000 })
    .toContain("Emacs: *scratch*");
  await page.waitForTimeout(1_500);
  await typeOnPc(page, TEXT);
  await expect.poll(() => screenText(page)).toContain(TEXT);
  await shot(page, "dos pc freemacs");
  await ctrl(page, 0x2d);
  await page.waitForTimeout(300);
  await ctrl(page, 0x2e);
  await page.waitForTimeout(2_000);
  // A changed *scratch* buffer is not asked about; any question gets yes.
  if (!/^C:\\/.test(await lastRow(page))) await typeOnPc(page, "y");
  await promptIn(page, "APPS\\EMACS");
});

test("TDE: text in, F3 asks to abandon, Y out (AC84)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "TDER NOTE.TXT\n");
  await expect
    .poll(() => screenText(page), { timeout: 20_000 })
    .toContain("note.txt");
  await typeOnPc(page, TEXT);
  await expect.poll(() => screenText(page)).toContain(TEXT);
  await shot(page, "dos pc tde");
  await pressOnPc(page, "F3");
  await expect.poll(() => screenText(page)).toContain("Abandon changes?");
  await typeOnPc(page, "y");
  await promptIn(page);
});

test("SETEDIT: About, Tip, text in, Alt+X and N out (AC85)", async ({
  page,
}) => {
  await openDosPc(page);
  await typeOnPc(page, "SETEDIT NOTE.TXT\n");
  await expect
    .poll(() => screenText(page), { timeout: 60_000 })
    .toContain("A friendly text editor");
  await pressOnPc(page, "Enter");
  await expect
    .poll(() => screenText(page), { timeout: 20_000 })
    .toContain("Tip of the day");
  await pressOnPc(page, "Enter");
  await page.waitForTimeout(1_500);
  await typeOnPc(page, TEXT);
  await expect.poll(() => screenText(page)).toContain(TEXT);
  await shot(page, "dos pc setedit");
  await pressOnPc(page, "Alt+X");
  await expect.poll(() => screenText(page)).toContain("has been modified");
  await typeOnPc(page, "n");
  await promptIn(page);
});

test("MBEDIT: I inserts, Esc, Q A and Y out (AC86)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "CD \\APPS\\MBEDIT\n");
  await typeOnPc(page, "MBEDIT NOTE.TXT\n");
  await expect
    .poll(() => screenText(page), { timeout: 20_000 })
    .toContain('mode: "command"');
  await typeOnPc(page, "i");
  await typeOnPc(page, TEXT);
  await expect.poll(() => screenText(page)).toContain(TEXT);
  await shot(page, "dos pc mbedit");
  await pressOnPc(page, "Escape");
  await page.waitForTimeout(500);
  await typeOnPc(page, "q");
  await page.waitForTimeout(500);
  await typeOnPc(page, "a");
  await expect.poll(() => screenText(page)).toContain("abort anyway");
  await typeOnPc(page, "y");
  await promptIn(page, "APPS\\MBEDIT");
});

test("on a phone, Vim's i and typed words (AC87)", async ({ browser }) => {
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
    await page.keyboard.type("vim", { delay: 60 });
    await page.keyboard.press("Enter");
    await expect
      .poll(() => screenText(page), { timeout: 20_000 })
      .toMatch(/^~/m);
    await page.waitForTimeout(1_000);
    await page.keyboard.type("i", { delay: 60 });
    await page.keyboard.type("vim on my phone", { delay: 80 });
    await expect.poll(() => screenText(page)).toContain("vim on my phone");
    await shot(page, "dos pc vim on a phone");
  } finally {
    await ctx.close();
  }
});

test("a real keyboard types into Vim one letter per key (AC88)", async ({
  page,
}) => {
  await openDosPc(page);
  await page.click("#stage");
  await page.keyboard.type("vim", { delay: 60 });
  await page.keyboard.press("Enter");
  await expect.poll(() => screenText(page), { timeout: 20_000 }).toMatch(/^~/m);
  await page.waitForTimeout(1_000);
  await page.keyboard.type("i", { delay: 60 });
  // Fast typing: before the page queued key bytes, Vim read "deessk toopp".
  await page.keyboard.type("desk top", { delay: 40 });
  await expect
    .poll(async () => (await screenText(page)).split("\n")[0].trim())
    .toBe("desk top");
});
