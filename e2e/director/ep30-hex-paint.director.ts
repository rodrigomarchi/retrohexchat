/**
 * Director — EP30, "Hex Paint: a robot for the channel, pixel by pixel".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/30-hex-paint/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (accessories.spec.ts: AC1, AC2, AC11).
 *
 * One drawing, from an empty grid to the channel. lumen, bytebard and kestrel
 * are in #pixel-art; Pixel opens Hex Paint and draws a robot, every stroke
 * made with the mouse by the tool the scene is about, then posts it.
 *
 * The drawing goes on from one scene to the next, so the scenes are filmed in
 * order: 1, 2, 3, 4, 5, then the cold open (the antenna's ball), 6 and 7.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { Browser, expect, Locator, Page, test } from "@playwright/test";
import { TestUser } from "../helpers/chatUsers";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage } from "../pages/ConnectPage";
import { Cast, Line } from "./cast";
import {
  cameraContext,
  filmCrew,
  pointAt,
  restCursor,
  shotFor,
  turnTipsOff,
  typeOnCamera,
} from "./shots";

const PASSWORD = "retro1998";
const CHANNEL = "#pixel-art";
const PIXEL = "Pixel";
const LUMEN = "lumen";
const BYTEBARD = "bytebard";
const KESTREL = "kestrel";
const FRIENDS = [LUMEN, BYTEBARD, KESTREL];

const EARLIER: Line[] = [
  { by: KESTREL, says: "drew a tiny cat yesterday, 16 pixels wide" },
  { by: BYTEBARD, says: "the channel still has no mascot though" },
];
const ASK: Line[] = [
  { by: LUMEN, says: "Pixel, can you draw us a mascot? a robot maybe?" },
];
const REPLIES: Line[] = [
  { by: LUMEN, says: "it's perfect, look at those cheeks" },
  { by: BYTEBARD, says: "he needs a name. Bolt?" },
  { by: KESTREL, says: "Bolt it is 🤖" },
];
const CAPTION = "meet our mascot";

/** The colours of the palette, by their place in it (the mIRC sixteen). */
const COLOUR = {
  white: 0,
  black: 1,
  red: 4,
  cyan: 11,
  blue: 12,
  grey: 14,
  silver: 15,
};

test.describe.configure({ mode: "serial" });

