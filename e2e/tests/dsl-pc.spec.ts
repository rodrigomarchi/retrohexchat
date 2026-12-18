/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC173 [done] The DSL PC boots Damn Small Linux's own CD: its boot prompt waits and Enter skips it; the session opens Dillo on Getting Started, which Alt+F4 closes, leaving the desktop's icons; the DSL button raises the menu, and Alt+F1 raises it at the top left
 * @flow AC174 [done] DSL's games open from Menu ▸ Games: Minesweeper's 1 picks the easy field (its mine counter changes), a left click uncovers a square and a right click flags one (the counter drops); Mastermind's O Y G B fill the guess with orange, yellow, green and blue, and Enter scores it
 * @flow AC175 [done] DSL's apps open from their menus: Ted's File ▸ New starts a document and Ctrl+B writes in bold; Siag works out =A1+A2; Control Panel's Backgrounds puts a new picture on the desktop
 * @flow AC176 [done] DSL's sound: XMMS cannot open the sound card until a terminal (Ctrl+Alt+Enter) loads its driver with the command its sheet gives; then X plays its test tone, C pauses it and V stops it, measured as sound reaching the PC's Sound Blaster
 * @flow AC177 [done] On a phone the DSL PC's screen is a touchpad: a tap on the desktop opens the menu where the pointer is, and a finger dragged across the screen moves the pointer (the next tap opens the menu further along); Restart on the page asks once, then boots the CD again
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 *
 * The PC is the static host's (DSL_PC_BASE overrides it). Its screen is a
 * picture: each step is proved by the program's own counter, colours or
 * output, and shot. Every test boots the CD afresh (one to two minutes).
 */
import { expect, Page, test } from "@playwright/test";
import {
  countSound,
  DSL,
  DSL_PC_BASE,
  keyOn,
  MENU_AREA,
  menuOnScreen,
  openDslPc,
  openProgram,
  Point,
  programOnDslTaskbar,
  raiseMenu,
  SOUND_DRIVER,
  soundSince,
  typeSlowly,
  waitForDillo,
  waitForDsl,
  whatOpensBy,
  windowOpenedBy,
} from "../helpers/dslPc";
import {
  changedSince,
  clickOn,
  fingerStroke,
  fingerTap,
  pixelsOn,
  pointOn,
  pressOn,
  Region,
  regionOn,
  rightClickOn,
  waitForV86,
} from "../helpers/v86Desktop";
import { shot } from "../helpers/screenshots";

test.describe.configure({ timeout: 8 * 60_000 });

const screen = (page: Page) => page.locator("#screen_container canvas");

/** A point inside a window, and a region of it, from its top-left corner. */
const at = (corner: Point, dx: number, dy: number): Point => ({
  x: corner.x + dx,
  y: corner.y + dy,
});
const box = (
  corner: Point,
  dx: number,
  dy: number,
  w: number,
  h: number,
): Region => ({
  x: corner.x + dx,
  y: corner.y + dy,
  w,
  h,
});

/** Colours a program draws with, as tests on a pixel's red, green and blue. */
const COLOURS = {
  grey: "Math.abs(r - g) < 12 && Math.abs(g - b) < 12 && r > 120 && r < 200",
  flagBlue: "b > 150 && r < 80 && g < 80",
  mineRed: "r > 200 && g < 60 && b < 60",
  orange: "r > 200 && g > 90 && g < 190 && b < 80",
  yellow: "r > 200 && g > 200 && b < 80",
  green: "g > 180 && r < 100 && b < 100",
  blue: "b > 180 && r < 100 && g < 140",
  ink: "r < 90 && g < 90 && b < 90",
  // The desktop's own brown, behind the windows.
  desktopBrown: "r > 105 && r < 140 && g > 65 && g < 95 && b > 40 && b < 70",
};

