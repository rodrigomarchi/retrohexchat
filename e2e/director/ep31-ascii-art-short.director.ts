/**
 * Director — the EP31 Short, "A birthday banner in text".
 *
 * Films a YouTube Short: the shot list's frame is `phone`, so the browser is a
 * phone held upright (360x640 CSS at 3x, touch — `camera.ts`) and every press
 * is a finger. The script lives in
 * `retro_hex_chat_videos/episodes/31-ascii-art-short/script.md`; its beats are
 * flows accessories.spec.ts proves (AC6, AC13, AC15).
 *
 * Pixel types /ascii in #pixel-art, writes YAY, picks Rainbow and posts
 * the banner from the window's rail; it arrives as one block.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage } from "../pages/ConnectPage";
import { DIRECTOR_FRAME } from "./camera";
import {
  cameraContext,
  filmCrew,
  shotFor,
  turnTipsOff,
  typeOnCamera,
} from "./shots";

const PASSWORD = "retro1998";
const PIXEL = "Pixel";
const CHANNEL = "#pixel-art";

test.describe.configure({ mode: "serial" });

test.describe("EP31 Short ASCII Art on a phone", () => {
  let page: Page;
  let chat: ChatPage;
  let ctx: BrowserContext;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(4 * 60_000);
    expect(DIRECTOR_FRAME, "a Short is filmed on a phone").toBe("phone");
    ctx = await cameraContext(browser, PIXEL, { timezoneId: "Europe/Lisbon" });
    page = await ctx.newPage();
    const connect = new ConnectPage(page);
    chat = new ChatPage(page);
    await connect.open();
    await connect.signIn(PIXEL, PASSWORD);
    await chat.waitUntilConnected();
    await turnTipsOff(page, PIXEL);
    await chat.waitUntilConnected();
    await chat.sendMessage(`/join ${CHANNEL}`);
    await expect(chat.chatInput).toHaveAttribute(
      "placeholder",
      new RegExp(CHANNEL),
    );
  });

  test.afterAll(async () => {
    await ctx?.close();
  });

  const artWindow = () => page.getByTestId("ascii-art-window");

  async function tap(target: ReturnType<Page["getByTestId"]>) {
    await target.tap();
    await page.waitForTimeout(250);
  }

  test("01 type a word", async () => {
    await page.bringToFront();
    await filmCrew(
      { [PIXEL]: page },
      shotFor(1),
      async ({ cue, focus, pace }) => {
        await pace(400);
        await typeOnCamera(chat.chatInput, "/ascii");
        await chat.chatInput.press("Enter");
        await expect(artWindow()).toBeVisible();
        await focus(artWindow());
        await cue("Type it");
        await tap(page.getByTestId("ascii-art-text"));
        await typeOnCamera(page.getByTestId("ascii-art-text"), "YAY");
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("02 post it", async () => {
    await page.bringToFront();
    await filmCrew(
      { [PIXEL]: page },
      shotFor(2),
      async ({ cue, focus, pace }) => {
        await pace(300);
        await focus(artWindow());
        const scheme = page.getByTestId("ascii-scheme");
        await tap(scheme.locator("button").first());
        await tap(scheme.getByRole("option", { name: "Rainbow" }));
        await cue("It goes to the channel");
        const bar = page.getByTestId("ascii-art-menu-bar");
        await tap(bar.getByTestId("app-mobile-menu-rail-file"));
        const drawer = bar.locator("[data-menubar-dropdown]:not(.u-hidden)");
        await tap(drawer.getByTestId("ascii-art-menu-post"));
        const submit = page.getByTestId("ascii-art-post-submit");
        await tap(submit);
        await expect(submit).toBeHidden();
        await tap(artWindow().locator("[data-window-control='close']"));
        const block = chat.messageList.locator("pre.irc-art").last();
        await expect(block).toBeVisible();
        await focus(null);
        await cue("Make yours free");
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });
});
