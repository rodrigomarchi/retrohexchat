/**
 * @section AC - Accessories: Hex Paint, ASCII Art And Hex Radio
 * @flow AC1 [done] Hex Paint opens from Start > Accessories, a drag draws a line, Ctrl+Z takes it back
 * @flow AC2 [done] A drawing posted from Hex Paint reaches another member of the channel as a picture with its line of text
 * @flow AC3 [done] ASCII Art turns a word into a banner and posts it as one block that another member sees whole, with no flood ignore
 * @flow AC4 [done] Hex Paint's File > Open in ASCII Art opens ASCII Art on the drawing
 * @flow AC5 [done] A visitor who picks Start > Accessories > Hex Paint is asked to register
 * @flow AC6 [done] Both windows fit a phone, their menus on the rail
 * @flow AC13 [done] ASCII Art's banner: Solid blocks, Hash marks and With a shadow draw the letters differently; One colour, On a background, Rainbow and Two tones colour them, the letters in the colour clicked and the background in the one right-clicked; a long text wraps onto another banner; Edit > Copy puts the art on the clipboard with its colour codes
 * @flow AC14 [done] ASCII Art's picture tab: a picture chosen from the computer is drawn in colour blocks or in characters alone, as wide as the Width slider says, and posted as one block another member sees
 * @flow AC15 [done] ASCII Art on a phone: a word typed, Rainbow chosen by touch, File on the window's rail opens Post to channel, and the banner reaches the channel as one block, cut at the screen's edge with no scroll bars
 * @flow AC148 [done] Hex Paint's and ASCII Art's Help > About and Hex Radio's ? key open the program's sheet in a window over the chat: what it is, a picture, what else it does and its help topics, the same sheet its public page shows
 * @flow AC12 [done] Hex Paint by touch on a phone: a finger dragged across the grid draws a stroke, Mirror paints it on both halves, and a tap with Fill floods a shape
 * @flow AC11 [done] Hex Paint's whole toolbox: a right-click on the palette picks the second colour and the right button paints it, Mirror paints both halves, Fill floods a shape, Pick colour takes a pixel's colour, Redo brings an undone stroke back, View zooms and hides the grid, File > New 64 starts a bigger drawing, File > Save as PNG downloads the picture, and the drawing is still there after the page is reloaded
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import { devices, expect, Page, test } from "@playwright/test";
import {
  closeUsers,
  newSignedInUser,
  TestUser,
  uniqueChannel,
} from "../helpers/chatUsers";
import { shot } from "../helpers/screenshots";
import { e2eBaseURL } from "../helpers/env";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage, uniqueNickname } from "../pages/ConnectPage";

const DRAFT_KEY = "retrohex.paint.draft";

// The pixels Hex Paint keeps in the browser: "<size>:" then one character a
// pixel, "." for a clear one.
async function paintedPixels(page: Page): Promise<number> {
  return page.evaluate((key) => {
    const draft = window.localStorage.getItem(key) ?? "";
    return [...(draft.split(":")[1] ?? "")].filter((c) => c !== ".").length;
  }, DRAFT_KEY);
}

async function openFromAccessories(
  user: TestUser,
  item: "open_paint" | "open_ascii_art",
) {
  const trigger = user.page.getByTestId("start-menu-accessories-submenu");
  const entry = user.page.getByTestId(`start-menu-item-${item}`);
  await user.chat.openStartGroup(trigger, entry);
  await entry.click();
}

async function openPaint(user: TestUser) {
  await openFromAccessories(user, "open_paint");
  const canvas = user.page.getByTestId("hex-paint-canvas");
  await expect(canvas).toBeVisible();
  // The hook draws the canvas at the drawing's size times the zoom.
  await expect
    .poll(() => canvas.evaluate((el: HTMLCanvasElement) => el.width))
    .toBeGreaterThan(32);
  return canvas;
}

// A drag across the drawing, from one fraction of it to another.
async function drag(
  page: Page,
  canvas: ReturnType<Page["getByTestId"]>,
  from: number[],
  to: number[],
) {
  const box = (await canvas.boundingBox())!;
  const at = ([x, y]: number[]) => [
    box.x + box.width * x,
    box.y + box.height * y,
  ];
  const [x0, y0] = at(from);
  const [x1, y1] = at(to);
  await page.mouse.move(x0, y0);
  await page.mouse.down();
  await page.mouse.move(x1, y1, { steps: 8 });
  await page.mouse.up();
}

// A menu of the window's bar, then one of its items — the desktop menu's, not
// the copy the phone's drawer carries.
async function menu(page: Page, window: string, label: string, item: string) {
  const menus = page
    .getByTestId(`${window}-menu-bar`)
    .locator(".app-menu-bar__desktop-menu");
  const menu = menus.filter({ hasText: label });
  await menu.locator("button[data-menubar-trigger]").click();
  await menu.getByTestId(item).click();
}

test("Hex Paint draws, undoes and posts a picture another member sees (AC1, AC2)", async ({
  browser,
}) => {
  const ana = await newSignedInUser(browser, "pnta");
  const beto = await newSignedInUser(browser, "pntb");
  const channel = uniqueChannel("pnt");

  try {
    for (const user of [ana, beto])
      await user.chat.sendMessage(`/join ${channel}`);

    const canvas = await openPaint(ana);
    await shot(ana.page.getByTestId("paint-window"), "hex paint open");

    // AC1: a pencil drag paints a run of pixels; Ctrl+Z takes the stroke back.
    await ana.page.locator("#hex-paint-palette-colours label").nth(4).click();
    await drag(ana.page, canvas, [0.2, 0.2], [0.8, 0.6]);
    await expect.poll(() => paintedPixels(ana.page)).toBeGreaterThan(10);
    await ana.page.keyboard.press("Control+z");
    await expect.poll(() => paintedPixels(ana.page)).toBe(0);

    // A filled rectangle chosen by its key, and an ellipse from the toolbar.
    await canvas.click({ position: { x: 1, y: 1 } });
    await ana.page.keyboard.press("Shift+R");
    await expect(
      ana.page.getByTestId("hex-paint-tool-rect_fill"),
    ).toHaveAttribute("aria-pressed", "true");
    await drag(ana.page, canvas, [0.1, 0.1], [0.5, 0.5]);
    await ana.page.getByTestId("hex-paint-tool-ellipse").click();
    await drag(ana.page, canvas, [0.5, 0.5], [0.9, 0.9]);
    await expect.poll(() => paintedPixels(ana.page)).toBeGreaterThan(50);
    await shot(ana.page.getByTestId("paint-window"), "a drawing");

    // AC2: File > Post to channel… shows the picture and where it goes.
    await menu(ana.page, "hex-paint", "File", "hex-paint-menu-post");
    const dialog = ana.page.getByTestId("hex-paint-post-form");
    await expect(dialog).toBeVisible();
    await expect(
      ana.page.getByTestId("hex-paint-post-preview").locator("img"),
    ).toBeVisible();
    await expect(ana.page.getByTestId("hex-paint-post-submit")).toBeEnabled();
    await ana.page
      .getByTestId("hex-paint-post-caption")
      .fill("a box and a ball");
    await shot(ana.page.getByTestId("paint-window"), "post dialog");
    await ana.page.getByTestId("hex-paint-post-submit").click();
    await expect(dialog).toBeHidden();

    await beto.chat.expectMessageVisible("a box and a ball");
    const row = beto.chat.messageRows
      .filter({ hasText: "a box and a ball" })
      .last();
    await expect(
      row.getByTestId("message-attachment-image-preview"),
    ).toBeVisible();
    await shot(beto.page, "the drawing in the channel");
  } finally {
    await closeUsers([ana, beto]);
  }
});

// The draft's pixels, a character each: a colour's index in hex, "." for clear.
async function draft(page: Page): Promise<{ size: number; pixels: string }> {
  return page.evaluate((key) => {
    const [size, pixels] = (window.localStorage.getItem(key) ?? "0:").split(
      ":",
    );
    return { size: Number(size), pixels };
  }, DRAFT_KEY);
}

const at = (d: { size: number; pixels: string }, x: number, y: number) =>
  d.pixels[y * d.size + x];

test("Hex Paint's whole toolbox (AC11)", async ({ browser }) => {
  const ana = await newSignedInUser(browser, "pntc");
  try {
    const canvas = await openPaint(ana);
    const swatches = ana.page.locator("#hex-paint-palette-colours label");
    // A pixel's middle, by its column and row on the 32-pixel drawing.
    const point = (x: number, y: number) => [(x + 0.5) / 32, (y + 0.5) / 32];
    const pressAt = async (x: number, y: number, button: "left" | "right") => {
      const box = (await canvas.boundingBox())!;
      const [fx, fy] = point(x, y);
      await ana.page.mouse.click(
        box.x + box.width * fx,
        box.y + box.height * fy,
        {
          button,
        },
      );
    };

    // The first colour by a click on the palette, the second by a right-click;
    // the left button paints the first, the right button the second.
    await swatches.nth(4).click();
    await swatches.nth(2).click({ button: "right" });
    await pressAt(1, 1, "left");
    await pressAt(1, 3, "right");
    await expect.poll(async () => at(await draft(ana.page), 1, 1)).toBe("4");
    expect(at(await draft(ana.page), 1, 3)).toBe("2");

    // Mirror: the stroke on one half is painted on the other half too.
    await ana.page.getByTestId("hex-paint-mirror").click();
    await expect(ana.page.getByTestId("hex-paint-mirror")).toHaveAttribute(
      "aria-pressed",
      "true",
    );
    await pressAt(3, 6, "left");
    await expect.poll(async () => at(await draft(ana.page), 28, 6)).toBe("4");
    await ana.page.getByTestId("hex-paint-mirror").click();

    // A rectangle's outline, then Fill floods its inside in the second colour.
    await ana.page.getByTestId("hex-paint-tool-rect").click();
    await drag(ana.page, canvas, point(10, 10), point(20, 20));
    await ana.page.getByTestId("hex-paint-tool-bucket").click();
    await pressAt(15, 15, "right");
    await expect.poll(async () => at(await draft(ana.page), 15, 15)).toBe("2");
    expect(at(await draft(ana.page), 10, 15)).toBe("4");
    // Outside the outline, nothing changed.
    expect(at(await draft(ana.page), 25, 15)).toBe(".");
    await shot(ana.page.getByTestId("paint-window"), "mirror and fill");

    // Pick colour takes the colour of a pixel as the first colour.
    await ana.page.getByTestId("hex-paint-tool-picker").click();
    await pressAt(15, 15, "left");
    await ana.page.getByTestId("hex-paint-tool-pencil").click();
    await pressAt(30, 30, "left");
    await expect.poll(async () => at(await draft(ana.page), 30, 30)).toBe("2");

    // Undo, then Redo from the Edit menu brings the stroke back.
    await ana.page.keyboard.press("Control+z");
    await expect.poll(async () => at(await draft(ana.page), 30, 30)).toBe(".");
    await menu(ana.page, "hex-paint", "Edit", "hex-paint-menu-redo");
    await expect.poll(async () => at(await draft(ana.page), 30, 30)).toBe("2");

    // View: a zoom in makes the picture bigger; the grid goes and comes back.
    const width = () => canvas.evaluate((el: HTMLCanvasElement) => el.width);
    const before = await width();
    await menu(ana.page, "hex-paint", "View", "hex-paint-menu-zoom-in");
    await expect.poll(width).toBeGreaterThan(before);
    const picture = () =>
      canvas.evaluate((el: HTMLCanvasElement) => el.toDataURL());
    const gridded = await picture();
    await menu(ana.page, "hex-paint", "View", "hex-paint-menu-grid");
    await expect.poll(picture).not.toBe(gridded);
    await menu(ana.page, "hex-paint", "View", "hex-paint-menu-zoom-out");

    // File > Save as PNG downloads the picture.
    const [download] = await Promise.all([
      ana.page.waitForEvent("download"),
      menu(ana.page, "hex-paint", "File", "hex-paint-menu-save"),
    ]);
    expect(download.suggestedFilename()).toBe("hex-paint-32.png");
    const png = await download.createReadStream();
    const head: Buffer = await new Promise((resolve) =>
      png.once("data", (chunk) => resolve(chunk as Buffer)),
    );
    expect(head.subarray(1, 4).toString()).toBe("PNG");

    // The drawing is kept in the browser: a reload, Hex Paint again, the same picture.
    const kept = await draft(ana.page);
    await ana.page.reload();
    await ana.chat.waitUntilConnected();
    await openPaint(ana);
    await expect.poll(() => draft(ana.page)).toEqual(kept);

    // File > New 64 starts a bigger, empty drawing.
    await menu(ana.page, "hex-paint", "File", "hex-paint-menu-new-64");
    await expect.poll(async () => (await draft(ana.page)).size).toBe(64);
    expect((await draft(ana.page)).pixels).toMatch(/^\.+$/);
  } finally {
    await closeUsers([ana]);
  }
});

test("ASCII Art posts a banner as one block, and opens on the Hex Paint drawing (AC3, AC4)", async ({
  browser,
}) => {
  const ana = await newSignedInUser(browser, "asca");
  const beto = await newSignedInUser(browser, "ascb");
  const channel = uniqueChannel("asc");

  try {
    for (const user of [ana, beto])
      await user.chat.sendMessage(`/join ${channel}`);

    // AC3: a word in rainbow blocks.
    await openFromAccessories(ana, "open_ascii_art");
    const window = ana.page.getByTestId("ascii-art-window");
    await expect(window).toBeVisible();
    await ana.page.getByTestId("ascii-art-text").fill("HELLO");
    const scheme = ana.page.getByTestId("ascii-scheme");
    await scheme.locator("button").first().click();
    await scheme.getByRole("option", { name: "Rainbow" }).click();
    // The choice shows on the closed list, as the browser made it.
    await expect(scheme.locator(".select-content")).toBeHidden();
    await expect(scheme.locator(".select-value")).toHaveAttribute(
      "data-content",
      "Rainbow",
    );
    const preview = ana.page.getByTestId("ascii-art-preview");
    await expect(preview.locator("pre.irc-art")).toContainText("█");
    await expect(
      preview.locator("pre.irc-art span[class*='irc-fg-']").first(),
    ).toBeVisible();
    await shot(window, "ascii art banner");

    await menu(ana.page, "ascii-art", "File", "ascii-art-menu-post");
    await expect(
      ana.page.getByTestId("ascii-art-post-preview").locator("pre.irc-art"),
    ).toBeVisible();
    await shot(window, "ascii art post dialog");
    await ana.page.getByTestId("ascii-art-post-submit").click();

    const block = beto.chat.messageList.locator("pre.irc-art").last();
    await expect(block).toBeVisible();
    // One message, five rows of the font, and the author not ignored for a flood.
    expect((await block.innerText()).split("\n").length).toBeGreaterThanOrEqual(
      5,
    );
    await expect(
      beto.chat.messageRows.filter({ has: beto.page.locator("pre.irc-art") }),
    ).toHaveCount(1);
    await expect(beto.chat.messageList).not.toContainText("auto-ignored");
    await shot(beto.page, "the banner in the channel");

    // AC4: Hex Paint hands its drawing over.
    const canvas = await openPaint(ana);
    await drag(ana.page, canvas, [0.1, 0.5], [0.9, 0.5]);
    await menu(ana.page, "hex-paint", "File", "hex-paint-menu-to-ascii");
    await expect(window).toBeVisible();
    await expect(
      ana.page.getByTestId("ascii-art-source-paint"),
    ).toHaveAttribute("data-state", "active");
    await expect(preview.locator("pre.irc-art")).toContainText(/[▀▄█]/);
    await shot(window, "ascii art from hex paint");
  } finally {
    await closeUsers([ana, beto]);
  }
});

test("a visitor is asked to register for Hex Paint (AC5)", async ({
  browser,
}) => {
  const ctx = await browser.newContext();
  const page = await ctx.newPage();
  try {
    await page.goto("/");
    await page.waitForFunction(
      () =>
        !!document
          .querySelector("[data-phx-main]")
          ?.classList.contains("phx-connected"),
    );
    const entry = page.getByTestId("start-menu-item-open_paint");
    await new ChatPage(page).openStartGroup(
      page.getByTestId("start-menu-accessories-submenu"),
      entry,
    );
    await entry.click();
    await expect(page.getByTestId("document-window-connect")).toBeVisible();
    await expect(page.getByTestId("document-window-connect")).toContainText(
      "Hex Paint",
    );
    await expect(page.getByTestId("paint-window")).toHaveCount(0);
    await shot(page, "visitor asked to register");
  } finally {
    await ctx.close();
  }
});

test("both windows fit a phone (AC6)", async ({ browser }) => {
  const user = await newSignedInUser(browser, "pnph");
  const phone = await user.ctx.newPage();
  await phone.setViewportSize({ width: 390, height: 844 });

  try {
    await phone.goto("/");
    await phone.waitForFunction(
      () =>
        !!document
          .querySelector("[data-phx-main]")
          ?.classList.contains("phx-connected"),
    );
    for (const [command, testid] of [
      ["/paint", "paint-window"],
      ["/ascii", "ascii-art-window"],
    ]) {
      const input = phone.getByTestId("chat-input-field");
      await input.fill(command);
      await input.press("Enter");
      const window = phone.getByTestId(testid);
      await expect(window).toBeVisible();
      await expect(window).toBeInViewport({ ratio: 0.95 });
      await shot(phone, `${testid} on a phone`);
      await window.locator("[data-window-control='close']").click();
      await expect(window).toBeHidden();
    }
  } finally {
    await closeUsers([user]);
  }
});

test("Hex Paint by touch on a phone (AC12)", async ({ browser }) => {
  const PIXEL_5 = devices["Pixel 5"];
  const ctx = await browser.newContext({
    viewport: PIXEL_5.viewport,
    userAgent: PIXEL_5.userAgent,
    deviceScaleFactor: PIXEL_5.deviceScaleFactor,
    isMobile: PIXEL_5.isMobile,
    hasTouch: PIXEL_5.hasTouch,
    baseURL: e2eBaseURL(),
  });
  try {
    const page = await ctx.newPage();
    const connect = new ConnectPage(page);
    await connect.open();
    await connect.enterNickname(uniqueNickname("pntt"));
    await connect.registerWithPassword("pass12345");
    const chat = new ChatPage(page);
    await chat.waitUntilConnected();

    await chat.sendMessage("/paint");
    const canvas = page.getByTestId("hex-paint-canvas");
    await expect(canvas).toBeInViewport({ ratio: 1 });
    await expect
      .poll(() => canvas.evaluate((el: HTMLCanvasElement) => el.width))
      .toBeGreaterThan(32);
    const box = (await canvas.boundingBox())!;
    const point = (x: number, y: number) => ({
      x: box.x + (box.width * (x + 0.5)) / 32,
      y: box.y + (box.height * (y + 0.5)) / 32,
    });
    const cdp = await ctx.newCDPSession(page);
    const touch = async (
      type: "touchStart" | "touchMove" | "touchEnd",
      at?: { x: number; y: number },
    ) =>
      cdp.send("Input.dispatchTouchEvent", {
        type,
        touchPoints: at ? [{ x: at.x, y: at.y, id: 1 }] : [],
      });
    // A finger dragged from one pixel to another, a step at a time.
    const fingerDrag = async (from: [number, number], to: [number, number]) => {
      await touch("touchStart", point(...from));
      for (let i = 1; i <= 10; i++) {
        const x = from[0] + ((to[0] - from[0]) * i) / 10;
        const y = from[1] + ((to[1] - from[1]) * i) / 10;
        await touch("touchMove", point(x, y));
      }
      await touch("touchEnd");
    };

    await page.locator("#hex-paint-palette-colours label").nth(4).tap();
    await page.getByTestId("hex-paint-mirror").tap();
    await expect(page.getByTestId("hex-paint-mirror")).toHaveAttribute(
      "aria-pressed",
      "true",
    );
    // A rectangle's outline drawn by a finger, on both halves at once.
    await page.getByTestId("hex-paint-tool-rect").tap();
    await fingerDrag([4, 4], [12, 12]);
    await expect.poll(async () => at(await draft(page), 4, 8)).toBe("4");
    expect(at(await draft(page), 27, 8)).toBe("4");

    // A tap with Fill floods the inside of both.
    await page.locator("#hex-paint-palette-colours label").nth(12).tap();
    await page.getByTestId("hex-paint-tool-bucket").tap();
    await touch("touchStart", point(8, 8));
    await touch("touchEnd");
    await expect.poll(async () => at(await draft(page), 8, 8)).toBe("c");
    expect(at(await draft(page), 23, 8)).toBe("c");
    expect(at(await draft(page), 16, 20)).toBe(".");
    await shot(page, "hex paint by touch");
  } finally {
    await ctx.close();
  }
});

// A select of ASCII Art's, opened and set to one of its options.
async function choose(page: Page, name: string, option: string) {
  const select = page.getByTestId(name);
  await select.locator("button").first().click();
  await select.getByRole("option", { name: option }).click();
  await expect(select.locator(".select-value")).toHaveAttribute(
    "data-content",
    option,
  );
}

test("ASCII Art's banner: styles, colours, wrapping and Copy (AC13)", async ({
  browser,
}) => {
  const ana = await newSignedInUser(browser, "ascc");
  try {
    await ana.ctx.grantPermissions(["clipboard-read", "clipboard-write"]);
    await openFromAccessories(ana, "open_ascii_art");
    const art = ana.page
      .getByTestId("ascii-art-preview")
      .locator("pre.irc-art");
    await ana.page.getByTestId("ascii-art-text").fill("PARTY");

    // The three styles draw the same letters with different characters.
    const drawn: Record<string, string> = {};
    for (const style of ["Solid blocks", "Hash marks", "With a shadow"]) {
      await choose(ana.page, "ascii-style", style);
      await expect
        .poll(() => art.innerText())
        .not.toBe(drawn["Solid blocks"] ?? "");
      drawn[style] = await art.innerText();
    }
    expect(drawn["Solid blocks"]).toContain("█");
    expect(drawn["Hash marks"]).toContain("#");
    expect(new Set(Object.values(drawn)).size).toBe(3);
    await choose(ana.page, "ascii-style", "Solid blocks");

    // The letters take the colour clicked; On a background adds the one right-clicked.
    const swatches = ana.page.locator("#ascii-art-palette-colours label");
    await swatches.nth(12).click();
    await expect(art.locator("span.irc-fg-12").first()).toBeVisible();
    await swatches.nth(8).click({ button: "right" });
    await choose(ana.page, "ascii-scheme", "On a background");
    await expect(art.locator("span[class*='irc-bg-8']").first()).toBeVisible();
    // A rainbow paints the letters in several colours; two tones in two.
    await choose(ana.page, "ascii-scheme", "Rainbow");
    const colours = () =>
      art.evaluate(
        (el) =>
          new Set(
            [...el.querySelectorAll("span")].flatMap((s) =>
              [...s.classList].filter((c) => c.startsWith("irc-fg-")),
            ),
          ).size,
      );
    await expect.poll(colours).toBeGreaterThan(3);
    await choose(ana.page, "ascii-scheme", "Two tones");
    await expect.poll(colours).toBe(2);
    await shot(ana.page.getByTestId("ascii-art-window"), "ascii art two tones");

    // A text too wide for one banner goes on to another, under it.
    const lines = async () => (await art.innerText()).split("\n").length;
    const one = await lines();
    await ana.page.getByTestId("ascii-art-text").fill("HAPPY BIRTHDAY");
    await expect.poll(lines).toBeGreaterThan(one + 4);

    // Edit > Copy: the art on the clipboard, with its colour codes.
    await menu(ana.page, "ascii-art", "Edit", "ascii-art-menu-copy");
    await expect
      .poll(() => ana.page.evaluate(() => navigator.clipboard.readText()))
      .toContain("\u0003");
  } finally {
    await closeUsers([ana]);
  }
});

test("ASCII Art turns a picture into art and posts it (AC14)", async ({
  browser,
}) => {
  const ana = await newSignedInUser(browser, "ascd");
  const beto = await newSignedInUser(browser, "asce");
  const channel = uniqueChannel("ascp");
  try {
    for (const user of [ana, beto])
      await user.chat.sendMessage(`/join ${channel}`);
    await openFromAccessories(ana, "open_ascii_art");
    await ana.page.getByTestId("ascii-art-source-image").click();
    await ana.page
      .getByTestId("ascii-art-file")
      .setInputFiles("fixtures/birthday-cake.png");
    const art = ana.page
      .getByTestId("ascii-art-preview")
      .locator("pre.irc-art");
    // Colour blocks: half blocks in the chat's colours, sixty columns wide.
    await expect(art).toContainText(/[▀▄█]/);
    const width = async () =>
      Math.max(...(await art.innerText()).split("\n").map((l) => l.length));
    expect(await width()).toBe(60);
    await expect(art.locator("span[class*='irc-fg-']").first()).toBeVisible();
    await shot(ana.page.getByTestId("ascii-art-window"), "the cake in blocks");

    // Characters alone: the brightness ramp, no colour.
    await choose(ana.page, "ascii-mode", "Characters");
    await expect(art).not.toContainText(/[▀▄█]/);
    await expect(art).toContainText(/[@%#*+=:.-]/);
    await expect(art.locator("span[class*='irc-fg-']")).toHaveCount(0);

    // The Width slider: narrower art.
    const before = await width();
    const slider = ana.page.getByTestId("ascii-art-columns");
    await slider.focus();
    for (let i = 0; i < 10; i++) await ana.page.keyboard.press("ArrowLeft");
    await expect.poll(width).toBeLessThan(before);

    // Back to colour, and posted as one block.
    await choose(ana.page, "ascii-mode", "Colour blocks");
    await menu(ana.page, "ascii-art", "File", "ascii-art-menu-post");
    await ana.page.getByTestId("ascii-art-post-submit").click();
    const block = beto.chat.messageList.locator("pre.irc-art").last();
    await expect(block).toBeVisible();
    await expect(block).toContainText(/[▀▄█]/);
    await expect(
      beto.chat.messageRows.filter({ has: beto.page.locator("pre.irc-art") }),
    ).toHaveCount(1);
    await shot(beto.page, "the cake in the channel");
  } finally {
    await closeUsers([ana, beto]);
  }
});

test("ASCII Art posts a banner from a phone (AC15)", async ({ browser }) => {
  const PIXEL_5 = devices["Pixel 5"];
  const ctx = await browser.newContext({
    viewport: PIXEL_5.viewport,
    userAgent: PIXEL_5.userAgent,
    deviceScaleFactor: PIXEL_5.deviceScaleFactor,
    isMobile: PIXEL_5.isMobile,
    hasTouch: PIXEL_5.hasTouch,
    baseURL: e2eBaseURL(),
  });
  try {
    const page = await ctx.newPage();
    const connect = new ConnectPage(page);
    await connect.open();
    await connect.enterNickname(uniqueNickname("ascm"));
    await connect.registerWithPassword("pass12345");
    const chat = new ChatPage(page);
    await chat.waitUntilConnected();

    await chat.sendMessage("/ascii");
    const window = page.getByTestId("ascii-art-window");
    await expect(window).toBeInViewport({ ratio: 0.95 });
    await page.getByTestId("ascii-art-text").fill("HOORAY");
    const scheme = page.getByTestId("ascii-scheme");
    await scheme.locator("button").first().tap();
    await scheme.getByRole("option", { name: "Rainbow" }).tap();
    await expect(scheme.locator(".select-value")).toHaveAttribute(
      "data-content",
      "Rainbow",
    );

    // File, on the window's rail, then Post to channel… in its drawer.
    const bar = page.getByTestId("ascii-art-menu-bar");
    await bar.getByTestId("app-mobile-menu-rail-file").tap();
    const drawer = bar.locator("[data-menubar-dropdown]:not(.u-hidden)");
    await drawer.getByTestId("ascii-art-menu-post").tap();
    const submit = page.getByTestId("ascii-art-post-submit");
    await expect(submit).toBeInViewport();
    await submit.tap();
    await expect(submit).toBeHidden();
    await window.locator("[data-window-control='close']").tap();

    const block = chat.messageList.locator("pre.irc-art").last();
    await expect(block).toBeVisible();
    await expect(block.locator("span[class*='irc-fg-']").first()).toBeVisible();
    // Wider than the phone: the block is cut at its own edge, with no scroll
    // bars, and the page does not scroll either.
    const cut = await block.evaluate((el) => ({
      wider: el.scrollWidth > el.clientWidth,
      overflow: getComputedStyle(el).overflowX,
    }));
    expect(cut).toEqual({ wider: true, overflow: "hidden" });
    expect(
      await page.evaluate(() => document.documentElement.scrollWidth),
    ).toBeLessThanOrEqual(PIXEL_5.viewport.width + 1);
    await shot(page, "ascii banner from a phone");
  } finally {
    await ctx.close();
  }
});

test("each program's About opens its sheet over the chat (AC148)", async ({
  browser,
}) => {
  const ana = await newSignedInUser(browser, "abts");

  try {
    for (const program of ["paint", "ascii-art"]) {
      await ana.page.goto(`/?open=${program}`);
      const bar = program === "paint" ? "hex-paint" : "ascii-art";
      await expect(ana.page.getByTestId(`${bar}-menu-bar`)).toBeVisible();
      await menu(ana.page, bar, "Help", `${program}-menu-about`);
      const sheet = ana.page.getByTestId(`${program}-about-window`);
      await expect(sheet).toBeVisible();
      // In the chat the sheet's title is an h2: the page's h1 is the page's.
      await expect(sheet.locator("h2").first()).toBeVisible();
      await sheet.getByTestId(`${program}-tab-help`).click();
      await expect(
        sheet.getByTestId("pc-help").locator("a").first(),
      ).toBeVisible();
      await shot(ana.page, `${program} about`);
    }

    await ana.page.goto("/?open=radio");
    await ana.page.getByTestId("hex-radio-about").click();
    const radio = ana.page.getByTestId("radio-about-window");
    await expect(radio).toBeVisible();
    await radio.getByTestId("radio-tab-sound").click();
    await expect(radio.getByTestId("radio-pane")).toBeVisible();
    await shot(ana.page, "radio about");
  } finally {
    await closeUsers([ana]);
  }
});
