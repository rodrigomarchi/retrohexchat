/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC178 [done] The PDP-11 boots the system its System list names and logs in as root: 2.11BSD's uname names 2.11 BSD UNIX on a pdp11, and Unix V5's date is in 1975; Restart asks once, then boots the system again
 * @flow AC179 [done] 2.11BSD's word games answer their sheets: Adventure's lamp is taken inside the building, Zork's score is out of 560, and Star Trek starts after Enter, s, n and a password, lists its commands on ? and scans the sector on srscan; Ctrl+C brings back the shell
 * @flow AC180 [done] 2.11BSD's screen and card games answer their sheets: Robots' l steps the player right and two robots that collide leave a junk heap and score 10; Sail lists 32 scenarios numbered 0 to 31 and takes a ship, a name and the first broadsides; Mille Bornes wants p before a card is used; Backgammon asks for rules, instructions and a colour, then rolls on Enter; banner -w fits 80 columns; quiz runs by its full path
 * @flow AC181 [done] Unix V5's keys: the Backspace key sends DEL and stops Moo (Ctrl+C does not), # rubs out a letter and @ the whole line; Cubic answers a move of three digits; ed prints lines 1 to 3
 * @flow AC182 [done] 2.11BSD's tools answer their sheets: cc compiles and runs /hello.c, bc works out 2^64, vi saves a file, man pages and quits on q, cal prints 1975
 * @flow AC183 [done] On a phone held upright the PDP-11's console keeps readable letters and says to turn the phone for full-screen games; its keyboard types into a field of the page's own: a word sent whole, a word composed letter by letter with one taken back, and Enter all reach Unix; on Unix V5 the phone's Backspace stops a program
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 *
 * The PDP-11 is the static host's (PDP11_PC_BASE overrides it). Every step is
 * proved by what Unix or the program prints, read from the console.
 */
import { expect, Page, test } from "@playwright/test";
import {
  clearConsole,
  crashTwoRobots,
  expectShell,
  openPdp11Pc,
  pressKey,
  robotsScore,
  run,
  screenLines,
  screenText,
  typeKeys,
  typeLine,
  waitForText,
} from "../helpers/pdp11Pc";
import { shot } from "../helpers/screenshots";

test.describe.configure({ timeout: 6 * 60_000 });

/** Where the player's @ stands on Robots' board (not the legend's "@:  you"). */
async function robotsPlayer(page: Page): Promise<number> {
  for (const line of await screenLines(page)) {
    const at = line.search(/@(?!:)/);
    if (at >= 0 && line.startsWith("|")) return at;
  }
  return -1;
}

test("the PDP-11 boots the system it is asked for and logs in as root (AC178)", async ({
  page,
}) => {
  await openPdp11Pc(page, "bsd211");
  await run(page, "uname -a", /2\.11 BSD UNIX.*pdp11/);
  await expect(page.locator("#system")).toHaveValue("bsd211");
  await shot(page, "pdp11-pc-bsd-uname");

  await openPdp11Pc(page, "v5");
  await expect(page.locator("#system")).toHaveValue("v5");
  await run(page, "date", /1975/);
  await shot(page, "pdp11-pc-v5-date");

  const restart = page.locator("#restart");
  await restart.click();
  await expect(restart).toContainText("Click again to restart");
  await expect(page.locator("#system")).toHaveValue("v5");
  await Promise.all([page.waitForEvent("load"), restart.click()]);
  await page.waitForFunction(() => (window as any).rhcPdp11, null, {
    timeout: 60_000,
  });
  await page.evaluate(() => (window as any).rhcPdp11.ready, null);
  await expect(page.locator("#system")).toHaveValue("v5");
  await expectShell(page);
});

test("Adventure, Zork and Star Trek answer their sheets' words (AC179)", async ({
  page,
}) => {
  await openPdp11Pc(page, "bsd211");

  await run(page, "/usr/games/adventure", "Would you like instructions?");
  await typeLine(page, "no");
  await waitForText(page, "end of a road before a small brick building");
  await typeLine(page, "e");
  await waitForText(page, "brass lamp");
  await typeLine(page, "take lamp");
  await typeLine(page, "inventory");
  await waitForText(page, "Brass lantern");
  await shot(page, "pdp11-pc-adventure-lamp");
  await typeLine(page, "quit");
  await waitForText(page, "really want to quit");
  await typeLine(page, "yes");
  await waitForText(page, /You scored \d+ out of a possible 350/);
  await expectShell(page);

  await run(page, "/usr/games/zork", /white house/, 60_000);
  await typeLine(page, "open mailbox");
  await waitForText(page, "leaflet");
  await typeLine(page, "score");
  await waitForText(page, "[total of 560 points]");
  await shot(page, "pdp11-pc-zork-score");
  await typeLine(page, "quit");
  await waitForText(page, "leave the game?");
  await typeLine(page, "y");
  await expectShell(page);

  await run(page, "/usr/games/trek", "Press return to continue.");
  await pressKey(page, "Enter");
  await waitForText(page, "What length game:");
  await typeLine(page, "s");
  await waitForText(page, "What skill game:");
  await typeLine(page, "n");
  await waitForText(page, "Enter a password:");
  await typeLine(page, "x");
  await waitForText(page, /\d+ Klingons/);
  await typeLine(page, "?");
  await waitForText(page, "srscan");
  await clearConsole(page);
  await typeLine(page, "srscan");
  await waitForText(page, "Short range sensor scan");
  await shot(page, "pdp11-pc-trek-srscan");
  await pressKey(page, "Control+c");
  await expectShell(page);
});

