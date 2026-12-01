/**
 * Director — the EP32 Short, "Radio in the chat".
 *
 * Films a YouTube Short: the shot list's frame is `phone`, so the browser is a
 * phone held upright (360x640 CSS at 3x, touch — `camera.ts`) and every press
 * is a finger. The script lives in
 * `retro_hex_chat_videos/episodes/32-hex-radio-short/script.md`; its beats are
 * flows hex-radio.spec.ts proves (AC7, AC10).
 *
 * Pixel types /radio in the chat and taps a station; the bars dance to a loop
 * synthesised for the film (`helpers/radioStreams.ts` `music`).
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import { answerStreams, music } from "../helpers/radioStreams";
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

test.describe.configure({ mode: "serial" });

test.describe("EP32 Short Hex Radio on a phone", () => {
  let page: Page;
  let chat: ChatPage;
  let ctx: BrowserContext;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(4 * 60_000);
    expect(DIRECTOR_FRAME, "a Short is filmed on a phone").toBe("phone");
    ctx = await cameraContext(browser, PIXEL, { timezoneId: "Europe/Lisbon" });
    page = await ctx.newPage();
    await answerStreams(page, music());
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

  const radio = () => page.getByTestId("radio-window");

  test("01 a radio in the chat", async () => {
    await page.bringToFront();
    await filmCrew(
      { [PIXEL]: page },
      shotFor(1),
      async ({ cue, focus, pace }) => {
        await pace(400);
        await cue("Type slash radio");
        await typeOnCamera(chat.chatInput, "/radio");
        await chat.chatInput.press("Enter");
        await expect(radio()).toBeVisible();
        await expect(
          page.getByTestId("hex-radio-station").first(),
        ).toBeVisible();
        await focus(radio());
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("02 tap and listen", async () => {
    await page.bringToFront();
    await filmCrew(
      { [PIXEL]: page },
      shotFor(2),
      async ({ cue, focus, pace }) => {
        await pace(300);
        await focus(radio());
        await page.getByTestId("hex-radio-station-e2e-pixel").tap();
        await expect(page.getByTestId("hex-radio-status-state")).toHaveText(
          "Playing",
        );
        await focus(page.getByTestId("hex-radio-display"));
        await cue("Find more by genre");
        await focus(radio());
        await cue("Listen free");
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });
});
