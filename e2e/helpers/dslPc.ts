/**
 * The DSL PC itself, as a person drives it in its tab: the page on the static
 * host (or ../retro-wasm-builder's `make serve`, with DSL_PC_BASE), v86
 * booting Damn Small Linux 4.11 RC2's own CD to a 1024x768 desktop. The
 * driving is v86's, shared with the other graphical PCs (`v86Desktop.ts`);
 * this file knows where DSL keeps its things.
 *
 * The CD's boot prompt waits half a minute (Enter skips it); the session then
 * opens Dillo on DSL's Getting Started page, over the desktop. Programs are
 * opened from the menu the DSL button raises, as their sheets say: each step
 * of a path is hovered (its submenu opens), and the last one clicked.
 */
import { expect, Page } from "@playwright/test";
import {
  changedSince,
  clickOn,
  holdOn,
  pixelsOn,
  pointOn,
  pressOn,
  regionOn,
  Region,
  waitForV86,
} from "./v86Desktop";

export const DSL_PC_BASE =
  process.env.DSL_PC_BASE || "https://static.retrohexchat.app/arcade/dsl/";

export type Point = { x: number; y: number };

/** The whole screen, and the screen above the taskbar (whose clock turns). */
export const DSL_SCREEN: Region = { x: 0, y: 0, w: 1024, h: 768 };
export const ABOVE_TASKBAR: Region = { x: 0, y: 0, w: 1024, h: 744 };

/** The taskbar's strip where open programs get their buttons. */
export const DSL_TASKBAR_BUTTONS: Region = { x: 470, y: 750, w: 490, h: 14 };

/** One pixel in the top-left corner: Dillo's grey toolbar, then the ATerminal icon. */
const CORNER: Region = { x: 20, y: 20, w: 1, h: 1 };

/** Where things are on DSL's desktop, in its own pixels. */
export const DSL = {
  menuButton: { x: 8, y: 758 },
  // An empty stretch of the taskbar, where the pointer rests out of the way.
  rest: { x: 440, y: 762 },
  aTermButton: { x: 178, y: 757 },
  icons: {
    aterminal: { x: 30, y: 28 },
    beaver: { x: 98, y: 28 },
    dillo: { x: 227, y: 28 },
    emelfm: { x: 28, y: 104 },
    siag: { x: 96, y: 180 },
    ted: { x: 227, y: 180 },
    xmms: { x: 96, y: 255 },
    mtpaint: { x: 28, y: 331 },
  },
};

/**
 * The menu's paths, as the sheets name them: each point is a row, hovered in
 * turn (the menu rises from the DSL button, its submenus open to the right).
 */
const APPS = { x: 40, y: 522 };
const GAMES = { x: 40, y: 562 };
const SYSTEM = { x: 40, y: 627 };
const game = (y: number): Point[] => [GAMES, { x: 160, y }];
export const MENU = {
  canfield: game(536),
  freecell: game(556),
  golf: game(575),
  mastermind: game(595),
  minesweeper: game(616),
  pegged: game(636),
  solitaire: game(675),
  taipei: game(715),
  thornq: game(735),
  beaver: [APPS, { x: 160, y: 522 }, { x: 250, y: 523 }],
  notepad: [APPS, { x: 160, y: 522 }, { x: 250, y: 564 }],
  vim: [APPS, { x: 160, y: 522 }, { x: 250, y: 584 }],
  mtpaint: [APPS, { x: 160, y: 543 }, { x: 255, y: 564 }],
  ted: [APPS, { x: 160, y: 563 }, { x: 274, y: 564 }],
  siag: [APPS, { x: 160, y: 563 }, { x: 274, y: 584 }],
  xcalc: [APPS, { x: 160, y: 563 }, { x: 274, y: 664 }],
  calendar: [APPS, { x: 160, y: 563 }, { x: 274, y: 683 }],
  xmms: [APPS, { x: 160, y: 583 }, { x: 274, y: 604 }],
  dillo: [APPS, { x: 160, y: 603 }, { x: 274, y: 516 }, { x: 440, y: 537 }],
  emelfm: [APPS, { x: 160, y: 623 }, { x: 274, y: 596 }, { x: 440, y: 597 }],
  cpanel: [SYSTEM, { x: 180, y: 496 }],
} satisfies Record<string, Point[]>;
export type MenuProgram = keyof typeof MENU;

