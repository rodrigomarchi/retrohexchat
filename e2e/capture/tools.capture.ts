/**
 * Captures the pictures of the public pages of Hex Paint (`/paint`), ASCII
 * Art (`/ascii-art`), Hex Radio (`/radio`), the DOS Prompt (`/dos`),
 * ReactOS (`/reactos`), KolibriOS (`/kolibrios`) and RISC OS (`/riscos`): each program open on the desktop with something made
 * in it, the channel those things were posted to, the radio playing with its
 * equalizer open, the DOS PC at its prompt, in a game, in Free Pascal's IDE
 * and in OpenGEM, and the ReactOS PC at its desktop, in Solitaire, in Paint
 * and showing a screen saver, and the KolibriOS PC at its desktop and with
 * games, demos and accessories open.
 *
 *   make tools.shots
 *
 * Not a test: it runs only under `make tools.shots` (the `capture` project of
 * `playwright.config.ts`), against the local e2e server, with a throwaway
 * nickname in a channel of its own. Every picture is the real desktop at
 * 1280x720, so the pages never show a window the product does not draw.
 *
 * The drawing is put in Hex Paint's draft before the window opens — the same
 * place the browser keeps somebody's drawing between visits — so the picture
 * is pixel art rather than a mouse's scribble. Each picture is written at full
 * size and halved to the pixel (`-half`). The radio's station is one of
 * `Radio.Fixture`'s; its stream is answered here with a chord the script
 * makes, shared with the page, so the spectrum is the real one; each program's share card,
 * `og/<name>.jpg`, is cut from its picture's centre at 1200x630. The page
 * reads every size from `manifest.json` at compile time; each capture adds
 * its own entries to it, so one can be taken again alone (`-g`).
 *
 * The ReactOS window shows the PC's desktop (`reactos_screen`), which the
 * app reads at compile time: its first capture is `-g "ReactOS PC"`, then
 * `-g "ReactOS page"` once the app knows it; the same for KolibriOS
 * (`kolibrios_screen`, `-g "KolibriOS PC"`, then `-g "KolibriOS page"`) and RISC OS
 * (`riscos_screen`, `-g "RISC OS PC"`, then `-g "RISC OS page"`).
 *
 * The DOS, ReactOS, KolibriOS and RISC OS PCs are the real builds of `../retro-wasm-builder`, which must be
 * served (`make serve` there, port 4001): the static host's address is
 * answered from it, without the isolation headers the static host never sends.
 *
 * Writes `apps/retro_hex_chat_web/priv/static/images/tools/`.
 */
import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import path from "node:path";
import { expect, Page, test } from "@playwright/test";
import {
  closeUsers,
  newSignedInUser,
  uniqueChannel,
} from "../helpers/chatUsers";
import { sortKeys, toCard, toWebp } from "../scripts/lib/images.mjs";

const OUT_DIR = path.resolve(
  __dirname,
  "../../apps/retro_hex_chat_web/priv/static/images/tools",
);
const WEBP_QUALITY = 0.85;
const CARD = { width: 1200, height: 630, quality: 0.85 };

type Picture = { width: number; height: number };
const MANIFEST = path.join(OUT_DIR, "manifest.json");
const manifest: Record<string, Picture> = existsSync(MANIFEST)
  ? JSON.parse(readFileSync(MANIFEST, "utf8"))
  : {};

function writeManifest() {
  writeFileSync(MANIFEST, JSON.stringify(sortKeys(manifest), null, 2) + "\n");
}

// A heart over a starry night, in mIRC colour numbers (hex digits), "." clear.
// Every character is a pixel of a 32x32 drawing.
const NIGHT = "2";
const HEART = [
  "..55555.....55555..",
  ".5444445...5444445.",
  "544004445.544444445",
  "5444444445444444445",
  "5444444444444444445",
  "5444444444444444445",
  ".54444444444444445.",
  "..544444444444445..",
  "...5444444444445...",
  "....54444444445....",
  ".....544444445.....",
  "......5444445......",
  ".......54445.......",
  "........545........",
  ".........5.........",
];
const STARS = [
  [3, 3],
  [27, 4],
  [6, 26],
  [25, 27],
  [15, 2],
  [2, 15],
  [29, 16],
];

function drawing(): string {
  const size = 32;
  const pixels = Array.from({ length: size * size }, () => NIGHT);
  STARS.forEach(([x, y]) => (pixels[y * size + x] = "8"));
  HEART.forEach((row, r) =>
    [...row].forEach((c, i) => {
      if (c !== ".") pixels[(r + 8) * size + i + 6] = c;
    }),
  );
  return `${size}:${pixels.join("")}`;
}