test("Robots, Sail, Mille Bornes, Backgammon, banner and quiz answer their sheets (AC180)", async ({
  page,
}) => {
  await openPdp11Pc(page, "bsd211");

  await run(page, "/usr/games/robots", "Score:");
  const before = await robotsPlayer(page);
  expect(before).toBeGreaterThan(0);
  await typeKeys(page, "l");
  await expect.poll(() => robotsPlayer(page)).toBe(before + 1);
  await shot(page, "pdp11-pc-robots-step");
  // Standing still, two robots run into each other: a junk heap and 10 points.
  await crashTwoRobots(page, 300);
  expect(await robotsScore(page)).toBeGreaterThanOrEqual(10);
  expect(
    (await screenLines(page)).some(
      (l) => l.startsWith("|") && /\*(?!:)/.test(l),
    ),
  ).toBe(true);
  await shot(page, "pdp11-pc-robots-crash");
  await typeKeys(page, "q");
  await waitForText(page, "Really quit?");
  await typeKeys(page, "y");
  await expectShell(page);

  await run(page, "/usr/games/sail", "Scenario number?");
  const scenarios = (await screenText(page)).match(/^\s+\d+\):/gm) ?? [];
  expect(scenarios.length).toBe(32);
  expect(await screenText(page)).toContain("0):");
  expect(await screenText(page)).toContain("31):");
  await typeLine(page, "0");
  await waitForText(page, "Which ship (0-1)?");
  await typeLine(page, "0");
  await waitForText(page, "Your name, Captain?");
  await typeLine(page, "Ada");
  await waitForText(page, "Initial broadside left");
  await typeLine(page, "r");
  await typeLine(page, "r");
  await waitForText(page, "Captain Ada assuming command", 60_000);
  await shot(page, "pdp11-pc-sail");
  await pressKey(page, "Control+c");
  await expectShell(page);

  await run(page, "/usr/games/mille", "p: pick");
  await typeKeys(page, "u6");
  await pressKey(page, "Enter");
  await waitForText(page, "must pick first");
  await typeKeys(page, "p");
  // The picked card fills the hand's P slot.
  await waitForText(page, /^P \S/m);
  await shot(page, "pdp11-pc-mille-picked");
  await typeKeys(page, "q");
  await typeKeys(page, "y");
  await expectShell(page);

  await run(
    page,
    "/usr/games/backgammon",
    "Do you want the rules of the game?",
  );
  await typeLine(page, "n");
  await waitForText(page, "Do you need instructions for this program?");
  await typeKeys(page, "n");
  await waitForText(page, "Enter 'r' to play red");
  await typeKeys(page, "r");
  await waitForText(page, "Player is red, computer is white.");
  // The first turn goes to the higher opening die: when it is red's, its roll
  // is dealt at once; otherwise white moves and Enter rolls for red.
  await waitForText(page, /Red's roll:\s+\d \d|^Red\s*$/m);
  if (!/Red's roll:/.test(await screenText(page))) {
    await pressKey(page, "Enter");
    await waitForText(page, /Red rolls \d \d\./);
  }
  await shot(page, "pdp11-pc-backgammon-roll");
  await pressKey(page, "Control+c");
  await pressKey(page, "Enter");
  await expectShell(page);

  await run(page, "/usr/games/banner -w RETRO", /#{10,}/);
  await expect
    .poll(async () => (await screenText(page)).trimEnd().endsWith("#"))
    .toBe(true);
  const widest = Math.max(
    ...(await screenLines(page)).map((l) => l.trimEnd().length),
  );
  expect(widest).toBeLessThanOrEqual(80);
  await shot(page, "pdp11-pc-banner");

  await run(
    page,
    "/usr/games/quiz state capital",
    /^[A-Z][a-z]+( [A-Z][a-z]+)*$/m,
  );
  await pressKey(page, "Control+c");
  await waitForText(page, /Rights \d+, wrongs \d+/);
  await expectShell(page);
});

test("Unix V5's Backspace stops a program, # and @ correct a line, Cubic and ed answer (AC181)", async ({
  page,
}) => {
  await openPdp11Pc(page, "v5");

  await run(page, "/usr/games/moo", "new game");
  await typeLine(page, "1234");
  await waitForText(page, /\d bulls?; \d cows?/);
  // Ctrl+C is no interrupt on the Fifth Edition: Moo reads it as a guess.
  await pressKey(page, "Control+c");
  await typeLine(page, "");
  await waitForText(page, "bad guess");
  await shot(page, "pdp11-pc-v5-moo");
  await pressKey(page, "Backspace");
  await expectShell(page);

  await clearConsole(page);
  await typeLine(page, "ecc#ho hi");
  await waitForText(page, /^hi$/m);
  await clearConsole(page);
  await typeLine(page, "xyz@echo kill");
  await waitForText(page, /^kill$/m);

  await run(page, "/usr/games/cubic", "Type y to move first:");
  await typeLine(page, "y");
  await typeLine(page, "111");
  await waitForText(page, /^111\n[1-4]{3}$/m);
  await shot(page, "pdp11-pc-v5-cubic");
  await pressKey(page, "Backspace");
  await expectShell(page);

  await run(page, "ed /etc/passwd", /^\d+$/m);
  await typeLine(page, "1,3p");
  await waitForText(page, "root::0:1");
  await typeLine(page, "q");
  await expectShell(page);
});

test("cc, bc, vi, man and cal answer their sheets (AC182)", async ({
  page,
}) => {
  await openPdp11Pc(page, "bsd211");

  await run(page, "cc /hello.c && ./a.out", /^Hello world$/m, 60_000);
  await run(page, "cat /hello.c", 'printf("Hello world\\n");');
  await shot(page, "pdp11-pc-cc");

  await clearConsole(page);
  await typeLine(page, "bc");
  await typeLine(page, "2^64");
  await waitForText(page, "18446744073709551616");
  await typeLine(page, "quit");
  await expectShell(page);

  await run(page, "vi /tmp/note", '"/tmp/note"');
  await typeKeys(page, "iHello from vi");
  await pressKey(page, "Escape");
  await typeLine(page, ":wq");
  await expectShell(page);
  await run(page, "cat /tmp/note", /^Hello from vi$/m);

  await run(page, "man ls", "--More--");
  await typeKeys(page, " ");
  await typeKeys(page, "q");
  await expectShell(page);

  await run(page, "cal 1975", /^\s+1975$/m);
  await shot(page, "pdp11-pc-cal");
});

test("on a phone the keyboard types into the page's own field (AC183)", async ({
  browser,
}) => {
  const ctx = await browser.newContext({
    viewport: { width: 412, height: 915 },
    deviceScaleFactor: 2.6,
    isMobile: true,
    hasTouch: true,
  });
  const page = await ctx.newPage();
  try {
    await openPdp11Pc(page, "bsd211");
    await page.locator("#tty0_textarea").tap();
    await expect(page.locator("#phone_keys")).toBeFocused();
    // Held upright, the console's letters stay readable (80 columns would be ~7 px).
    const letters = await page
      .locator("#tty0_textarea")
      .evaluate((el) => parseFloat(getComputedStyle(el).fontSize));
    expect(letters).toBeGreaterThanOrEqual(11);
    await expect(page.locator(".hint-touch")).toContainText(
      "turn the phone sideways for full-screen games",
    );
    await expect(page.locator("#tty0_textarea")).toHaveJSProperty(
      "readOnly",
      true,
    );
    const cdp = await ctx.newCDPSession(page);
    const enter = async () => {
      for (const type of ["keyDown", "keyUp"] as const)
        await cdp.send("Input.dispatchKeyEvent", {
          type,
          key: "Enter",
          code: "Enter",
          windowsVirtualKeyCode: 13,
          ...(type === "keyDown" ? { text: "\r" } : {}),
        });
    };

    // Android's keyboard commits whole words and names no key for them.
    await clearConsole(page);
    await cdp.send("Input.insertText", { text: "echo ONE" });
    await enter();
    await waitForText(page, /^ONE$/m);

    // A word composed letter by letter, one letter taken back, then committed.
    await clearConsole(page);
    for (const word of ["e", "ec", "ech", "echx", "ech", "echo"]) {
      await cdp.send("Input.imeSetComposition", {
        text: word,
        selectionStart: word.length,
        selectionEnd: word.length,
      });
    }
    await cdp.send("Input.insertText", { text: "echo" });
    await cdp.send("Input.insertText", { text: " TWO" });
    await enter();
    await waitForText(page, /^TWO$/m);
    expect(await screenText(page)).not.toMatch(/echx|echoecho/);
    await shot(page, "pdp11-pc-phone-typed");

    // On Unix V5 the phone's Backspace sends DEL and stops a program.
    await openPdp11Pc(page, "v5");
    await page.locator("#tty0_textarea").tap();
    await clearConsole(page);
    await cdp.send("Input.insertText", { text: "/usr/games/moo" });
    await enter();
    await waitForText(page, "new game");
    for (const type of ["keyDown", "keyUp"] as const)
      await cdp.send("Input.dispatchKeyEvent", {
        type,
        key: "Backspace",
        code: "Backspace",
        windowsVirtualKeyCode: 8,
      });
    await waitForText(page, /\n#\s*$/);
    await shot(page, "pdp11-pc-phone-v5-interrupt");
  } finally {
    await ctx.close();
  }
});
