/**
 * Director — the EP33 Short, "Make your character".
 *
 * Films a YouTube Short: the shot list's frame is `phone`, so the browser is a
 * phone held upright (360x640 CSS at 3x, touch — `camera.ts`) and every press
 * is a finger. The script lives in
 * `retro_hex_chat_videos/episodes/33-spaces-construct-short/script.md`; its
 * beats are flows space-character-creator and space-phone specs prove (SP1,
 * SP30).
 *
 * Pixel opens #lounge's Space on a phone, taps Surprise me, then a hat and its
 * colour, and walks in.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import { mapDrawn } from "../helpers/construct";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage } from "../pages/ConnectPage";
import { DIRECTOR_FRAME } from "./camera";
import { cameraContext, filmCrew, shotFor, turnTipsOff } from "./shots";
import { openSpace } from "./space";

const PASSWORD = "retro1998";
const PIXEL = "Pixel";
const CHANNEL = "#lounge";

test.describe.configure({ mode: "serial" });

test.describe("EP33 Short the character creator on a phone", () => {
  let page: Page;
  let space: Page;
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
    // Off camera: the Space's door, its creator open.
    space = await openSpace(page, ctx);
  });

  test.afterAll(async () => {
    await ctx?.close();
  });

  const tap = async (testid: string) => {
    await space.getByTestId(testid).tap();
    await space.waitForTimeout(600);
  };

  test("01 surprise me", async () => {
    await space.bringToFront();
    await filmCrew(
      { [PIXEL]: space },
      shotFor(1),
      async ({ cue, pace }) => {
        await pace(400);
        await cue("Surprise me picks");
        for (let i = 0; i < 3; i++) await tap("space-creator-randomize");
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("02 walk in", async () => {
    await space.bringToFront();
    await filmCrew(
      { [PIXEL]: space },
      shotFor(2),
      async ({ cue, pace }) => {
        await pace(300);
        await tap("space-creator-tab-hat");
        await tap("space-creator-option-hat-wiz");
        await tap("space-creator-swatch-hat_primary-3");
        await cue("Walk in");
        await tap("space-creator-enter");
        await mapDrawn(space);
        await cue("Make yours free");
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });
});