test("captures the pictures of the Hex Paint, ASCII Art and Hex Radio pages", async ({
  browser,
}) => {
  test.setTimeout(3 * 60_000);
  mkdirSync(path.join(OUT_DIR, "og"), { recursive: true });

  const ana = await newSignedInUser(browser, "art");
  try {
    const page = ana.page;
    const channel = uniqueChannel("art");
    await ana.chat.sendMessage(`/join ${channel}`);
    // The drawing waits as a draft.
    await page.evaluate(
      (draft) => window.localStorage.setItem("retrohex.paint.draft", draft),
      drawing(),
    );

    // Hex Paint, open on the drawing.
    await ana.chat.sendMessage("/paint");
    const paint = page.getByTestId("paint-window");
    await expect(paint).toBeVisible();
    await expect
      .poll(() =>
        page
          .getByTestId("hex-paint-canvas")
          .evaluate((el: HTMLCanvasElement) => el.width),
      )
      .toBeGreaterThan(32);
    await page.getByTestId("hex-paint-tool-bucket").click();
    const paintShot = await save(page, "paint");
    writeFileSync(
      path.join(OUT_DIR, "og", "paint.jpg"),
      await toCard(page, paintShot, { ...CARD, fit: "crop" }),
    );
    manifest["og/paint"] = { width: CARD.width, height: CARD.height };

    // Posted, with a line of text.
    await page
      .getByTestId("hex-paint-menu-bar")
      .locator(".app-menu-bar__desktop-menu")
      .first()
      .locator("button[data-menubar-trigger]")
      .click();
    await page
      .getByTestId("hex-paint-menu-bar")
      .locator(".app-menu-bar__desktop-menu")
      .getByTestId("hex-paint-menu-post")
      .click();
    await expect(page.getByTestId("hex-paint-post-submit")).toBeEnabled();
    await page
      .getByTestId("hex-paint-post-caption")
      .fill("made this in Hex Paint");
    await page.getByTestId("hex-paint-post-submit").click();
    await paint.locator("[data-window-control='close']").click();

    // ASCII Art, a word in shaded rainbow blocks.
    await ana.chat.sendMessage("/ascii");
    const ascii = page.getByTestId("ascii-art-window");
    await expect(ascii).toBeVisible();
    await page.getByTestId("ascii-art-text").fill("RETRO");
    for (const [name, option] of [
      ["ascii-style", "With a shadow"],
      ["ascii-scheme", "Rainbow"],
    ]) {
      await page.getByTestId(name).locator("button").first().click();
      await page
        .getByTestId(name)
        .getByRole("option", { name: option })
        .click();
      // The list closes in a short transition; the picture waits for it.
      await expect(
        page.getByTestId(name).locator(".select-content"),
      ).toBeHidden();
    }
    await expect(
      page.getByTestId("ascii-art-preview").locator("pre.irc-art"),
    ).toContainText("░");
    const asciiShot = await save(page, "ascii_art");
    writeFileSync(
      path.join(OUT_DIR, "og", "ascii_art.jpg"),
      await toCard(page, asciiShot, { ...CARD, fit: "crop" }),
    );
    manifest["og/ascii_art"] = { width: CARD.width, height: CARD.height };

    await ascii
      .locator(".app-menu-bar__desktop-menu")
      .first()
      .locator("button[data-menubar-trigger]")
      .click();
    await ascii
      .locator(".app-menu-bar__desktop-menu")
      .getByTestId("ascii-art-menu-post")
      .click();
    await page.getByTestId("ascii-art-post-submit").click();
    await ascii.locator("[data-window-control='close']").click();

    // The channel with both in it.
    await expect(ana.chat.messageList.locator("pre.irc-art")).toBeVisible();
    await expect(
      ana.chat.messageList.getByTestId("message-attachment-image-preview"),
    ).toBeVisible();
    await save(page, "in_chat");

    // Hex Radio, playing a chiptune station from the most played.
    await page.route("https://radio.e2e.test/**", (route) =>
      route.fulfill({
        status: 200,
        headers: {
          "content-type": "audio/wav",
          "access-control-allow-origin": "*",
        },
        body: chord(30),
      }),
    );
    await ana.chat.sendMessage("/radio");
    const radio = page.getByTestId("radio-window");
    await expect(radio).toBeVisible();
    // The most played, the list a member sees first.
    await expect(page.getByTestId("hex-radio-station")).toHaveCount(6);
    await page.getByTestId("hex-radio-station-e2e-pixel").click();
    await expect(page.getByTestId("hex-radio-status-state")).toHaveText(
      "Playing",
    );
    await page.getByTestId("hex-radio-star").click();
    await expect(page.getByTestId("hex-radio-star")).toHaveAttribute(
      "aria-pressed",
      "true",
    );
    // A moment of music, so the peaks have somewhere to fall from.
    await page.waitForTimeout(1500);
    const radioShot = await save(page, "radio");
    writeFileSync(
      path.join(OUT_DIR, "og", "radio.jpg"),
      await toCard(page, radioShot, { ...CARD, fit: "crop" }),
    );
    manifest["og/radio"] = { width: CARD.width, height: CARD.height };

    await page.getByTestId("hex-radio-equalizer-toggle").click();
    for (const [band, value] of [
      [0, 8],
      [1, 6],
      [2, 3],
      [7, 4],
      [8, 6],
      [9, 7],
    ]) {
      await page
        .getByTestId(`hex-radio-band-${band}`)
        .evaluate((el: HTMLInputElement, next) => {
          el.value = String(next);
          el.dispatchEvent(new Event("input", { bubbles: true }));
        }, value);
    }
    await page.waitForTimeout(800);
    await save(page, "radio_equalizer");

    writeManifest();
  } finally {
    await closeUsers([ana]);
  }
});

const LOCAL_PC = process.env.DOS_PC_BASE || "http://localhost:4001/freedos/";

// The PC's own page, from ../retro-wasm-builder's make serve: the tab Open
// the PC opens, with its window around the screen (or the screen alone).
async function openPc(page: Page, { embed = false } = {}): Promise<Page> {
  const probe = await fetch(LOCAL_PC + "disk.json").catch((error) => error);
  if (!(probe instanceof Response) || !probe.ok)
    throw new Error(
      `the DOS PC is not served at ${LOCAL_PC}: run make serve in ../retro-wasm-builder (${probe})`,
    );
  await page.goto(LOCAL_PC + "index.html" + (embed ? "?embed=1" : ""));
  await page.waitForFunction(() => (window as any).rhcDos, null, {
    timeout: 60_000,
  });
  await page.evaluate(() => (window as any).rhcDos.ready);
  return page;
}

// The PC's text screen, its rows without trailing blanks.
function screenRows(page: Page): Promise<string[]> {
  return page.evaluate(() =>
    (window as any).rhcDos.emulator.screen_adapter
      .get_text_screen()
      .map((row: string) => row.trimEnd()),
  );
}

// Typed key by key, Shift for capitals and symbols, as a person types: some
// programs never see what keyboard_send_text sends, and a "(" arrives as "9".
const SCAN: Record<string, [number, boolean]> = {};
"1234567890-=".split("").forEach((k, i) => (SCAN[k] = [0x02 + i, false]));
"qwertyuiop[]".split("").forEach((k, i) => (SCAN[k] = [0x10 + i, false]));
"asdfghjkl;'".split("").forEach((k, i) => (SCAN[k] = [0x1e + i, false]));
"zxcvbnm,./".split("").forEach((k, i) => (SCAN[k] = [0x2c + i, false]));
"!@#$%^&*()_+".split("").forEach((k, i) => (SCAN[k] = [0x02 + i, true]));
Object.assign(SCAN, {
  "{": [0x1a, true],
  "}": [0x1b, true],
  ":": [0x27, true],
  '"': [0x28, true],
  "<": [0x33, true],
  ">": [0x34, true],
  "?": [0x35, true],
  "\\": [0x2b, false],
  " ": [0x39, false],
  "\n": [0x1c, false],
});