/** Each page's taskbar strip as it was with no program open. */
const emptyTaskbars = new WeakMap<Page, number[]>();

/** The PC's page, its CD booted to the desktop (Enter skips the boot prompt). */
export async function openDslPc(page: Page): Promise<Page> {
  await page.goto(DSL_PC_BASE + "index.html");
  await waitForV86(page, "rhcDsl");
  await pressOn(page, "Enter");
  await waitForDsl(page);
  return page;
}

/** Where Dillo's grey toolbar lands, wherever the window manager puts its window. */
const DILLO_AREA: Region = { x: 0, y: 0, w: 1024, h: 200 };

/** What covers the desktop's top left: Dillo's toolbar, the ATerminal icon, or something else. */
async function corner(page: Page): Promise<"dillo" | "icon" | "other"> {
  const toolbar = await page.evaluate(({ x, y, w, h }) => {
    const canvas = document.querySelector(
      "#screen_container canvas",
    ) as HTMLCanvasElement;
    const data = canvas.getContext("2d")!.getImageData(x, y, w, h).data;
    let n = 0;
    for (let i = 0; i < data.length; i += 4)
      if (data[i] === 192 && data[i + 1] === 192 && data[i + 2] === 192) n++;
    return n;
  }, DILLO_AREA);
  if (toolbar > 3000) return "dillo";
  const { r, g, b } = await regionOn(page, CORNER);
  return Math.abs(r - 138) + Math.abs(g - 141) + Math.abs(b - 138) < 12
    ? "icon"
    : "other";
}

/** A booting page: resolves once Dillo's Getting Started page is up. */
export async function waitForDillo(page: Page) {
  await expect
    .poll(() => corner(page), { timeout: 300_000, intervals: [1000] })
    .toBe("dillo");
}

/**
 * A booting page: resolves once the session has started (Dillo's welcome up),
 * Dillo is closed with Alt+F4, and the desktop's icons show and have settled.
 */
export async function waitForDsl(page: Page, settleMs = 8000) {
  await waitForDillo(page);
  // Dillo has the focus once it has drawn its page.
  await page.waitForTimeout(3000);
  await closeDillo(page, settleMs);
}

/** Alt+F4 on Dillo's Getting Started; resolves once the desktop's icons stay uncovered. */
export async function closeDillo(page: Page, settleMs = 8000) {
  await expect(async () => {
    if ((await corner(page)) === "dillo") await keyOn(page, "Alt+F4");
    // The icons must stay uncovered: a Dillo still starting draws itself again.
    for (let i = 0; i < 5; i++) {
      await page.waitForTimeout(1000);
      expect(await corner(page)).toBe("icon");
    }
  }).toPass({ timeout: 90_000 });
  // The pointer's first move on X is not yet a click's: it is made here, off any button.
  await pointOn(page, DSL.rest);
  await page.waitForTimeout(settleMs);
  emptyTaskbars.set(page, await pixelsOn(page, DSL_TASKBAR_BUTTONS));
}

/** Whether a program's button stands on the taskbar. */
export async function programOnDslTaskbar(page: Page): Promise<boolean> {
  const empty = emptyTaskbars.get(page);
  if (!empty) throw new Error("the DSL desktop was not waited for");
  return (await changedSince(page, empty, DSL_TASKBAR_BUTTONS)) > 0.05;
}

/**
 * The part of the screen a new window can land on: above the taskbar, left of
 * the system monitor (whose numbers tick).
 */
const WINDOW_AREA: Region = { x: 0, y: 0, w: 880, h: 744 };

/** The screen as it is now, kept in the page to find what opens next. */
async function keepScreen(page: Page) {
  await page.evaluate(({ x, y, w, h }) => {
    const canvas = document.querySelector(
      "#screen_container canvas",
    ) as HTMLCanvasElement;
    (window as any).__dslBefore = canvas
      .getContext("2d")!
      .getImageData(x, y, w, h).data;
  }, WINDOW_AREA);
}

/**
 * Where the window that opened since `keepScreen` begins: the top-left corner
 * of the largest patch of the screen that changed (windows cascade, so each
 * one lands somewhere new; the window that lost the focus redraws its title
 * bar too, a thinner patch).
 */
