/**
 * Director — EP31, "ASCII Art: a birthday in text".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/31-ascii-art/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (accessories.spec.ts: AC3, AC13, AC14).
 *
 * A birthday in #pixel-art: Pixel opens ASCII Art, makes a banner — its
 * styles, its colours — and posts it, then turns a picture of a cake
 * (`fixtures/birthday-cake.png`) into art and posts that too.
 *
 * Filmed in the order 1, 2, 3, 4, 5, 6, then the cold open (the channel with
 * both), then 7.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import path from "node:path";
import { Browser, expect, Locator, test } from "@playwright/test";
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
const CAKE = path.resolve(__dirname, "../fixtures/birthday-cake.png");

const EARLIER: Line[] = [
  { by: LUMEN, says: "brb, lunch with my family" },
  { by: KESTREL, says: "psst, it's lumen's birthday today 🎂" },
];
const PLAN: Line[] = [
  { by: BYTEBARD, says: "let's surprise lumen in here, something big" },
];
const MOVED: Line[] = [{ by: LUMEN, says: "wait, is that for me?? 😭" }];
const CHEERS: Line[] = [
  { by: BYTEBARD, says: "the cake even has candles" },
  { by: LUMEN, says: "best channel ever, thank you all" },
  { by: KESTREL, says: "🎉🎉🎉" },
];

/** The colours of the palette, by their place in it (the mIRC sixteen). */
const COLOUR = { yellow: 8, blue: 12 };

test.describe.configure({ mode: "serial" });