async function type(page: Page, text: string) {
  for (const ch of text) {
    const lower = ch.toLowerCase();
    const [code, shifted] = SCAN[ch] ?? SCAN[lower] ?? [0, false];
    if (!code) throw new Error(`no key for ${JSON.stringify(ch)}`);
    const shift = shifted || (ch !== lower && /[A-Z]/.test(ch));
    const codes = shift ? [0x2a, code, code | 0x80, 0xaa] : [code, code | 0x80];
    await page.evaluate(
      (c) => (window as any).rhcDos.emulator.keyboard_send_scancodes(c, 30),
      codes,
    );
    await page.waitForTimeout(40);
  }
}

// A line typed at the prompt, waiting for the prompt to come back.
async function command(page: Page, line: string) {
  await type(page, line + "\n");
  await expect
    .poll(
      async () => {
        const last = (await screenRows(page)).filter((r) => r).pop() || "";
        return /^[A-Z]:\\[^>]*>$/.test(last);
      },
      { timeout: 60_000, intervals: [250] },
    )
    .toBe(true);
}

test("captures the pictures of the DOS Prompt page", async ({ browser }) => {
  test.setTimeout(8 * 60_000);
  mkdirSync(path.join(OUT_DIR, "og"), { recursive: true });

  // The window that explains the PC, on the chat's desktop.
  const ana = await newSignedInUser(browser, "pc");
  try {
    await ana.chat.sendMessage("/dos");
    await expect(ana.page.getByTestId("dos-page-freedos")).toBeVisible();
    const dosShot = await save(ana.page, "dos");
    writeFileSync(
      path.join(OUT_DIR, "og", "dos.jpg"),
      await toCard(ana.page, dosShot, { ...CARD, fit: "crop" }),
    );
    manifest["og/dos"] = { width: CARD.width, height: CARD.height };
  } finally {
    await closeUsers([ana]);
  }

  // The PC's screen alone, for the window's FreeDOS tab.
  const context = await browser.newContext({
    viewport: { width: 800, height: 520 },
  });
  const screenPage = await openPc(await context.newPage(), { embed: true });
  await command(screenPage, "VER");
  const screen = await toWebp(screenPage, await screenPage.screenshot(), {
    quality: WEBP_QUALITY,
    maxWidth: 640,
  });
  writeFileSync(path.join(OUT_DIR, "dos_screen.webp"), screen.webp);
  manifest["dos_screen"] = { width: screen.width, height: screen.height };
  await context.close();

  // The PC in its own tab, running a program: a fresh PC each time.
  const shoot = async (name: string, run: (page: Page) => Promise<void>) => {
    const ctx = await browser.newContext({
      viewport: { width: 1280, height: 720 },
    });
    const page = await openPc(await ctx.newPage());
    await run(page);
    await page.mouse.move(0, 0);
    await save(page, name);
    await ctx.close();
  };

  await shoot("dos_games", async (page) => {
    await type(page, "VITETRIS\n");
    await expect
      .poll(async () => (await screenRows(page)).join("\n"), {
        timeout: 30_000,
      })
      .toContain("1-Player Game");
  });

  await shoot("dos_code", async (page) => {
    for (const line of [
      "CD \\TEMP",
      "ECHO program Hello;> HELLO.PAS",
      "ECHO begin>> HELLO.PAS",
      "ECHO   WriteLn('Hello from DOS!');>> HELLO.PAS",
      "ECHO end.>> HELLO.PAS",
    ])
      await command(page, line);
    await type(page, "FP HELLO.PAS\n");
    await expect
      .poll(
        async () => {
          const rows = await screenRows(page);
          return (
            rows.some((r) => r.includes("Compile") && r.includes("Debug")) &&
            rows.some((r) => r.includes("WriteLn") && !r.includes("ECHO"))
          );
        },
        { timeout: 60_000, intervals: [500] },
      )
      .toBe(true);
  });

  await shoot("dos_gem", async (page) => {
    // A text mode comes as columns and rows (80x25), a graphics one in pixels.
    await page.evaluate(() =>
      (window as any).rhcDos.emulator.add_listener(
        "screen-set-size",
        ([width]: number[]) => ((window as any).rhcGraphical = width > 100),
      ),
    );
    await type(page, "GEM\n");
    await page.waitForFunction(
      () => (window as any).rhcGraphical === true,
      null,
      {
        timeout: 60_000,
      },
    );
    // A graphics mode has no text to read: a moment for the desktop to draw.
    await page.waitForTimeout(8_000);
  });

  writeManifest();
});

// A WAV of `seconds` of a chord that swells and fades, so every part of the
// spectrum has something in it: a bass, a fifth, and a bright arpeggio.
function chord(seconds: number): Buffer {
  const rate = 22050;
  const samples = rate * seconds;
  const data = Buffer.alloc(44 + samples * 2);
  data.write("RIFF", 0);
  data.writeUInt32LE(36 + samples * 2, 4);
  data.write("WAVEfmt ", 8);
  data.writeUInt32LE(16, 16);
  data.writeUInt16LE(1, 20);
  data.writeUInt16LE(1, 22);
  data.writeUInt32LE(rate, 24);
  data.writeUInt32LE(rate * 2, 28);
  data.writeUInt16LE(2, 32);
  data.writeUInt16LE(16, 34);
  data.write("data", 36);
  data.writeUInt32LE(samples * 2, 40);
  const notes = [110, 165, 220, 330, 440, 660, 880, 1320, 2640, 5280];
  for (let i = 0; i < samples; i++) {
    const time = i / rate;
    const swell = 0.6 + 0.4 * Math.sin(time * Math.PI * 2);
    const step = Math.floor(time * 8) % notes.length;
    let value = 0;
    notes.forEach((note, n) => {
      const loud = n === step ? 1 : 0.25 / (1 + n * 0.3);
      value += loud * Math.sin(2 * Math.PI * note * time);
    });
    const sample = Math.max(-1, Math.min(1, (value / 3) * swell));
    data.writeInt16LE(Math.round(sample * 32767), 44 + i * 2);
  }
  return data;
}

