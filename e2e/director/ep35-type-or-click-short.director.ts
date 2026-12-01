/**
 * Director — the EP35 Short, "Type it, or tap it".
 *
 * Films a YouTube Short: the shot list's frame is `phone`, so the browser is a
 * phone held upright (360x640 CSS at 3x, touch — `camera.ts`). The script
 * lives in `retro_hex_chat_videos/episodes/35-type-or-click-short/script.md`;
 * its beats are flows chat-user-commands.spec.ts (J11) and
 * chat-mobile-message-flow.spec.ts (MB9) prove.
 *
 * Pixel asks who bytebard is twice: /whois typed, then a long press on the
 * name in the list of people and Whois. The same card answers both.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import { longPress } from "../helpers/touch";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage } from "../pages/ConnectPage";
import { DIRECTOR_FRAME } from "./camera";
import { Cast } from "./cast";
import {
  cameraContext,
  filmCrew,
  restCursor,
  shotFor,
  turnTipsOff,
  typeOnCamera,
} from "./shots";

const PASSWORD = "retro1998";
const PIXEL = "Pixel";
const BYTEBARD = "bytebard";
const ROOM = "#oldschool";

test.describe.configure({ mode: "serial" });

test.describe("EP35 Short type or tap on a phone", () => {
  let page: Page;
  let chat: ChatPage;
  let ctx: BrowserContext;
  let cast: Cast;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(4 * 60_000);
    expect(DIRECTOR_FRAME, "a Short is filmed on a phone").toBe("phone");
    cast = await Cast.assemble(browser, [BYTEBARD], PASSWORD);
    ctx = await cameraContext(browser, PIXEL, { timezoneId: "Europe/Lisbon" });
    page = await ctx.newPage();
    const connect = new ConnectPage(page);
    chat = new ChatPage(page);
    await connect.open();
    await connect.signIn(PIXEL, PASSWORD);
    await chat.waitUntilConnected();
    await turnTipsOff(page, PIXEL);
    await chat.waitUntilConnected();

    await chat.sendMessage(`/join ${ROOM}`);
    await chat.expectTabVisible(ROOM);
    await cast.command(BYTEBARD, `/join ${ROOM}`);
    await cast.member(BYTEBARD).chat.expectTabSelected(ROOM);
    await cast.say(BYTEBARD, "anyone still dialing up tonight?");

    // The User Lookup window loads on its first opening, slower than a
    // sentence: it is opened once here, so on camera it opens at once.
    await chat.sendMessage(`/whois ${BYTEBARD}`);
    await chat.expectWhoisCard(BYTEBARD);
    await closeLookup();
  });

  test.afterAll(async () => {
    await cast?.dismiss();
    await ctx?.close();
  });

  /**
   * Off camera: the channel's lines in view. On a phone the conversations and
   * the list of people are drawers over the chat, and one opens on its own
   * after a join; the pointer is parked so no tooltip stays up.
   */
  async function chatInView() {
    for (const drawer of ["conversations", "nicklist"]) {
      const toggle = page.getByTestId(`conversation-toolbar-${drawer}`);
      if ((await toggle.getAttribute("aria-pressed")) === "true") {
        await toggle.tap();
        await expect(toggle).toHaveAttribute("aria-pressed", "false");
      }
    }
    await restCursor(page);
  }

  /** Closes the User Lookup window, back to the channel. */
  async function closeLookup() {
    await chat.userLookupDialog
      .locator('[data-window-control="close"]')
      .click();
    await expect(chat.userLookupDialog).toBeHidden();
  }

  test("01 typed", async () => {
    await page.bringToFront();
    await chatInView();
    await filmCrew(
      { [PIXEL]: page },
      shotFor(1),
      async ({ cue, focus, pace }) => {
        await pace(300);
        await typeOnCamera(chat.chatInput, `/whois ${BYTEBARD}`);
        await chat.chatInput.press("Enter");
        await chat.expectWhoisCard(BYTEBARD);
        await focus(chat.lookupResultCard);
        await cue("The server tells you");
        await page.waitForTimeout(1200);
        await closeLookup();
        await focus(null);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("02 tapped", async () => {
    await page.bringToFront();
    if (await chat.userLookupDialog.isVisible()) await closeLookup();
    await chatInView();
    await filmCrew(
      { [PIXEL]: page },
      shotFor(2),
      async ({ cue, focus, pace }) => {
        await pace(300);
        await page.getByTestId("conversation-toolbar-nicklist").tap();
        await expect(chat.nicklist).toBeVisible();
        // At the narration's pace: the finger on the name, then the menu read.
        await page.waitForTimeout(900);
        await longPress(page, chat.nicklistItem(BYTEBARD));
        await expect(chat.nicklistContextMenu).toBeVisible();
        await page.waitForTimeout(1200);
        await chat.nicklistContextWhoisMenuItem.tap();
        await chat.expectWhoisCard(BYTEBARD);
        await focus(chat.lookupResultCard);
        await cue("Same answer");
        await focus(null);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });
});