async function newWindowCorner(page: Page): Promise<Point> {
  return page.evaluate(({ x, y, w, h }) => {
    const canvas = document.querySelector(
      "#screen_container canvas",
    ) as HTMLCanvasElement;
    const now = canvas.getContext("2d")!.getImageData(x, y, w, h).data;
    const before = (window as any).__dslBefore as Uint8ClampedArray;
    const changed = (col: number, row: number) => {
      const i = (row * w + col) * 4;
      return (
        Math.abs(now[i] - before[i]) +
          Math.abs(now[i + 1] - before[i + 1]) +
          Math.abs(now[i + 2] - before[i + 2]) >
        48
      );
    };
    // Cells of 4x4 pixels, marked when any of their pixels changed, joined into patches.
    const size = 4;
    const cols = Math.ceil(w / size);
    const rows = Math.ceil(h / size);
    const marked = new Uint8Array(cols * rows);
    for (let row = 0; row < h; row++)
      for (let col = 0; col < w; col++)
        if (changed(col, row))
          marked[Math.floor(row / size) * cols + Math.floor(col / size)] = 1;
    const seen = new Uint8Array(cols * rows);
    let best = { cells: 0, left: 0, top: 0, right: 0, bottom: 0 };
    for (let start = 0; start < marked.length; start++) {
      if (!marked[start] || seen[start]) continue;
      const patch = { cells: 0, left: cols, top: rows, right: 0, bottom: 0 };
      const queue = [start];
      seen[start] = 1;
      while (queue.length) {
        const cell = queue.pop()!;
        const cx = cell % cols;
        const cy = Math.floor(cell / cols);
        patch.cells++;
        patch.left = Math.min(patch.left, cx);
        patch.top = Math.min(patch.top, cy);
        patch.right = Math.max(patch.right, cx);
        patch.bottom = Math.max(patch.bottom, cy);
        for (const [nx, ny] of [
          [cx - 1, cy],
          [cx + 1, cy],
          [cx, cy - 1],
          [cx, cy + 1],
        ]) {
          if (nx < 0 || ny < 0 || nx >= cols || ny >= rows) continue;
          const next = ny * cols + nx;
          if (marked[next] && !seen[next]) {
            seen[next] = 1;
            queue.push(next);
          }
        }
      }
      if (patch.cells > best.cells) best = patch;
    }
    // The patch's exact first changed column and row.
    let left = w;
    let top = h;
    for (
      let row = best.top * size;
      row < Math.min(h, (best.bottom + 1) * size);
      row++
    )
      for (
        let col = best.left * size;
        col < Math.min(w, (best.right + 1) * size);
        col++
      )
        if (changed(col, row)) {
          if (col < left) left = col;
          if (row < top) top = row;
        }
    return { x: x + left, y: y + top };
  }, WINDOW_AREA);
}

/**
 * The menu raised from the DSL button, each row of a path hovered, the last
 * one clicked; resolves with the top-left corner of the program's window.
 */
export async function openFromMenu(
  page: Page,
  path: Point[],
  settleMs = 4000,
): Promise<Point> {
  // A new button on the taskbar, beside whatever was open already.
  const taskbar = await pixelsOn(page, DSL_TASKBAR_BUTTONS);
  return windowOpenedBy(
    page,
    async () => {
      await walkMenu(page, path);
      await expect
        .poll(() => changedSince(page, taskbar, DSL_TASKBAR_BUTTONS), {
          timeout: 30_000,
        })
        .toBeGreaterThan(0.05);
    },
    settleMs,
  );
}

/**
 * A step that opens a window, and where that window begins. The pointer is
 * drawn into the screen, so it rests on the taskbar while the screen is
 * compared.
 */
export async function windowOpenedBy(
  page: Page,
  step: () => Promise<void>,
  settleMs = 4000,
): Promise<Point> {
  await pointOn(page, DSL.rest);
  await page.waitForTimeout(300);
  return whatOpensBy(
    page,
    async () => {
      await step();
      await pointOn(page, DSL.rest);
    },
    settleMs,
  );
}

/**
 * Where what a step opens begins, the pointer left wherever the step leaves it
 * (a finger drives it on a phone): the top-left corner of the largest patch
 * that changed.
 */
export async function whatOpensBy(
  page: Page,
  step: () => Promise<void>,
  settleMs = 2000,
): Promise<Point> {
  await keepScreen(page);
  await step();
  await page.waitForTimeout(settleMs);
  return newWindowCorner(page);
}