// The desktop as the member sees it, at full size and halved, recorded in the
// manifest; the full one is returned for the share card.
async function save(page: Page, name: string): Promise<Buffer> {
  // A tip that came up meanwhile is put away: it would cover the window.
  for (const tip of await page
    .locator(".toast-notification")
    .getByRole("button", { name: "Got it!" })
    .all()) {
    await tip.click().catch(() => {});
  }
  await expect(page.locator(".toast-notification")).toHaveCount(0);
  await page.mouse.move(0, 0);
  const png = await page.screenshot();
  const full = await toWebp(page, png, { quality: WEBP_QUALITY });
  const half = await toWebp(page, png, {
    quality: WEBP_QUALITY,
    maxWidth: full.width / 2,
    smooth: false,
  });
  writeFileSync(path.join(OUT_DIR, `${name}.webp`), full.webp);
  writeFileSync(path.join(OUT_DIR, `${name}-half.webp`), half.webp);
  manifest[name] = { width: full.width, height: full.height };
  return full.webp;
}

const LOCAL_REACTOS =
  process.env.REACTOS_PC_BASE || "http://localhost:4001/reactos/";

// The ReactOS PC's own page, from ../retro-wasm-builder's make serve, at its
// saved desktop.
async function openReactos(page: Page, { embed = false } = {}): Promise<Page> {
  const probe = await fetch(LOCAL_REACTOS + "machine.json").catch((e) => e);
  if (!(probe instanceof Response) || !probe.ok)
    throw new Error(
      `the ReactOS PC is not served at ${LOCAL_REACTOS}: run make serve in ../retro-wasm-builder (${probe})`,
    );
  await page.goto(LOCAL_REACTOS + "index.html" + (embed ? "?embed=1" : ""));
  await page.waitForFunction(() => (window as any).rhcReactos, null, {
    timeout: 60_000,
  });
  await page.evaluate(() => (window as any).rhcReactos.ready);
  // The restored desktop draws its first frame.
  await page.waitForTimeout(3_000);
  return page;
}

// Win+R (ReactOS Explorer's Run hotkey), a command and Enter, through v86's
// own keyboard.
async function runInReactos(page: Page, command: string) {
  const scancodes = (codes: number[]) =>
    page.evaluate(
      (c) => (window as any).rhcReactos.emulator.keyboard_send_scancodes(c),
      codes,
    );
  await scancodes([0xe0, 0x5b, 0x13, 0x93, 0xe0, 0xdb]);
  await page.waitForTimeout(2_500);
  await page.evaluate(
    (text) => (window as any).rhcReactos.emulator.keyboard_send_text(text),
    command,
  );
  await page.waitForTimeout(500);
  await scancodes([0x1c, 0x9c]);
}

test("captures the ReactOS PC pictures", async ({ browser }) => {
  test.setTimeout(6 * 60_000);

  // The PC's desktop alone, for the window's ReactOS tab.
  const context = await browser.newContext({
    viewport: { width: 800, height: 600 },
  });
  const screenPage = await openReactos(await context.newPage(), {
    embed: true,
  });
  const screen = await toWebp(
    screenPage,
    await screenPage.locator("#screen_container canvas").screenshot(),
    { quality: WEBP_QUALITY, maxWidth: 640 },
  );
  writeFileSync(path.join(OUT_DIR, "reactos_screen.webp"), screen.webp);
  manifest["reactos_screen"] = { width: screen.width, height: screen.height };
  await context.close();

  // The PC in its own tab, running a program: a fresh PC each time.
  const shoot = async (name: string, command: string, wait: number) => {
    const ctx = await browser.newContext({
      viewport: { width: 1280, height: 720 },
    });
    const page = await openReactos(await ctx.newPage());
    await runInReactos(page, command);
    await page.waitForTimeout(wait);
    await save(page, name);
    await ctx.close();
  };

  await shoot("reactos_games", "sol", 6_000);
  await shoot("reactos_accessories", "mspaint", 6_000);
  await shoot("reactos_screensavers", "mazescr.scr /s", 10_000);

  writeManifest();
});

test("captures the ReactOS page pictures", async ({ browser }) => {
  test.setTimeout(4 * 60_000);
  mkdirSync(path.join(OUT_DIR, "og"), { recursive: true });

  // The window that explains the PC, on the chat's desktop.
  const ana = await newSignedInUser(browser, "pc");
  try {
    await ana.chat.sendMessage("/reactos");
    await expect(ana.page.getByTestId("reactos-page-reactos")).toBeVisible();
    const shot = await save(ana.page, "reactos");
    writeFileSync(
      path.join(OUT_DIR, "og", "reactos.jpg"),
      await toCard(ana.page, shot, { ...CARD, fit: "crop" }),
    );
    manifest["og/reactos"] = { width: CARD.width, height: CARD.height };
  } finally {
    await closeUsers([ana]);
  }

  writeManifest();
});

const LOCAL_KOLIBRIOS =
  process.env.KOLIBRIOS_PC_BASE || "http://localhost:4001/kolibrios/";

// The KolibriOS PC's own page, from ../retro-wasm-builder's make serve,
// booted from its floppy and left until the desktop has settled.
async function openKolibrios(
  page: Page,
  { embed = false } = {},
): Promise<Page> {
  const probe = await fetch(LOCAL_KOLIBRIOS + "machine.json").catch((e) => e);
  if (!(probe instanceof Response) || !probe.ok)
    throw new Error(
      `the KolibriOS PC is not served at ${LOCAL_KOLIBRIOS}: run make serve in ../retro-wasm-builder (${probe})`,
    );
  await page.goto(LOCAL_KOLIBRIOS + "index.html" + (embed ? "?embed=1" : ""));
  await page.waitForFunction(() => (window as any).rhcKolibrios, null, {
    timeout: 60_000,
  });
  await page.evaluate(() => (window as any).rhcKolibrios.ready);
  // The desktop draws its icons, then keeps loading for a while.
  await page.waitForTimeout(25_000);
  return page;
}

