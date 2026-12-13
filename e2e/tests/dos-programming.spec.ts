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
 * @flow AC97 [done] GCC (DJGPP) on the PC: a one-line hello.c written with ECHO, GCC -o hello.exe hello.c compiles it as C (small letters: a capital .C is C++ to GCC), hello prints its line
 * @flow AC98 [done] Free Pascal on the PC: a one-line HELLO.PAS written with ECHO, FPC HELLO.PAS compiles it, HELLO prints its line
 * @flow AC99 [done] The Free Pascal IDE on the PC: FP HELLO.PAS shows the program in its editor; Ctrl+F9 compiles and runs it; Alt+F5 shows its line on the program's screen; Alt+X leaves
 * @flow AC100 [done] RHIDE on the PC: RHIDE hello.c shows the program in its editor; F9 compiles and links it; Ctrl+F9 runs it, then a box shows the exit code; Enter closes it; Alt+F5 shows the program's line; Alt+X leaves
 * @flow AC101 [done] Bruce's C Compiler on the PC: a one-line hello.c, BCC -Md -o hello.com hello.c makes a .COM program, hello prints its line
 * @flow AC102 [done] NASM on the PC: a seven-line HELLO.ASM written with ECHO, NASM -f bin -o HELLO.COM HELLO.ASM assembles it, HELLO prints its line
 * @flow AC103 [done] The flat assembler on the PC: the same seven lines, FASM HELLO.ASM HELLO.COM, HELLO prints its line
 * @flow AC104 [done] JWasm on the PC: a MASM-style HELLO.ASM, JWASM -bin -FoHELLO.COM HELLO.ASM, HELLO prints its line
 * @flow AC105 [done] TinyASM on the PC: NASM-style lines with 0x numbers and text in double quotes, TINYASM -f bin HELLO.ASM -o HELLO.COM, HELLO prints its line
 * @flow AC106 [done] TinyASM's TEST folder: INVADERS.ASM and PILLMAN.ASM assembled with -dcom_file=1 into .COM programs that start their games in a graphics mode
 * @flow AC107 [done] SQLite on the PC: SQLITE3's prompt; CREATE TABLE, INSERT of two rows, SELECT lists them; .quit leaves
 * @flow AC108 [done] On a phone, TinyASM by its own keyboard: cd to the TEST folder, tinyasm assembles invaders.asm into a .COM, inv starts the game in a graphics mode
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
  pressOnPc,
  promptBack,
  screenRows,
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

/** The text a program printed: the row above the prompt it came back to. */
async function printed(page: Page) {
  const rows = (await screenRows(page)).filter((r) => r);
  return rows.slice(-2)[0];
}

/** Lines written to a file one ECHO at a time, as a person can at the prompt. */
async function echoInto(page: Page, file: string, lines: string[]) {
  for (const [i, line] of lines.entries())
    await commandOnPc(page, `ECHO ${line} ${i ? ">>" : ">"} ${file}`);
}

const DOS_HELLO = (who: string) => [
  "org 100h",
  "mov dx, msg",
  "mov ah, 9",
  "int 21h",
  "mov ax, 4C00h",
  "int 21h",
  `msg db 'Hello from ${who}', 13, 10, '$'`,
];

test("GCC: hello.c, GCC, the program it made (AC97)", async ({ page }) => {
  await openDosPc(page);
  // No #include: a capital .C would be read as C++, where puts is undeclared.
  await commandOnPc(page, 'ECHO main() { puts("Hello from C"); } > hello.c');
  await commandOnPc(page, "GCC -o hello.exe hello.c", 120_000);
  await commandOnPc(page, "hello");
  expect(await printed(page)).toBe("Hello from C");
  await shot(page, "dos pc gcc");
});

test("Free Pascal: HELLO.PAS, FPC, the program it made (AC98)", async ({
  page,
}) => {
  await openDosPc(page);
  await commandOnPc(
    page,
    "ECHO begin WriteLn('Hello from Pascal') end. > HELLO.PAS",
  );
  await commandOnPc(page, "FPC HELLO.PAS", 120_000);
  await commandOnPc(page, "HELLO");
  expect(await printed(page)).toBe("Hello from Pascal");
  await shot(page, "dos pc fpc");
});