/** How many of a region's pixels pass a colour test. */
async function pixelsLike(
  page: Page,
  region: Region,
  colour: string,
): Promise<number> {
  const data = await pixelsOn(page, region);
  const like = new Function("r", "g", "b", `return ${colour};`) as (
    r: number,
    g: number,
    b: number,
  ) => boolean;
  let n = 0;
  for (let i = 0; i < data.length; i += 4)
    if (like(data[i], data[i + 1], data[i + 2])) n++;
  return n;
}

/** The ink of each word on a line of text, left to right: runs of inked columns split by blank ones. */
async function wordsInk(page: Page, line: Region): Promise<number[]> {
  const data = await pixelsOn(page, line);
  const words: number[] = [];
  let run = 0;
  let gap = 0;
  for (let col = 0; col < line.w; col++) {
    let ink = 0;
    for (let row = 0; row < line.h; row++) {
      const i = (row * line.w + col) * 4;
      if (data[i] < 90 && data[i + 1] < 90 && data[i + 2] < 90) ink++;
    }
    if (ink === 0) {
      gap++;
      continue;
    }
    // Letters sit a column apart; a space is three or more.
    if (gap >= 3 && run > 0) {
      words.push(run);
      run = 0;
    }
    run += ink;
    gap = 0;
  }
  if (run > 0) words.push(run);
  return words;
}

/** Escape (or Q) quits an Ace of Penguins game: its button leaves the taskbar. */
async function quitGame(page: Page) {
  await keyOn(page, "Escape");
  await expect
    .poll(() => programOnDslTaskbar(page), { timeout: 15_000 })
    .toBe(false);
}

test("the CD boots past its prompt to Getting Started, then the desktop and its menu (AC173)", async ({
  page,
}) => {
  await page.goto(DSL_PC_BASE + "index.html");
  await waitForV86(page, "rhcDsl");
  // The boot prompt: DSL's text on a black screen, waiting.
  await expect
    .poll(
      async () =>
        (await regionOn(page, { x: 0, y: 0, w: 1024, h: 768 })).spread,
      { timeout: 60_000 },
    )
    .toBeGreaterThan(2);
  await page.waitForTimeout(3000);
  await shot(screen(page), "dsl pc boot prompt");
  await pressOn(page, "Enter");
  await waitForDillo(page);
  await shot(screen(page), "dsl pc getting started");
  await waitForDsl(page);
  await shot(screen(page), "dsl pc desktop");

  // The DSL button raises the menu over the bottom left; Escape closes it.
  const menu = MENU_AREA;
  const before = await pixelsOn(page, menu);
  await raiseMenu(page);
  await shot(screen(page), "dsl pc menu");
  await keyOn(page, "Escape");
  await expect
    .poll(() => changedSince(page, before, menu), { timeout: 10_000 })
    .toBeLessThan(0.05);

  // Alt+F1 raises the same menu at the screen's top left.
  await pointOn(page, { x: 600, y: 400 });
  const top: Region = { x: 4, y: 4, w: 110, h: 200 };
  const empty = await pixelsOn(page, top);
  await keyOn(page, "Alt+F1");
  await expect
    .poll(() => changedSince(page, empty, top), { timeout: 10_000 })
    .toBeGreaterThan(0.3);
  await shot(screen(page), "dsl pc menu alt f1");
  await keyOn(page, "Escape");
});