// Win+R (KolibriOS's RUN hotkey), a path and Enter, through v86's own
// keyboard; then Alt+Tab and Alt+F4 close RUN, each key held, since
// @TASKBAR polls for them.
async function runInKolibrios(page: Page, command: string) {
  const scancodes = (codes: number[]) =>
    page.evaluate(
      (c) => (window as any).rhcKolibrios.emulator.keyboard_send_scancodes(c),
      codes,
    );
  const held = async (groups: number[][]) => {
    for (const codes of groups) {
      await scancodes(codes);
      await page.waitForTimeout(150);
    }
  };
  await scancodes([0xe0, 0x5b, 0x13, 0x93, 0xe0, 0xdb]);
  await page.waitForTimeout(2_500);
  await page.evaluate(
    (text) => (window as any).rhcKolibrios.emulator.keyboard_send_text(text),
    command,
  );
  await page.waitForTimeout(500);
  await scancodes([0x1c, 0x9c]);
  await page.waitForTimeout(2_000);
  await held([[0x38], [0x0f], [0x8f], [0xb8]]);
  await page.waitForTimeout(700);
  await held([[0x38], [0x3e], [0xbe], [0xb8]]);
}

test("captures the KolibriOS PC pictures", async ({ browser }) => {
  test.setTimeout(8 * 60_000);

  // The PC's desktop alone, for the window's KolibriOS tab.
  const context = await browser.newContext({
    viewport: { width: 1024, height: 768 },
  });
  const screenPage = await openKolibrios(await context.newPage(), {
    embed: true,
  });
  const screen = await toWebp(
    screenPage,
    await screenPage.locator("#screen_container canvas").screenshot(),
    { quality: WEBP_QUALITY, maxWidth: 640 },
  );
  writeFileSync(path.join(OUT_DIR, "kolibrios_screen.webp"), screen.webp);
  manifest["kolibrios_screen"] = { width: screen.width, height: screen.height };
  await context.close();

  // The PC in its own tab, running programs: a fresh PC each time.
  const shoot = async (name: string, commands: string[], wait: number) => {
    const ctx = await browser.newContext({
      viewport: { width: 1280, height: 720 },
    });
    const page = await openKolibrios(await ctx.newPage());
    for (const command of commands) {
      await runInKolibrios(page, command);
      await page.waitForTimeout(1_500);
    }
    await page.waitForTimeout(wait);
    await save(page, name);
    await ctx.close();
  };

  // Programs whose windows open apart, so none hides another.
  await shoot(
    "kolibrios_games",
    ["/sys/games/tetris", "/sys/games/mine", "/sys/games/flood-it"],
    3_000,
  );
  await shoot("kolibrios_demos", ["/sys/demos/spiral"], 4_000);
  await shoot(
    "kolibrios_accessories",
    ["/sys/media/animage", "/sys/calcplus", "/sys/calendar"],
    3_000,
  );

  writeManifest();
});

test("captures the KolibriOS page pictures", async ({ browser }) => {
  test.setTimeout(4 * 60_000);
  mkdirSync(path.join(OUT_DIR, "og"), { recursive: true });

  // The window that explains the PC, on the chat's desktop.
  const ana = await newSignedInUser(browser, "pc");
  try {
    await ana.chat.sendMessage("/kolibrios");
    await expect(
      ana.page.getByTestId("kolibrios-page-kolibrios"),
    ).toBeVisible();
    const shot = await save(ana.page, "kolibrios");
    writeFileSync(
      path.join(OUT_DIR, "og", "kolibrios.jpg"),
      await toCard(ana.page, shot, { ...CARD, fit: "crop" }),
    );
    manifest["og/kolibrios"] = { width: CARD.width, height: CARD.height };
  } finally {
    await closeUsers([ana]);
  }

  writeManifest();
});

const LOCAL_RISCOS =
  process.env.RISCOS_PC_BASE || "http://localhost:4001/riscos/";

// The RISC OS PC's own page, from ../retro-wasm-builder's make serve, booted
// and left until its !Boot has run.
async function openRiscos(page: Page, { embed = false } = {}): Promise<Page> {
  const probe = await fetch(LOCAL_RISCOS + "machine.json").catch((e) => e);
  if (!(probe instanceof Response) || !probe.ok)
    throw new Error(
      `the RISC OS PC is not served at ${LOCAL_RISCOS}: run make serve in ../retro-wasm-builder (${probe})`,
    );
  await page.goto(LOCAL_RISCOS + "index.html" + (embed ? "?embed=1" : ""));
  await page.waitForFunction(() => (window as any).rhcRiscos, null, {
    timeout: 120_000,
  });
  await page.evaluate(() => (window as any).rhcRiscos.ready);
  await page.waitForTimeout(50_000);
  return page;
}

// RPCEmu polls its keyboard and mouse: keys and clicks are held a moment.
const RISCOS_SHIFTED: Record<string, string> = {
  $: "Digit4",
  "!": "Digit1",
  ":": "Semicolon",
  _: "Minus",
};

async function riscosHold(page: Page, code: string) {
  await page.keyboard.down(code);
  await page.waitForTimeout(70);
  await page.keyboard.up(code);
  await page.waitForTimeout(50);
}

async function riscosClick(page: Page, x: number, y: number) {
  await page.mouse.move(x, y, { steps: 5 });
  await page.waitForTimeout(400);
  await page.mouse.down();
  await page.waitForTimeout(150);
  await page.mouse.up();
  await page.waitForTimeout(400);
}

async function riscosType(page: Page, text: string) {
  for (const ch of text) {
    if (RISCOS_SHIFTED[ch] || /[A-Z]/.test(ch)) {
      await page.keyboard.down("Shift");
      await riscosHold(page, RISCOS_SHIFTED[ch] || "Key" + ch);
      await page.keyboard.up("Shift");
    } else if (/[a-z]/.test(ch))
      await riscosHold(page, "Key" + ch.toUpperCase());
    else if (/[0-9]/.test(ch)) await riscosHold(page, "Digit" + ch);
    else if (ch === " ") await riscosHold(page, "Space");
    else if (ch === ".") await riscosHold(page, "Period");
  }
}