test.describe("EP30 Hex Paint", () => {
  let cast: Cast;
  let pixel: TestUser;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(8 * 60_000);
    cast = await Cast.assemble(browser, FRIENDS, PASSWORD);
    pixel = await person(browser, PIXEL, "Europe/Lisbon");
    cast.adopt(pixel);
    for (const who of [...FRIENDS.map((n) => cast.member(n)), pixel]) {
      await who.chat.sendMessage(`/join ${CHANNEL}`);
      await expect(who.chat.chatInput).toHaveAttribute(
        "placeholder",
        new RegExp(CHANNEL),
      );
    }
    await cast.play(EARLIER);
  });

  test.afterAll(async () => {
    await cast?.dismiss();
  });

  async function person(
    browser: Browser,
    nick: string,
    timezoneId: string,
  ): Promise<TestUser> {
    const ctx = await cameraContext(browser, nick, { timezoneId });
    const page = await ctx.newPage();
    const connect = new ConnectPage(page);
    const chat = new ChatPage(page);
    await connect.open();
    await connect.signIn(nick, PASSWORD);
    await chat.waitUntilConnected();
    await turnTipsOff(page, nick);
    await chat.waitUntilConnected();
    return { nick, chat, connect, page, ctx, password: PASSWORD };
  }

  const page = () => pixel.page;
  const paintWindow = () => page().getByTestId("paint-window");
  const canvas = () => page().getByTestId("hex-paint-canvas");

  /** The middle of a pixel of the 32-pixel drawing, on the page. */
  async function pixelAt(x: number, y: number) {
    const box = await canvas().boundingBox();
    if (!box) throw new Error("Hex Paint has no canvas");
    return {
      x: box.x + (box.width * (x + 0.5)) / 32,
      y: box.y + (box.height * (y + 0.5)) / 32,
    };
  }

  /** A press and a drag from one pixel to another, as a hand makes it. */
  async function stroke(
    from: [number, number],
    to: [number, number],
    button: "left" | "right" = "left",
  ) {
    const a = await pixelAt(...from);
    const b = await pixelAt(...to);
    await page().mouse.move(a.x, a.y, { steps: 6 });
    await page().mouse.down({ button });
    await page().mouse.move(b.x, b.y, { steps: 14 });
    await page().mouse.up({ button });
    await page().waitForTimeout(250);
  }

  const dot = (x: number, y: number, button: "left" | "right" = "left") =>
    stroke([x, y], [x, y], button);

  async function press(target: Locator, button: "left" | "right" = "left") {
    await pointAt(page(), target);
    await target.click({ button });
    await page().waitForTimeout(200);
  }

  const swatch = (colour: number) =>
    page().locator("#hex-paint-palette-colours label").nth(colour);
  const tool = (id: string) =>
    press(page().getByTestId(`hex-paint-tool-${id}`));

  /** A menu of Hex Paint's bar, then one of its items. */
  async function menu(label: string, item: string) {
    const menus = page()
      .getByTestId("hex-paint-menu-bar")
      .locator(".app-menu-bar__desktop-menu");
    const one = menus.filter({ hasText: label });
    await press(one.locator("button[data-menubar-trigger]"));
    await press(one.getByTestId(item));
  }

  /** A scene at the easel: the window framed, the lines cued. */
  async function atTheEasel(
    scene: number,
    action: (cue: (words: string) => Promise<void>) => Promise<void>,
  ) {
    await page().bringToFront();
    await filmCrew(
      { [PIXEL]: page() },
      shotFor(scene),
      async ({ cue, focus, pace }) => {
        await pace(250);
        await focus(paintWindow());
        await action(cue);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  }

  test("01 a mascot", async () => {
    test.setTimeout(4 * 60_000);
    await page().bringToFront();
    await restCursor(page());
    await filmCrew(
      { [PIXEL]: page() },
      shotFor(1),
      async ({ cue, focus, pace }) => {
        await pace(300);
        await focus(page().getByTestId("chat-message-list"));
        await cast.play(ASK);
        await cue("Pixel opens Hex Paint");
        await focus(null);
        const trigger = page().getByTestId("start-menu-accessories-submenu");
        const entry = page().getByTestId("start-menu-item-open_paint");
        await pixel.chat.openStartGroup(trigger, entry);
        // Straight onto the entry: a glide over the other rows would shut the submenu.
        await entry.click();
        await expect(canvas()).toBeVisible();
        await focus(paintWindow());
        await cue("File, New");
        await menu("File", "hex-paint-menu-new-32");
        await restCursor(page());
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("02 two colours", async () => {
    test.setTimeout(2 * 60_000);
    await atTheEasel(2, async (cue) => {
      await press(swatch(COLOUR.red));
      await press(swatch(COLOUR.black), "right");
      await cue("The pencil paints");
      await tool("pencil");
      // The antenna's stalk, in the right button's black.
      await stroke([15, 7], [15, 9], "right");
      await stroke([16, 7], [16, 9], "right");
      // A slip of the hand, and the eraser.
      await dot(22, 6, "right");
      await cue("The eraser takes");
      await tool("eraser");
      await dot(22, 6);
    });
  });

  test("03 shapes", async () => {
    test.setTimeout(2 * 60_000);
    await atTheEasel(3, async (cue) => {
      await press(swatch(COLOUR.silver));
      await tool("rect_fill");
      await stroke([8, 10], [23, 24]);
      await cue("Each shape also comes filled");
      await tool("rect");
      await stroke([8, 10], [23, 24], "right");
      await cue("A grey head");
      await tool("line");
      await stroke([12, 21], [19, 21], "right");
    });
  });

  test("04 mirror", async () => {
    test.setTimeout(2 * 60_000);
    await atTheEasel(4, async (cue) => {
      await press(page().getByTestId("hex-paint-mirror"));
      await cue("Pixel draws one cyan eye");
      await press(swatch(COLOUR.cyan));
      await tool("rect_fill");
      await stroke([11, 13], [13, 16]);
      await tool("pencil");
      await dot(12, 14, "right");
      await cue("The same goes for the ears");
      await press(swatch(COLOUR.red));
      await tool("rect_fill");
      await stroke([5, 14], [7, 19]);
    });
  });

  test("05 fill and fix", async () => {
    test.setTimeout(2 * 60_000);
    await atTheEasel(5, async (cue) => {
      await tool("rect");
      await stroke([10, 25], [21, 31], "right");
      await press(swatch(COLOUR.blue));
      await tool("bucket");
      await dot(15, 28);
      await cue("Pick colour takes");
      await tool("picker");
      await dot(6, 16);
      await tool("pencil");
      await dot(10, 19);
      await cue("Control Z undoes");
      await page().keyboard.press("Control+z");
      await page().waitForTimeout(900);
      await page().keyboard.press("Control+y");
    });
  });

  test("00 cold open", async () => {
    test.setTimeout(2 * 60_000);
    await atTheEasel(0, async (cue) => {
      await cue("A robot takes shape");
      await tool("ellipse_fill");
      await stroke([13, 3], [18, 7]);
      await press(swatch(COLOUR.white));
      await tool("pencil");
      await dot(14, 4);
      await cue("This is Hex Paint");
      await restCursor(page());
    });
  });

  test("06 to the channel", async () => {
    test.setTimeout(4 * 60_000);
    await page().bringToFront();
    await filmCrew(
      { [PIXEL]: page() },
      shotFor(6),
      async ({ cue, focus, pace }) => {
        await pace(300);
        await focus(paintWindow());
        await menu("File", "hex-paint-menu-post");
        const form = page().getByTestId("hex-paint-post-form");
        await expect(form).toBeVisible();
        await focus(form);
        await cue("Pixel adds a line of text");
        await typeOnCamera(
          page().getByTestId("hex-paint-post-caption"),
          CAPTION,
        );
        await press(page().getByTestId("hex-paint-post-submit"));
        await expect(form).toBeHidden();
        // Hex Paint closed, the channel in front: the drawing is kept for later.
        await press(paintWindow().locator("[data-window-control='close']"));
        await expect(paintWindow()).toBeHidden();
        await cue("The robot arrives as a picture");
        const row = pixel.chat.messageRows.filter({ hasText: CAPTION }).last();
        await expect(
          row.getByTestId("message-attachment-image-preview"),
        ).toBeVisible();
        await row.scrollIntoViewIfNeeded();
        await focus(row);
        await restCursor(page());
        await cast.play(REPLIES);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("07 keep it", async () => {
    test.setTimeout(2 * 60_000);
    await page().bringToFront();
    // Off camera: Hex Paint back in front of the chat.
    const trigger = page().getByTestId("start-menu-accessories-submenu");
    const entry = page().getByTestId("start-menu-item-open_paint");
    await pixel.chat.openStartGroup(trigger, entry);
    await entry.click();
    await expect(canvas()).toBeVisible();
    await atTheEasel(7, async (cue) => {
      await menu("View", "hex-paint-menu-grid");
      await menu("View", "hex-paint-menu-zoom-in");
      await page().waitForTimeout(1200);
      // Back to the whole robot before the line about keeping it.
      await menu("View", "hex-paint-menu-zoom-out");
      await cue("The drawing stays");
      await Promise.all([
        page().waitForEvent("download"),
        menu("File", "hex-paint-menu-save"),
      ]);
      await restCursor(page());
    });
  });
});