test("Free Pascal IDE: Ctrl+F9 runs, Alt+F5 shows it (AC99)", async ({
  page,
}) => {
  await openDosPc(page);
  await commandOnPc(
    page,
    "ECHO begin WriteLn('Hello from Pascal') end. > HELLO.PAS",
  );
  await typeOnPc(page, "FP HELLO.PAS\n");
  await expect
    .poll(() => screenText(page), { timeout: 30_000 })
    .toMatch(/HELLO\.PAS[\s\S]*begin WriteLn\('Hello from Pascal'\) end\./);
  await shot(page, "dos pc fp ide");
  await pressOnPc(page, "Ctrl+F9");
  // The run comes back to the editor; the program's screen keeps its line.
  await page.waitForTimeout(20_000);
  await pressOnPc(page, "Alt+F5");
  await expect
    .poll(() => screenText(page), { timeout: 10_000 })
    .toMatch(/Running "c:\\hello\.exe "\nHello from Pascal/);
  await shot(page, "dos pc fp ide output");
  await pressOnPc(page, "Escape");
  await expect.poll(() => screenText(page)).toContain("Alt+F9 Compile");
  await pressOnPc(page, "Alt+X");
  await promptBack(page);
});

test("RHIDE: Ctrl+F9 builds and runs, Alt+F5 shows it (AC100)", async ({
  page,
}) => {
  await openDosPc(page);
  await commandOnPc(
    page,
    'ECHO main() { puts("Hello from C"); return 0; } > hello.c',
  );
  await typeOnPc(page, "RHIDE hello.c\n");
  await expect
    .poll(() => screenText(page), { timeout: 30_000 })
    .toMatch(
      /c:\/hello\.c[\s\S]*main\(\) \{ puts\("Hello from C"\); return 0; \}/,
    );
  // F9 makes the program; with nothing left to build, Ctrl+F9 runs it.
  // (Straight after a build, Ctrl+F9 sometimes stops before the run.)
  await pressOnPc(page, "F9");
  await expect
    .poll(() => screenText(page), { timeout: 120_000 })
    .toMatch(/Creating: hello\.exe[^\n]*\n[^\n]*no errors/);
  await page.waitForTimeout(2_000);
  await pressOnPc(page, "Ctrl+F9");
  await expect
    .poll(() => screenText(page), { timeout: 30_000 })
    .toContain("Program exit code: 0");
  await shot(page, "dos pc rhide exit code");
  await pressOnPc(page, "Enter");
  await expect.poll(() => screenText(page)).not.toContain("Program exit code");
  await pressOnPc(page, "Alt+F5");
  await expect
    .poll(async () => (await screenRows(page)).includes("Hello from C"), {
      timeout: 10_000,
    })
    .toBe(true);
  await shot(page, "dos pc rhide output");
  await pressOnPc(page, "Escape");
  await expect.poll(() => screenText(page)).toContain("Message Window");
  await pressOnPc(page, "Alt+X");
  // RHIDE leaves its menu bar and status line drawn on the top and bottom
  // rows; the prompt comes back below the program's line.
  await expect
    .poll(async () => (await screenRows(page)).join("\n"), { timeout: 30_000 })
    .toMatch(/\nHello from C\nC:\\>\n/);
});

test("BCC: hello.c into a .COM program (AC101)", async ({ page }) => {
  await openDosPc(page);
  await commandOnPc(
    page,
    'ECHO main() { printf("Hello from BCC\\n"); } > hello.c',
  );
  await commandOnPc(page, "BCC -Md -o hello.com hello.c", 60_000);
  await commandOnPc(page, "hello");
  expect(await printed(page)).toBe("Hello from BCC");
  await shot(page, "dos pc bcc");
});

test("NASM: seven lines into HELLO.COM (AC102)", async ({ page }) => {
  await openDosPc(page);
  await echoInto(page, "HELLO.ASM", DOS_HELLO("NASM"));
  await commandOnPc(page, "NASM -f bin -o HELLO.COM HELLO.ASM");
  await commandOnPc(page, "HELLO");
  expect(await printed(page)).toBe("Hello from NASM");
  await shot(page, "dos pc nasm");
});