// The x of the column of `strip` (a box on the page) that changed most
// between two moments, or null; the page decodes the PNGs itself.
async function changedColumn(page: Page, before: Buffer, after: Buffer) {
  return page.evaluate(
    async ([a64, b64]) => {
      const pixels = async (b64: string) => {
        const bitmap = await createImageBitmap(
          await (await fetch("data:image/png;base64," + b64)).blob(),
        );
        const canvas = new OffscreenCanvas(bitmap.width, bitmap.height);
        const ctx = canvas.getContext("2d")!;
        ctx.drawImage(bitmap, 0, 0);
        return ctx.getImageData(0, 0, bitmap.width, bitmap.height);
      };
      const [a, b] = [await pixels(a64), await pixels(b64)];
      let best: number | null = null;
      let bestScore = 0;
      for (let x = 0; x < a.width; x++) {
        let score = 0;
        for (let y = 0; y < a.height; y++) {
          const i = (y * a.width + x) * 4;
          const d =
            Math.abs(a.data[i] - b.data[i]) +
            Math.abs(a.data[i + 1] - b.data[i + 1]) +
            Math.abs(a.data[i + 2] - b.data[i + 2]);
          if (d > 60) score++;
        }
        if (score > bestScore) {
          bestScore = score;
          best = x;
        }
      }
      return bestScore > 4 ? best : null;
    },
    [before.toString("base64"), after.toString("base64")],
  );
}

// F12 (RISC OS's ShellCLI), a command, Return twice; a program that starts
// on the icon bar then has its new icon clicked to open its window.
async function runInRiscos(page: Page, command: string, openIcon: boolean) {
  const stage = (await page.locator("#stage").boundingBox())!;
  const strip = {
    x: stage.x,
    y: stage.y + stage.height * 0.55,
    width: stage.width,
    height: stage.height * 0.45,
  };
  await riscosClick(
    page,
    stage.x + stage.width / 2,
    stage.y + stage.height / 3,
  );
  const before = await page.screenshot({ clip: strip });
  await riscosHold(page, "F12");
  await page.waitForTimeout(1_500);
  await riscosType(page, command);
  await riscosHold(page, "Enter");
  await page.waitForTimeout(3_000);
  await riscosHold(page, "Enter");
  await page.waitForTimeout(4_000);
  if (!openIcon) return;
  const x = await changedColumn(
    page,
    before,
    await page.screenshot({ clip: strip }),
  );
  // The icon bar is the strip's lowest band: its icons sit just above their text.
  if (x !== null)
    await riscosClick(
      page,
      strip.x + x,
      strip.y + strip.height - stage.height * 0.06,
    );
}

test("captures the RISC OS PC pictures", async ({ browser }) => {
  test.setTimeout(10 * 60_000);

  // The PC's desktop alone, for the window's RISC OS tab.
  const context = await browser.newContext({
    viewport: { width: 1100, height: 900 },
  });
  const screenPage = await openRiscos(await context.newPage(), { embed: true });
  const screen = await toWebp(
    screenPage,
    await screenPage.screenshot({
      clip: { x: 150, y: 162, width: 800, height: 600 },
    }),
    { quality: WEBP_QUALITY, maxWidth: 640 },
  );
  writeFileSync(path.join(OUT_DIR, "riscos_screen.webp"), screen.webp);
  manifest["riscos_screen"] = { width: screen.width, height: screen.height };
  await context.close();

  // The PC in its own tab, running programs: a fresh PC each time.
  const shoot = async (name: string, runs: [string, boolean][]) => {
    const ctx = await browser.newContext({
      viewport: { width: 1280, height: 900 },
    });
    const page = await openRiscos(await ctx.newPage());
    for (const [command, openIcon] of runs)
      await runInRiscos(page, command, openIcon);
    await page.waitForTimeout(3_000);
    await save(page, name);
    await ctx.close();
  };

  await shoot("riscos_games", [
    ["Filer_Run HostFS:$.Diversions.!Meteors", false],
    ["Filer_Run HostFS:$.Diversions.!MineHunt", true],
  ]);
  await shoot("riscos_accessories", [
    ["Filer_Run HostFS:$.Documents.UserGuide.DrawTutor.Map", false],
    ["Filer_Run HostFS:$.Documents.Music.Maestro.BachFXVI", false],
  ]);

  writeManifest();
});

test("captures the RISC OS page pictures", async ({ browser }) => {
  test.setTimeout(4 * 60_000);
  mkdirSync(path.join(OUT_DIR, "og"), { recursive: true });

  // The window that explains the PC, on the chat's desktop.
  const ana = await newSignedInUser(browser, "pc");
  try {
    await ana.chat.sendMessage("/riscos");
    await expect(ana.page.getByTestId("riscos-page-riscos")).toBeVisible();
    const shot = await save(ana.page, "riscos");
    writeFileSync(
      path.join(OUT_DIR, "og", "riscos.jpg"),
      await toCard(ana.page, shot, { ...CARD, fit: "crop" }),
    );
    manifest["og/riscos"] = { width: CARD.width, height: CARD.height };
  } finally {
    await closeUsers([ana]);
  }

  writeManifest();
});

const LOCAL_ATARIST =
  process.env.ATARIST_PC_BASE || "http://localhost:4001/atarist/";

// The Atari ST's own page, from ../retro-wasm-builder's make serve, with a
// disk in drive A (its program starts as the ST boots), or none.
async function openAtarist(page: Page, disk: string, { embed = false } = {}) {
  const probe = await fetch(LOCAL_ATARIST + "machine.json").catch((e) => e);
  if (!(probe instanceof Response) || !probe.ok)
    throw new Error(
      `the Atari ST is not served at ${LOCAL_ATARIST}: run make serve in ../retro-wasm-builder (${probe})`,
    );
  const query = [embed ? "embed=1" : "", disk ? `disk=${disk}` : ""]
    .filter(Boolean)
    .join("&");
  await page.goto(LOCAL_ATARIST + "index.html" + (query ? "?" + query : ""));
  await page.waitForFunction(() => (window as any).rhcAtarist, null, {
    timeout: 60_000,
  });
  await page.evaluate(() => (window as any).rhcAtarist.ready);
  await page.waitForTimeout(25_000);
  return page;
}