test("Minesweeper and Mastermind play from Menu ▸ Games (AC174)", async ({
  page,
}) => {
  await openDslPc(page);

  const mines = await openProgram(page, "minesweeper");
  // Its mine counter at the top left; the easy field's squares, 48 px apart.
  const counter = box(mines, 16, 22, 48, 22);
  const square = (col: number, row: number) =>
    at(mines, 33 + col * 48, 72 + row * 48);
  const cell = (p: Point): Region => ({
    x: p.x - 12,
    y: p.y - 12,
    w: 24,
    h: 24,
  });
  const hard = await pixelsOn(page, counter);
  await typeSlowly(page, "1");
  await expect
    .poll(() => changedSince(page, hard, counter), { timeout: 10_000 })
    .toBeGreaterThan(0.05);
  await shot(screen(page), "dsl pc minesweeper easy");

  // A left click uncovers a square: its grey goes. The field is random: a mine (its square turns
  // red) ends the game, and F2 deals a new one, as a player would.
  const uncovered = square(7, 7);
  for (let tries = 0; ; tries++) {
    expect(
      await pixelsLike(page, cell(uncovered), COLOURS.grey),
    ).toBeGreaterThan(300);
    await clickOn(page, uncovered);
    await expect
      .poll(() => pixelsLike(page, cell(uncovered), COLOURS.grey), {
        timeout: 10_000,
      })
      .toBeLessThan(200);
    if ((await pixelsLike(page, cell(uncovered), COLOURS.mineRed)) < 50) break;
    expect(tries).toBeLessThan(6);
    await keyOn(page, "F2");
    await page.waitForTimeout(1500);
  }

  // A right click flags a square still covered (the field is random), and the mine counter drops by one.
  let flagged = square(0, 0);
  for (let i = 0; i < 64; i++) {
    const candidate = square(i % 8, Math.floor(i / 8));
    if ((await pixelsLike(page, cell(candidate), COLOURS.grey)) > 300) {
      flagged = candidate;
      break;
    }
  }
  const left = await pixelsOn(page, counter);
  await rightClickOn(page, flagged);
  await expect
    .poll(() => pixelsLike(page, cell(flagged), COLOURS.flagBlue), {
      timeout: 10_000,
    })
    .toBeGreaterThan(10);
  // 6 to 5: one digit, a few of its segments.
  await expect
    .poll(() => changedSince(page, left, counter), { timeout: 10_000 })
    .toBeGreaterThan(0.004);
  await shot(screen(page), "dsl pc minesweeper flag");
  await quitGame(page);

  const board = await openProgram(page, "mastermind");
  // The first key takes the splash off; the guess row is at the bottom, its score pegs to the right.
  await typeSlowly(page, " ");
  const guess = (n: number): Region => box(board, 82 + n * 20, 216, 12, 12);
  await typeSlowly(page, "oygb", 300);
  for (const [n, colour] of [
    COLOURS.orange,
    COLOURS.yellow,
    COLOURS.green,
    COLOURS.blue,
  ].entries())
    await expect
      .poll(() => pixelsLike(page, guess(n), colour), { timeout: 10_000 })
      .toBeGreaterThan(40);
  const pegs = box(board, 180, 214, 50, 16);
  const unscored = await pixelsOn(page, pegs);
  await keyOn(page, "Enter");
  await expect
    .poll(() => changedSince(page, unscored, pegs), { timeout: 10_000 })
    .toBeGreaterThan(0.03);
  await shot(screen(page), "dsl pc mastermind scored");
  await quitGame(page);
});