test("FASM: the same lines into HELLO.COM (AC103)", async ({ page }) => {
  await openDosPc(page);
  await echoInto(page, "HELLO.ASM", DOS_HELLO("FASM"));
  await commandOnPc(page, "FASM HELLO.ASM HELLO.COM");
  await expect.poll(() => screenText(page)).toMatch(/2 passes, .* 30 bytes\./);
  await commandOnPc(page, "HELLO");
  expect(await printed(page)).toBe("Hello from FASM");
  await shot(page, "dos pc fasm");
});

test("JWasm: MASM-style lines into HELLO.COM (AC104)", async ({ page }) => {
  await openDosPc(page);
  await echoInto(page, "HELLO.ASM", [
    ".model tiny",
    ".code",
    "org 100h",
    "start: mov dx, offset msg",
    "mov ah, 9",
    "int 21h",
    "mov ax, 4C00h",
    "int 21h",
    "msg db 'Hello from JWasm', 13, 10, '$'",
    "end start",
  ]);
  await commandOnPc(page, "JWASM -bin -FoHELLO.COM HELLO.ASM");
  await expect.poll(() => screenText(page)).toContain("0 warnings, 0 errors");
  await commandOnPc(page, "HELLO");
  expect(await printed(page)).toBe("Hello from JWasm");
  await shot(page, "dos pc jwasm");
});

test("TinyASM: 0x numbers, double quotes, HELLO.COM (AC105)", async ({
  page,
}) => {
  await openDosPc(page);
  await echoInto(page, "HELLO.ASM", [
    "org 0x100",
    "mov dx, msg",
    "mov ah, 9",
    "int 0x21",
    "mov ax, 0x4c00",
    "int 0x21",
    'msg: db "Hello from TinyASM", 13, 10, "$"',
  ]);
  await commandOnPc(page, "TINYASM -f bin HELLO.ASM -o HELLO.COM");
  await commandOnPc(page, "HELLO");
  expect(await printed(page)).toBe("Hello from TinyASM");
  await shot(page, "dos pc tinyasm");
});

for (const game of ["invaders", "pillman"]) {
  test(`TinyASM's TEST folder: ${game} as a .COM (AC106)`, async ({ page }) => {
    await openDosPc(page);
    await commandOnPc(page, "CD \\DEVEL\\TINYASM\\TEST");
    const com = game.slice(0, 3);
    await commandOnPc(
      page,
      `tinyasm -f bin ${game}.asm -o ${com}.com -dcom_file=1`,
    );
    await typeOnPc(page, `${com}\n`);
    await expect.poll(() => graphical(page), { timeout: 20_000 }).toBe(true);
    await page.waitForTimeout(3_000);
    await shot(page, `dos pc tinyasm ${game}`);
  });
}

test("SQLite: a table, two rows, SELECT, .quit (AC107)", async ({ page }) => {
  await openDosPc(page);
  await typeOnPc(page, "SQLITE3\n");
  await expect.poll(() => lastRow(page), { timeout: 30_000 }).toBe("sqlite>");
  await typeOnPc(page, "CREATE TABLE games(name, year);\n", 60);
  await typeOnPc(
    page,
    "INSERT INTO games VALUES('Zork', 1980), ('NetHack', 1987);\n",
    60,
  );
  await typeOnPc(page, "SELECT * FROM games;\n", 60);
  await expect
    .poll(() => screenText(page))
    .toMatch(/SELECT \* FROM games;\nZork\|1980\nNetHack\|1987\nsqlite>/);
  await shot(page, "dos pc sqlite");
  await typeOnPc(page, ".quit\n");
  await promptBack(page);
});

test("on a phone, TinyASM assembles Invaders from its keyboard (AC108)", async ({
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
    await typeOnPhone(page, "cd \\devel\\tinyasm\\test\n");
    await promptBack(page);
    await typeOnPhone(
      page,
      "tinyasm -f bin invaders.asm -o inv.com -dcom_file=1\n",
      // The pace the Short films at.
      30,
    );
    await promptBack(page);
    // The shifted _ came through: the line asks for a .COM program.
    expect(await screenText(page)).toContain("-o inv.com -dcom_file=1\n");
    await typeOnPhone(page, "inv\n");
    await expect.poll(() => graphical(page), { timeout: 20_000 }).toBe(true);
    await page.waitForTimeout(3_000);
    await shot(page, "dos pc tinyasm invaders on a phone");
  } finally {
    await ctx.close();
  }
});