test("captures the Atari ST pictures", async ({ browser }) => {
  test.setTimeout(6 * 60_000);

  // The desktop alone, for the window's Atari ST tab.
  const context = await browser.newContext({
    viewport: { width: 640, height: 400 },
  });
  const screenPage = await openAtarist(await context.newPage(), "", {
    embed: true,
  });
  const screen = await toWebp(
    screenPage,
    await screenPage.locator("#EstyJsOutput").screenshot(),
    { quality: WEBP_QUALITY, maxWidth: 640 },
  );
  writeFileSync(path.join(OUT_DIR, "atarist_screen.webp"), screen.webp);
  manifest["atarist_screen"] = { width: screen.width, height: screen.height };
  await context.close();

  // The ST in its own tab, a program running: a fresh ST each time.
  const shoot = async (name: string, disk: string, start: boolean) => {
    const ctx = await browser.newContext({
      viewport: { width: 1280, height: 720 },
    });
    const page = await openAtarist(await ctx.newPage(), disk);
    if (start) {
      await page.mouse.click(640, 360);
      await page.keyboard.down("Space");
      await page.waitForTimeout(120);
      await page.keyboard.up("Space");
      await page.waitForTimeout(3_000);
    }
    await save(page, name);
    await ctx.close();
  };

  await shoot("atarist_games", "nova", true);
  await shoot("atarist_demos", "stepback", false);

  writeManifest();
});

test("captures the Atari ST page pictures", async ({ browser }) => {
  test.setTimeout(4 * 60_000);
  mkdirSync(path.join(OUT_DIR, "og"), { recursive: true });

  const ana = await newSignedInUser(browser, "pc");
  try {
    await ana.chat.sendMessage("/atarist");
    await expect(ana.page.getByTestId("atarist-page-atarist")).toBeVisible();
    const shot = await save(ana.page, "atarist");
    writeFileSync(
      path.join(OUT_DIR, "og", "atarist.jpg"),
      await toCard(ana.page, shot, { ...CARD, fit: "crop" }),
    );
    manifest["og/atarist"] = { width: CARD.width, height: CARD.height };
  } finally {
    await closeUsers([ana]);
  }

  writeManifest();
});

const LOCAL_DSL = process.env.DSL_PC_BASE || "http://localhost:4001/dsl/";

// The DSL PC's own page, from ../retro-wasm-builder's make serve, booted
// from its CD (Enter skips the boot prompt). Dillo's welcome page comes up
// last, over the desktop's icons; once it is up, a terminal (Ctrl+Alt+Enter,
// JWM's key, which needs no focus) takes it off, and the PC is ready once the
// ATerm icon shows in the corner (the same wait as scripts/dsl_shots.mjs).
async function openDsl(page: Page, { embed = false } = {}): Promise<Page> {
  const probe = await fetch(LOCAL_DSL + "machine.json").catch((e) => e);
  if (!(probe instanceof Response) || !probe.ok)
    throw new Error(
      `the DSL PC is not served at ${LOCAL_DSL}: run make serve in ../retro-wasm-builder (${probe})`,
    );
  await page.goto(LOCAL_DSL + "index.html" + (embed ? "?embed=1" : ""));
  await page.waitForFunction(() => (window as any).rhcDsl, null, {
    timeout: 60_000,
  });
  await dslKeys(page, [0x1c, 0x9c]);
  const corner = () =>
    page.evaluate(() => {
      const canvas = document.querySelector(
        "#screen_container canvas",
      ) as HTMLCanvasElement | null;
      if (!canvas || canvas.width < 1024) return "booting";
      const context = canvas.getContext("2d")!;
      // Dillo's toolbar grey, then (once it is closed) the ATerm icon's.
      const [r, g, b] = context.getImageData(20, 20, 1, 1).data;
      if (r === 192 && g === 192 && b === 192) return "dillo";
      return Math.abs(r - 138) + Math.abs(g - 141) + Math.abs(b - 138) < 12
        ? "icon"
        : "empty";
    });
  const waitFor = async (wanted: string, seconds: number) => {
    for (let i = 0; i < seconds; i++) {
      if ((await corner()) === wanted) return true;
      await page.waitForTimeout(1_000);
    }
    return false;
  };
  if (!(await waitFor("dillo", 300)))
    throw new Error("DSL's welcome page never opened");
  for (let tries = 0; ; tries++) {
    await dslKeys(page, [0x1d, 0x38, 0x1c, 0x9c, 0xb8, 0x9d]);
    await page.waitForTimeout(3_000);
    await page.evaluate(() =>
      (window as any).rhcDsl.emulator.keyboard_send_text("killall dillo; exit"),
    );
    await page.waitForTimeout(300);
    await dslKeys(page, [0x1c, 0x9c]);
    if (await waitFor("icon", 20)) break;
    if (tries === 2) throw new Error("the DSL desktop never drew its icons");
  }
  await page.waitForTimeout(5_000);
  return page;
}

// Scancodes one at a time, as X reads held keys.
async function dslKeys(page: Page, codes: number[]) {
  for (const code of codes) {
    await page.evaluate(
      (c) => (window as any).rhcDsl.emulator.keyboard_send_scancodes([c]),
      code,
    );
    await page.waitForTimeout(80);
  }
}

// A program by its menu command, typed into an aterm (Ctrl+Alt+Enter,
// JWM's key) that closes once it is started.
async function runInDsl(page: Page, command: string) {
  await dslKeys(page, [0x1d, 0x38, 0x1c, 0x9c, 0xb8, 0x9d]);
  await page.waitForTimeout(3_000);
  await page.evaluate(
    (text) => (window as any).rhcDsl.emulator.keyboard_send_text(text),
    `nohup ${command} >/dev/null 2>&1 & sleep 1; exit`,
  );
  await page.waitForTimeout(300);
  await dslKeys(page, [0x1c, 0x9c]);
}

