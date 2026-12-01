/**
 * Director — the EP34 Short, "Your own channel in three commands".
 *
 * Films a YouTube Short: the shot list's frame is `phone`, so the browser is a
 * phone held upright (360x640 CSS at 3x, touch — `camera.ts`). The script
 * lives in `retro_hex_chat_videos/episodes/34-your-channel-short/script.md`;
 * its beats are flows chat-chanserv.spec.ts (K6) and chat-locale-flags.spec.ts
 * (W22) prove.
 *
 * Pixel types /join #pixel-cafe, /cs register and /cs category culture; the
 * plaque appears beside the channel's name.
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
const CHANNEL = "#pixel-cafe";

test.describe.configure({ mode: "serial" });

test.describe("EP34 Short your channel on a phone", () => {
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
  });

  test.afterAll(async () => {
    await ctx?.close();
  });

  async function type(command: string) {
    await typeOnCamera(chat.chatInput, command);
    await chat.chatInput.press("Enter");
    await page.waitForTimeout(500);
  }

  test("01 join and register", async () => {
    await page.bringToFront();
    await filmCrew(
      { [PIXEL]: page },
      shotFor(1),
      async ({ cue, pace }) => {
        await pace(300);
        await cue("Join a name");
        await type(`/join ${CHANNEL}`);
        await expect(chat.chatInput).toHaveAttribute(
          "placeholder",
          new RegExp(CHANNEL),
        );
        await type("/cs register");
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("02 give it a subject", async () => {
    await page.bringToFront();
    await filmCrew(
      { [PIXEL]: page },
      shotFor(2),
      async ({ cue, focus, pace }) => {
        await pace(300);
        await type("/cs category culture");
        const plaque = page
          .getByTestId("topic-bar")
          .locator('[data-testid="channel-category"][data-category="culture"]');
        await expect(plaque).toBeVisible();
        await focus(page.getByTestId("topic-bar"));
        await cue("It is yours now");
        await focus(null);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });
});