/** The menu raised from the DSL button, each row of a path hovered, the last one clicked. */
export async function walkMenu(page: Page, path: Point[]) {
  await raiseMenu(page);
  let at = path[0];
  await pointOn(page, at);
  await page.waitForTimeout(800);
  for (const next of path.slice(1)) {
    // Across the row first, so the pointer stays on it until the submenu is under it.
    await pointOn(page, { x: next.x, y: at.y });
    await pointOn(page, next);
    await page.waitForTimeout(800);
    at = next;
  }
  await clickOn(page, at);
}

/** Where the menu rises from the DSL button. */
export const MENU_AREA: Region = { x: 4, y: 500, w: 110, h: 240 };

/** The DSL button clicked until its menu is up (a click X misses is clicked again, as a person would). */
export async function raiseMenu(page: Page) {
  await pointOn(page, DSL.rest);
  const closed = await pixelsOn(page, MENU_AREA);
  await expect(async () => {
    if ((await changedSince(page, closed, MENU_AREA)) < 0.3)
      await clickOn(page, DSL.menuButton);
    await expect
      .poll(() => changedSince(page, closed, MENU_AREA), { timeout: 3000 })
      .toBeGreaterThan(0.3);
  }).toPass({ timeout: 20_000 });
  await page.waitForTimeout(500);
}

/**
 * Where DSL's menu is on the screen, found by its own background colour
 * (115, 101, 82), which nothing else on the desktop is: its top-left corner
 * and how many of its pixels show, or null when no menu is open.
 */
export async function menuOnScreen(
  page: Page,
): Promise<(Point & { pixels: number }) | null> {
  return page.evaluate(() => {
    const canvas = document.querySelector(
      "#screen_container canvas",
    ) as HTMLCanvasElement;
    const { width, height } = canvas;
    const data = canvas
      .getContext("2d")!
      .getImageData(0, 0, width, height).data;
    let pixels = 0;
    let x = width;
    let y = height;
    for (let i = 0; i < data.length; i += 4)
      if (
        Math.abs(data[i] - 115) <= 2 &&
        Math.abs(data[i + 1] - 101) <= 2 &&
        Math.abs(data[i + 2] - 82) <= 2
      ) {
        pixels++;
        const at = i / 4;
        x = Math.min(x, at % width);
        y = Math.min(y, Math.floor(at / width));
      }
    return pixels > 5000 ? { x, y, pixels } : null;
  });
}

/** A program, from its menu path. */
export function openProgram(
  page: Page,
  program: MenuProgram,
  settleMs = 4000,
): Promise<Point> {
  return openFromMenu(page, MENU[program], settleMs);
}

/** Alt+F4: the window in front closes; resolves once no program is left on the taskbar. */
export async function closeWithAltF4(page: Page) {
  await keyOn(page, "Alt+F4");
  await expect
    .poll(() => programOnDslTaskbar(page), { timeout: 15_000 })
    .toBe(false);
}

/** A key or chord as DSL's X reads it: each scancode held a moment. */
export function keyOn(page: Page, chord: string) {
  return holdOn(page, chord, 80);
}

/** Text typed on the PC's keyboard, at the pace X reads it. */
export async function typeSlowly(page: Page, text: string, gapMs = 60) {
  for (const char of text) {
    await page.evaluate(
      (c) => (window as any).__v86.keyboard_send_text(c),
      char,
    );
    await page.waitForTimeout(gapMs);
  }
}

/** Counts the sound the SB16 plays from now on (v86's DAC). */
export async function countSound(page: Page) {
  await page.evaluate(() => {
    const w = window as any;
    w.__dslSound = 0;
    if (!w.__dslSoundHooked) {
      w.__v86.add_listener("dac-send-data", () => {
        w.__dslSound++;
      });
      w.__dslSoundHooked = true;
    }
  });
}

/** How much sound has reached the SB16 since `countSound`. */
export function soundSince(page: Page): Promise<number> {
  return page.evaluate(() => (window as any).__dslSound as number);
}

/** The command that loads the SB16's driver, as XMMS's sheet gives it. */
export const SOUND_DRIVER = "sudo modprobe sb io=0x220 irq=5 dma=1 dma16=5";
