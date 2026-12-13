/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC89 [done] GW-BASIC on the DOS Prompt's PC: GWBASIC shows Ok; 10 PRINT and RUN print the line; SCREEN 1 and CIRCLE draw in a graphics mode; SYSTEM leaves for the prompt
 * @flow AC90 [done] Bywater BASIC on the PC: three numbered lines make a FOR loop, RUN prints 1 to 5, SYSTEM leaves
 * @flow AC91 [done] FreeBASIC on the PC: a one-line HELLO.BAS written with ECHO, FBC HELLO.BAS compiles it, HELLO runs it and prints its line
 * @flow AC92 [done] Berkeley Logo on the PC: LOGO shows its ? prompt; REPEAT 36 [RT 10 REPEAT 4 [FD 90 RT 90]] draws in a graphics mode; BYE leaves
 * @flow AC93 [done] Lua on the PC: LUA's prompt runs print(...) and shows 2 + 3 as 5; os.exit() leaves
 * @flow AC94 [done] Euphoria on the PC: a one-line HELLO.EX written with ECHO runs with EX HELLO.EX and prints its line
 * @flow AC95 [done] Regina REXX on the PC: a one-line HELLO.REX written with ECHO runs with REXX HELLO.REX and prints its line
 * @flow AC96 [done] On a phone, Logo by its own keyboard: LOGO typed after a tap on the PC's screen, then repeat 36 [rt 10 repeat 4 [fd 90 rt 90]] draws the flower in a graphics mode
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 *
 * The PC is the static host's (DOS_PC_BASE overrides it).
 */
import { expect, Page, test } from "@playwright/test";
import {
  commandOnPc,
  openDosPc,
  promptBack,
  screenRows,
  screenText,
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

test("GW-BASIC: PRINT, RUN, a circle, SYSTEM (AC89)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "GWBASIC\n");
  // Its last row is the function keys' bar; Ok is on a line of its own.
  await expect
    .poll(async () => (await screenRows(page)).includes("Ok"), {
      timeout: 20_000,
    })
    .toBe(true);
  await typeOnPc(page, '10 PRINT "HELLO FROM GW-BASIC"\n');
  await typeOnPc(page, "RUN\n");
  await expect
    .poll(() => screenText(page))
    .toContain("HELLO FROM GW-BASIC\nOk");
  await shot(page, "dos pc gwbasic");
  await typeOnPc(page, "SCREEN 1\n");
  await typeOnPc(page, "CIRCLE (160,100),50\n");
  await expect.poll(() => graphical(page), { timeout: 10_000 }).toBe(true);
  await page.waitForTimeout(1_000);
  await shot(page, "dos pc gwbasic circle");
  await typeOnPc(page, "SCREEN 0\n");
  await typeOnPc(page, "SYSTEM\n");
  await expect.poll(() => graphical(page), { timeout: 10_000 }).toBe(false);
  await promptBack(page);
});

test("Bywater BASIC: a FOR loop, RUN, SYSTEM (AC90)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "BWBASIC\n");
  await expect
    .poll(() => lastRow(page), { timeout: 20_000 })
    .toMatch(/^bwBASIC:/);
  await typeOnPc(page, "10 FOR I = 1 TO 5\n");
  await typeOnPc(page, "20 PRINT I\n");
  await typeOnPc(page, "30 NEXT I\n");
  await typeOnPc(page, "RUN\n");
  await expect
    .poll(async () => (await screenText(page)).replace(/\s+/g, " "))
    .toMatch(/RUN 1 2 3 4 5 bwBASIC:/);
  await shot(page, "dos pc bwbasic");
  await typeOnPc(page, "SYSTEM\n");
  await promptBack(page);
});

test("FreeBASIC: a file, FBC, the program it made (AC91)", async ({ page }) => {
  await openDosPc(page);
  await commandOnPc(page, 'ECHO PRINT "Hello from FreeBASIC" > HELLO.BAS');
  await commandOnPc(page, "FBC HELLO.BAS", 60_000);
  await commandOnPc(page, "HELLO");
  const rows = (await screenRows(page)).filter((r) => r);
  expect(rows.slice(-2)[0]).toBe("Hello from FreeBASIC");
  await shot(page, "dos pc freebasic");
});

test("Logo: a flower of squares, BYE (AC92)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "LOGO\n");
  await expect.poll(() => lastRow(page), { timeout: 20_000 }).toBe("?");
  await typeOnPc(page, "REPEAT 36 [RT 10 REPEAT 4 [FD 90 RT 90]]\n");
  await expect.poll(() => graphical(page), { timeout: 20_000 }).toBe(true);
  await page.waitForTimeout(8_000);
  await shot(page, "dos pc logo flower");
  await typeOnPc(page, "BYE\n");
  await expect.poll(() => graphical(page), { timeout: 20_000 }).toBe(false);
  // Logo's goodbye stays on the row the prompt is written over.
  await expect.poll(() => lastRow(page), { timeout: 20_000 }).toMatch(/^C:\\>/);
});

test("Lua: print, an expression, os.exit() (AC93)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "LUA\n");
  await expect.poll(() => lastRow(page), { timeout: 20_000 }).toBe(">");
  await typeOnPc(page, 'print("Hello from Lua")\n');
  await expect.poll(() => screenText(page)).toContain("\nHello from Lua\n");
  await typeOnPc(page, "2 + 3\n");
  await expect.poll(() => screenText(page)).toMatch(/2 \+ 3\n5\n>/);
  await shot(page, "dos pc lua");
  await typeOnPc(page, "os.exit()\n");
  await promptBack(page);
});

test("Euphoria: a file, EX, its line (AC94)", async ({ page }) => {
  await openDosPc(page);
  await commandOnPc(page, 'ECHO puts(1, "Hello from Euphoria\\n") > HELLO.EX');
  await commandOnPc(page, "EX HELLO.EX", 30_000);
  const rows = (await screenRows(page)).filter((r) => r);
  expect(rows.slice(-2)[0]).toBe("Hello from Euphoria");
  await shot(page, "dos pc euphoria");
});

test("REXX: a file, REXX, its line (AC95)", async ({ page }) => {
  await openDosPc(page);
  await commandOnPc(page, 'ECHO say "Hello from REXX" > HELLO.REX');
  await commandOnPc(page, "REXX HELLO.REX", 30_000);
  const rows = (await screenRows(page)).filter((r) => r);
  expect(rows.slice(-2)[0]).toBe("Hello from REXX");
  await shot(page, "dos pc rexx");
});

test("on a phone, Logo's flower from its keyboard (AC96)", async ({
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
    await page.keyboard.type("logo", { delay: 60 });
    await page.keyboard.press("Enter");
    await expect.poll(() => lastRow(page), { timeout: 20_000 }).toBe("?");
    await page.keyboard.type("repeat 36 [rt 10 repeat 4 [fd 90 rt 90]]", {
      delay: 80,
    });
    await page.keyboard.press("Enter");
    await expect.poll(() => graphical(page), { timeout: 20_000 }).toBe(true);
    await page.waitForTimeout(8_000);
    await shot(page, "dos pc logo on a phone");
  } finally {
    await ctx.close();
  }
});