test("captures the DSL PC pictures", async ({ browser }) => {
  test.setTimeout(10 * 60_000);

  // The PC's desktop alone, for the window's DSL tab.
  const context = await browser.newContext({
    viewport: { width: 1024, height: 768 },
  });
  const screenPage = await openDsl(await context.newPage(), { embed: true });
  const screen = await toWebp(
    screenPage,
    await screenPage.locator("#screen_container canvas").screenshot(),
    { quality: WEBP_QUALITY, maxWidth: 640 },
  );
  writeFileSync(path.join(OUT_DIR, "dsl_screen.webp"), screen.webp);
  manifest["dsl_screen"] = { width: screen.width, height: screen.height };
  await context.close();

  // The PC in its own tab, running programs: a fresh PC each time.
  const shoot = async (name: string, commands: string[], wait: number) => {
    const ctx = await browser.newContext({
      viewport: { width: 1280, height: 720 },
    });
    const page = await openDsl(await ctx.newPage());
    for (const command of commands) {
      await runInDsl(page, command);
      await page.waitForTimeout(3_000);
    }
    await page.waitForTimeout(wait);
    await save(page, name);
    await ctx.close();
  };

  await shoot("dsl_games", ["ace_solitaire"], 4_000);
  await shoot("dsl_apps", ["/usr/bin/X11/mtpaint", "xcalc"], 4_000);

  writeManifest();
});

test("captures the DSL page pictures", async ({ browser }) => {
  test.setTimeout(4 * 60_000);
  mkdirSync(path.join(OUT_DIR, "og"), { recursive: true });

  const ana = await newSignedInUser(browser, "pc");
  try {
    await ana.chat.sendMessage("/dsl");
    await expect(ana.page.getByTestId("dsl-page-dsl")).toBeVisible();
    const shot = await save(ana.page, "dsl");
    writeFileSync(
      path.join(OUT_DIR, "og", "dsl.jpg"),
      await toCard(ana.page, shot, { ...CARD, fit: "crop" }),
    );
    manifest["og/dsl"] = { width: CARD.width, height: CARD.height };
  } finally {
    await closeUsers([ana]);
  }

  writeManifest();
});

const LOCAL_PDP11 = process.env.PDP11_PC_BASE || "http://localhost:4001/pdp11/";

// The PDP-11's own page, from ../retro-wasm-builder's make serve: it boots
// 2.11BSD and logs in as root by itself (window.rhcPdp11.ready).
async function openPdp11(page: Page, { embed = false } = {}): Promise<Page> {
  const probe = await fetch(LOCAL_PDP11 + "machine.json").catch((e) => e);
  if (!(probe instanceof Response) || !probe.ok)
    throw new Error(
      `the PDP-11 is not served at ${LOCAL_PDP11}: run make serve in ../retro-wasm-builder (${probe})`,
    );
  await page.goto(LOCAL_PDP11 + "index.html" + (embed ? "?embed=1" : ""));
  await page.waitForFunction(() => (window as any).rhcPdp11, null, {
    timeout: 60_000,
  });
  await page.evaluate(() => (window as any).rhcPdp11.ready);
  await page.waitForTimeout(1_500);
  return page;
}

// A command typed at the prompt, on a cleared screen.
async function runOnPdp11(page: Page, command: string, wait: number) {
  // The old lines scrolled off the terminal's screen (newlines to the display
  // only) and the console's scrollback emptied.
  await page.evaluate(() => {
    for (let i = 0; i < 30; i++) (window as any).vt52Write(0, 10);
    (document.getElementById("tty0_textarea") as HTMLTextAreaElement).value =
      "";
  });
  await page.evaluate(
    (text) => (window as any).rhcPdp11.type(text),
    command + "\r",
  );
  await page.waitForTimeout(wait);
}

test("captures the PDP-11 pictures", async ({ browser }) => {
  test.setTimeout(6 * 60_000);

  // The console logged in, for the window's PDP-11 tab.
  const context = await browser.newContext({
    viewport: { width: 1024, height: 640 },
  });
  const screenPage = await openPdp11(await context.newPage(), { embed: true });
  await runOnPdp11(screenPage, "uname -a; who", 3_000);
  const screen = await toWebp(
    screenPage,
    await screenPage.locator("#tty0_textarea").screenshot(),
    { quality: WEBP_QUALITY, maxWidth: 640 },
  );
  writeFileSync(path.join(OUT_DIR, "pdp11_screen.webp"), screen.webp);
  manifest["pdp11_screen"] = { width: screen.width, height: screen.height };
  await context.close();

  // The PC in its own tab, a program running: a fresh PC each time.
  const shoot = async (name: string, command: string, wait: number) => {
    const ctx = await browser.newContext({
      viewport: { width: 1280, height: 720 },
    });
    const page = await openPdp11(await ctx.newPage());
    await runOnPdp11(page, command, wait);
    await save(page, name);
    await ctx.close();
  };

  await shoot("pdp11_games", "/usr/games/robots", 5_000);
  await shoot("pdp11_tools", "cat /hello.c; cc /hello.c && ./a.out", 15_000);

  writeManifest();
});

test("captures the PDP-11 page pictures", async ({ browser }) => {
  test.setTimeout(4 * 60_000);
  mkdirSync(path.join(OUT_DIR, "og"), { recursive: true });

  const ana = await newSignedInUser(browser, "pc");
  try {
    await ana.chat.sendMessage("/pdp11");
    await expect(ana.page.getByTestId("pdp11-page-pdp11")).toBeVisible();
    const shot = await save(ana.page, "pdp11");
    writeFileSync(
      path.join(OUT_DIR, "og", "pdp11.jpg"),
      await toCard(ana.page, shot, { ...CARD, fit: "crop" }),
    );
    manifest["og/pdp11"] = { width: CARD.width, height: CARD.height };
  } finally {
    await closeUsers([ana]);
  }

  writeManifest();
});