test.describe("EP31 ASCII Art", () => {
  let cast: Cast;
  let pixel: TestUser;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(8 * 60_000);
    cast = await Cast.assemble(browser, FRIENDS, PASSWORD);
    pixel = await person(browser, PIXEL, "Europe/Lisbon");
    await pixel.ctx.grantPermissions(["clipboard-read", "clipboard-write"]);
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
  const artWindow = () => page().getByTestId("ascii-art-window");
  const preview = () => page().getByTestId("ascii-art-preview");
  const blocks = () =>
    pixel.chat.messageRows.filter({ has: page().locator("pre.irc-art") });

  async function press(target: Locator, button: "left" | "right" = "left") {
    await pointAt(page(), target);
    await target.click({ button });
    await page().waitForTimeout(200);
  }

  const swatch = (colour: number) =>
    page().locator("#ascii-art-palette-colours label").nth(colour);

  /** One of the window's selects, opened and set. */
  async function choose(name: string, option: string) {
    const select = page().getByTestId(name);
    await press(select.locator("button").first());
    await press(select.getByRole("option", { name: option }));
    await expect(select.locator(".select-value")).toHaveAttribute(
      "data-content",
      option,
    );
  }

  /** A menu of the window's bar, then one of its items. */
  async function menu(label: string, item: string) {
    const menus = page()
      .getByTestId("ascii-art-menu-bar")
      .locator(".app-menu-bar__desktop-menu");
    const one = menus.filter({ hasText: label });
    await press(one.locator("button[data-menubar-trigger]"));
    await press(one.getByTestId(item));
  }

  /** File > Post to channel… and Post, then the window closed, the channel in front. */
  async function post() {
    await menu("File", "ascii-art-menu-post");
    const submit = page().getByTestId("ascii-art-post-submit");
    await expect(submit).toBeVisible();
    await press(submit);
    await expect(submit).toBeHidden();
    await press(artWindow().locator("[data-window-control='close']"));
    await expect(artWindow()).toBeHidden();
  }

  /** Off camera: ASCII Art open again over the channel. */
  async function reopen() {
    await pixel.chat.sendMessage("/ascii");
    await expect(artWindow()).toBeVisible();
  }

  async function atTheWindow(
    scene: number,
    action: (
      cue: (words: string) => Promise<void>,
      focus: (target: Locator | null) => Promise<void>,
    ) => Promise<void>,
  ) {
    await page().bringToFront();
    await filmCrew(
      { [PIXEL]: page() },
      shotFor(scene),
      async ({ cue, focus, pace }) => {
        await pace(250);
        await focus(artWindow());
        await action(cue, focus);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  }

  test("01 a surprise", async () => {
    test.setTimeout(4 * 60_000);
    await page().bringToFront();
    await restCursor(page());
    await filmCrew(
      { [PIXEL]: page() },
      shotFor(1),
      async ({ cue, focus, pace }) => {
        await pace(300);
        await focus(page().getByTestId("chat-message-list"));
        await cast.play(PLAN);
        await cue("Pixel types slash ASCII");
        await focus(null);
        await typeOnCamera(pixel.chat.chatInput, "/ascii");
        await pixel.chat.chatInput.press("Enter");
        await expect(artWindow()).toBeVisible();
        await cue("The Text tab");
        await focus(artWindow());
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("02 three styles", async () => {
    test.setTimeout(2 * 60_000);
    await atTheWindow(2, async (cue) => {
      await press(page().getByTestId("ascii-art-text"));
      await typeOnCamera(
        page().getByTestId("ascii-art-text"),
        "HAPPY BIRTHDAY",
      );
      await expect(preview().locator("pre.irc-art")).toContainText("█");
      await cue("Hash marks");
      await choose("ascii-style", "Hash marks");
      await cue("With a shadow");
      await choose("ascii-style", "With a shadow");
    });
  });

  test("03 colours", async () => {
    test.setTimeout(2 * 60_000);
    await atTheWindow(3, async (cue) => {
      await press(swatch(COLOUR.blue));
      await press(swatch(COLOUR.yellow), "right");
      await cue("On a background");
      await choose("ascii-scheme", "On a background");
      await cue("Rainbow runs stripes");
      await choose("ascii-scheme", "Rainbow");
      await page().waitForTimeout(1500);
      await choose("ascii-scheme", "Two tones");
    });
  });

  test("04 one message", async () => {
    test.setTimeout(3 * 60_000);
    await page().bringToFront();
    await filmCrew(
      { [PIXEL]: page() },
      shotFor(4),
      async ({ cue, focus, pace }) => {
        await pace(250);
        await focus(artWindow());
        // The party's banner: the rainbow, its shadow.
        await choose("ascii-scheme", "Rainbow");
        await menu("File", "ascii-art-menu-post");
        const submit = page().getByTestId("ascii-art-post-submit");
        await focus(page().getByTestId("ascii-art-post-preview"));
        await cue("The banner arrives");
        await press(submit);
        await expect(submit).toBeHidden();
        await press(artWindow().locator("[data-window-control='close']"));
        const banner = blocks().last();
        await expect(banner).toBeVisible();
        await banner.scrollIntoViewIfNeeded();
        await focus(banner);
        await restCursor(page());
        await cue("On a narrow phone screen");
        await cast.play(MOVED);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("05 a picture", async () => {
    test.setTimeout(2 * 60_000);
    await reopen();
    await atTheWindow(5, async (cue) => {
      await press(page().getByTestId("ascii-art-source-image"));
      await cue("Pixel picks a cake");
      await page().getByTestId("ascii-art-file").setInputFiles(CAKE);
      await expect(preview().locator("pre.irc-art")).toContainText(/[▀▄█]/);
      await cue("The Width slider");
      const slider = page().getByTestId("ascii-art-columns");
      await pointAt(page(), slider);
      await slider.focus();
      for (let i = 0; i < 8; i++) {
        await page().keyboard.press("ArrowLeft");
        await page().waitForTimeout(120);
      }
      for (let i = 0; i < 8; i++) {
        await page().keyboard.press("ArrowRight");
        await page().waitForTimeout(120);
      }
    });
  });

  test("06 characters", async () => {
    test.setTimeout(3 * 60_000);
    await page().bringToFront();
    await filmCrew(
      { [PIXEL]: page() },
      shotFor(6),
      async ({ cue, focus, pace }) => {
        await pace(250);
        await focus(artWindow());
        await choose("ascii-mode", "Characters");
        await cue("The picture never leaves");
        await cue("Back in colour");
        await choose("ascii-mode", "Colour blocks");
        await post();
        const cake = blocks().last();
        await cake.scrollIntoViewIfNeeded();
        await focus(cake);
        await restCursor(page());
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("00 cold open", async () => {
    test.setTimeout(2 * 60_000);
    await page().bringToFront();
    await filmCrew(
      { [PIXEL]: page() },
      shotFor(0),
      async ({ cue, focus, pace }) => {
        await pace(300);
        await blocks().first().scrollIntoViewIfNeeded();
        await focus(blocks().first());
        await cue("Every colour is a chat colour");
        await blocks().last().scrollIntoViewIfNeeded();
        await focus(blocks().last());
        await cue("Each one goes out");
        await focus(page().getByTestId("chat-message-list"));
        await cast.play(CHEERS);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("07 copy it", async () => {
    test.setTimeout(2 * 60_000);
    await reopen();
    // Off camera: the banner again, on the Text tab, for Copy to take.
    await page().getByTestId("ascii-art-source-text").click();
    await page().getByTestId("ascii-art-text").fill("HAPPY BIRTHDAY");
    await atTheWindow(7, async (cue, focus) => {
      await menu("Edit", "ascii-art-menu-copy");
      await cue("One block holds");
      await focus(preview());
      await cue("ASCII Art is free");
      await focus(null);
      await restCursor(page());
    });
  });
});