test("Ted writes in bold, Siag adds, Backgrounds changes the desktop (AC175)", async ({
  page,
}) => {
  await openDslPc(page);

  // Ted opens on its picture; File ▸ New opens a document.
  const ted = await openProgram(page, "ted");
  await clickOn(page, at(ted, 29, 31));
  await page.waitForTimeout(1200);
  const docTop = await windowOpenedBy(
    page,
    () => clickOn(page, at(ted, 25, 53)),
    5000,
  );
  await clickOn(page, at(docTop, 300, 180));
  // The same word twice, the second in bold: it takes more ink.
  await typeSlowly(page, "Damn ");
  await keyOn(page, "Ctrl+B");
  await typeSlowly(page, "Damn");
  // The pointer, an I-beam over the page, is ink too: it goes to the taskbar.
  await pointOn(page, DSL.rest);
  await page.waitForTimeout(1500);
  const line = box(docTop, 100, 168, 300, 26);
  await expect
    .poll(async () => (await wordsInk(page, line)).length, { timeout: 10_000 })
    .toBe(2);
  const [plain, bold] = await wordsInk(page, line);
  expect(bold).toBeGreaterThan(plain * 1.2);
  await shot(screen(page), "dsl pc ted bold");
  // Ted asks before it closes a changed document: No; then its picture window closes too.
  const tedAsks = await windowOpenedBy(page, () => keyOn(page, "Alt+F4"), 2000);
  await clickOn(page, at(tedAsks, 168, 78));
  await page.waitForTimeout(2000);
  await keyOn(page, "Alt+F4");
  await expect
    .poll(() => programOnDslTaskbar(page), { timeout: 15_000 })
    .toBe(false);

  // Siag: 5 in A1, 0 in A2, =A1+A2 in A3: A3 then shows what A1 shows.
  const siag = await openProgram(page, "siag");
  const cellBox = (row: number) => box(siag, 56, 156 + row * 20, 60, 14);
  for (const entry of ["5", "0", "=A1+A2"]) {
    await typeSlowly(page, entry);
    await keyOn(page, "Enter");
    await page.waitForTimeout(800);
    await keyOn(page, "ArrowDown");
    await page.waitForTimeout(600);
  }
  await page.waitForTimeout(1500);
  const a1 = await pixelsOn(page, cellBox(0));
  expect(await pixelsLike(page, cellBox(0), COLOURS.ink)).toBeGreaterThan(5);
  expect(await changedSince(page, a1, cellBox(2))).toBe(0);
  await shot(screen(page), "dsl pc siag sum");
  // Control Panel ▸ Backgrounds ▸ dsl.jpg ▸ TryIt: the desktop's brown gives way to the picture.
  const panel = await openProgram(page, "cpanel");
  // The selector opens in the window manager's next cascade place, just below and right of the panel.
  await clickOn(page, at(panel, 356, 39));
  await page.waitForTimeout(4000);
  const selector = at(panel, 20, 21);
  const desktop: Region = { x: 880, y: 560, w: 140, h: 170 };
  expect(await pixelsLike(page, desktop, COLOURS.desktopBrown)).toBeGreaterThan(
    20000,
  );
  // dsl.jpg, the list's third row, is picked (a click the new window misses is clicked again)…
  const dslJpg = at(selector, 27, 57);
  const row: Region = { x: dslJpg.x, y: dslJpg.y - 4, w: 120, h: 8 };
  await expect(async () => {
    await clickOn(page, dslJpg);
    await expect
      .poll(() => pixelsLike(page, row, "b > 100 && r < 60 && g < 60"), {
        timeout: 3000,
      })
      .toBeGreaterThan(200);
  }).toPass({ timeout: 20_000 });
  // …and TryIt puts it on the desktop.
  await expect(async () => {
    await clickOn(page, at(selector, 118, 242));
    await expect
      .poll(() => pixelsLike(page, desktop, COLOURS.desktopBrown), {
        timeout: 8000,
      })
      .toBeLessThan(2000);
  }).toPass({ timeout: 40_000 });
  await shot(screen(page), "dsl pc new background");
});

test("XMMS plays once a terminal loads the sound driver (AC176)", async ({
  page,
}) => {
  await openDslPc(page);
  const xmms = await openProgram(page, "xmms");
  await shot(screen(page), "dsl pc xmms open");
  // A click on its title bar gives it the keyboard (its display holds the volume slider).
  const focusPlayer = () => clickOn(page, at(xmms, 120, 20));

  // No driver: X brings XMMS's "Couldn't open audio", and no sound.
  await countSound(page);
  await focusPlayer();
  const alert = await windowOpenedBy(page, () => typeSlowly(page, "x"), 3000);
  // The alert is a new window, over the desktop's top left.
  expect(alert.x).toBeLessThan(400);
  expect(await soundSince(page)).toBe(0);
  await shot(screen(page), "dsl pc xmms no audio");
  // Enter presses its ok button: the alert closes, its patch of the screen changes again.
  const alertArea: Region = {
    x: alert.x + 20,
    y: alert.y + 30,
    w: 240,
    h: 120,
  };
  const alertUp = await pixelsOn(page, alertArea);
  await keyOn(page, "Enter");
  await expect
    .poll(() => changedSince(page, alertUp, alertArea), { timeout: 10_000 })
    .toBeGreaterThan(0.3);
  await page.waitForTimeout(1500);

  // The driver, loaded in a terminal as the sheet says.
  await keyOn(page, "Ctrl+Alt+Enter");
  await page.waitForTimeout(4000);
  await typeSlowly(page, SOUND_DRIVER + "\n", 40);
  await page.waitForTimeout(8000);
  await shot(screen(page), "dsl pc sound driver");
  await typeSlowly(page, "exit\n");
  await page.waitForTimeout(2000);

  // X plays the test tone, C pauses it, C again goes on, V stops it.
  await focusPlayer();
  await countSound(page);
  await typeSlowly(page, "x");
  await expect
    .poll(() => soundSince(page), { timeout: 10_000 })
    .toBeGreaterThan(100);
  await shot(screen(page), "dsl pc xmms playing");
  const quiet = async () => {
    await page.waitForTimeout(1000);
    await countSound(page);
    await page.waitForTimeout(2000);
    return soundSince(page);
  };
  await typeSlowly(page, "c");
  expect(await quiet()).toBe(0);
  await typeSlowly(page, "c");
  await expect
    .poll(() => soundSince(page), { timeout: 10_000 })
    .toBeGreaterThan(100);
  await typeSlowly(page, "v");
  expect(await quiet()).toBe(0);
});

test("on a phone a finger drives the pointer and a tap opens the menu (AC177)", async ({
  browser,
}) => {
  const ctx = await browser.newContext({
    viewport: { width: 360, height: 640 },
    deviceScaleFactor: 2,
    isMobile: true,
    hasTouch: true,
  });
  const page = await ctx.newPage();
  try {
    await openDslPc(page);
    await expect(page.locator(".hint-touch")).toContainText(
      "Drag a finger to move the pointer; tap to click",
    );
    // The pointer rests on the taskbar: a finger dragged upwards takes it onto the desktop
    // (short strokes: a phone shows the PC's screen less than 300 px high).
    for (let i = 0; i < 4; i++) await fingerStroke(page, 0, -80);
    // A tap there clicks: DSL's menu opens where the pointer is (a tap X misses is tapped again,
    // as a person would).
    const tapForMenu = async () => {
      await expect(async () => {
        if (!(await menuOnScreen(page))) await fingerTap(page, 120);
        await expect
          .poll(() => menuOnScreen(page), { timeout: 3000 })
          .not.toBeNull();
      }).toPass({ timeout: 20_000 });
      return (await menuOnScreen(page))!;
    };
    const first = await tapForMenu();
    expect(first.y).toBeLessThan(600);
    await shot(page, "dsl pc menu on a phone");
    await keyOn(page, "Escape");
    await expect.poll(() => menuOnScreen(page), { timeout: 5000 }).toBeNull();
    // A finger dragged to the left takes the pointer along: the next tap's menu opens further left.
    await fingerStroke(page, -200, 0);
    const second = await tapForMenu();
    expect(second.x).toBeLessThan(first.x - 120);
    await shot(page, "dsl pc menu further left on a phone");
    await keyOn(page, "Escape");
  } finally {
    await ctx.close();
  }
});

test("Restart asks once, then boots the CD again (AC177)", async ({ page }) => {
  await openDslPc(page);
  await openProgram(page, "solitaire");
  const restart = page.locator("#restart");
  await restart.click();
  await expect(restart).toContainText("Click again to restart");
  await restart.click();
  await waitForV86(page, "rhcDsl");
  await page.waitForTimeout(3000);
  await pressOn(page, "Enter");
  await waitForDsl(page);
  expect(await programOnDslTaskbar(page)).toBe(false);
  await shot(screen(page), "dsl pc restarted");
});
