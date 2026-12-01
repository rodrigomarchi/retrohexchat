/**
 * Director — EP35, "IRC then and now: type it, or click it".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/35-type-or-click/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (J1, J11, J13, J20, C1, C4, I12, O12, O13, O14, O40, UI1, W8).
 *
 * Two hands, one result: in each scene Pixel types the command and lumen
 * clicks the same thing, side by side. Every scene sets up, off camera, what
 * it needs, so any one of them can be retaken alone.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { Browser, expect, Locator, Page, test } from "@playwright/test";
import { TestUser } from "../helpers/chatUsers";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage } from "../pages/ConnectPage";
import { Cast } from "./cast";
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
const ROOM = "#oldschool";
const ELSEWHERE = "#nightshift";
const PIXEL = "Pixel";
const LUMEN = "lumen";
const BYTEBARD = "bytebard";
const ZEPHYR = "zephyr";

test.describe.configure({ mode: "serial" });

test.describe("EP35 Type or click", () => {
  let cast: Cast;
  let pixel: TestUser;
  let lumen: TestUser;
  /** What earlier scenes of this run left behind, for the next to undo. */
  const left = { away: false, elsewhere: false };

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(6 * 60_000);
    cast = await Cast.assemble(browser, [BYTEBARD, ZEPHYR], PASSWORD);
    pixel = await person(browser, PIXEL, "Europe/Lisbon");
    lumen = await person(browser, LUMEN, "America/Toronto");
    cast.adopt(pixel);
    cast.adopt(lumen);

    // Pixel's room, lumen its operator, the two others in it.
    await pixel.chat.sendMessage(`/join ${ROOM}`);
    await pixel.chat.expectTabVisible(ROOM);
    for (const nick of [LUMEN, BYTEBARD, ZEPHYR]) {
      await cast.command(nick, `/join ${ROOM}`);
      await pixel.chat.expectNickInList(nick);
    }
    await pixel.chat.sendMessage(`/op ${LUMEN}`);
    await pixel.chat.expectNickRole(LUMEN, "operator");
    await cast.say(BYTEBARD, "evening all, anyone still on a 486?");
    await cast.say(ZEPHYR, "mine runs doom just fine");

    // The late crowd bytebard sends them to is already talking there.
    await cast.command(BYTEBARD, `/join ${ELSEWHERE}`);
    await cast.say(BYTEBARD, "kettle's on, who else is up late?");
    await cast.member(BYTEBARD).chat.switchToTab(ROOM);
    // Leaving a channel lands on the next one: #oldschool, not an empty #lobby.
    for (const user of [pixel, lumen]) {
      await user.chat.sendMessage("/part #lobby");
      await user.chat.expectTabHidden("#lobby");
    }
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

  const both = () => [pixel, lumen];

  /** A command typed in the message box, on camera. */
  async function type(user: TestUser, command: string) {
    await typeOnCamera(user.chat.chatInput, command);
    await user.chat.chatInput.press("Enter");
    await user.page.waitForTimeout(400);
  }

  async function press(
    page: Page,
    target: Locator,
    button: "left" | "right" = "left",
  ) {
    await pointAt(page, target);
    await target.click({ button });
    await page.waitForTimeout(250);
  }

  /** Closes whatever window a scene opened, so the next starts on the chat. */
  async function closeWindows(user: TestUser) {
    for (const window of [user.chat.userLookupDialog, user.chat.awayDialog]) {
      if (await window.isVisible()) {
        await window.locator('[data-window-control="close"]').click();
        await expect(window).toBeHidden();
      }
    }
  }

  /** Off camera: both back in `channel`, with nothing of the last scene left. */
  async function setUp(channel = ROOM) {
    for (const user of both()) {
      await closeWindows(user);
      await user.page.keyboard.press("Escape");
      if (left.away) await user.chat.sendMessage("/away");
      await user.chat.switchToTab(channel);
      await restCursor(user.page);
    }
    left.away = false;
  }

  async function film(
    scene: number,
    action: (
      cue: (words: string) => Promise<void>,
      focus: (target: Locator | null) => Promise<void>,
    ) => Promise<void>,
  ) {
    await pixel.page.bringToFront();
    await filmCrew(
      { [PIXEL]: pixel.page, [LUMEN]: lumen.page },
      shotFor(scene),
      async ({ cue, focus, pace }) => {
        await pace(250);
        await action(cue, focus);
      },
      { kind: "split", cameras: [PIXEL, LUMEN] },
    );
  }

  /**
   * lumen rests the pointer on `nick`'s name over their latest lines, and the
   * card opens. A line that continues a group carries the name only for
   * screen readers (1x1, `sr-only`); the visible one heads the group.
   */
  async function hoverCard(nick: string) {
    const name = lumen.chat.messageList
      .locator(`.chat-nick[data-nick="${nick}"]:not(.sr-only)`)
      .last();
    await pointAt(lumen.page, name);
    await expect(lumen.page.getByTestId(`hover-card-${nick}`)).toBeVisible();
  }

  test("01 a private word", async () => {
    test.setTimeout(3 * 60_000);
    await setUp();
    await film(1, async (cue, focus) => {
      await type(pixel, `/query ${BYTEBARD}`);
      await pixel.chat.expectTabSelected(BYTEBARD);
      await focus(pixel.page.getByTestId("tab-bar"));
      await cue("lumen just double-clicks");
      const name = lumen.chat.nicklistItem(BYTEBARD);
      await pointAt(lumen.page, name);
      await name.dblclick();
      await lumen.chat.expectTabSelected(BYTEBARD);
      await focus(lumen.page.getByTestId("tab-bar"));
      await cue("Same tab, same chat");
      await restCursor(lumen.page);
    });
  });

  test("02 who is that", async () => {
    test.setTimeout(3 * 60_000);
    await setUp();
    const line = "who wants to see my modem collection";
    await cast.say(ZEPHYR, line);
    await film(2, async (cue, focus) => {
      await type(pixel, `/whois ${ZEPHYR}`);
      await pixel.chat.expectWhoisCard(ZEPHYR);
      await focus(pixel.chat.lookupResultCard);
      await cue("lumen rests the pointer");
      await hoverCard(ZEPHYR);
      await focus(lumen.page.getByTestId(`hover-card-${ZEPHYR}`));
      await cue("The same answers arrive");
    });
  });

  test("03 stepping away", async () => {
    test.setTimeout(3 * 60_000);
    await setUp();
    await film(3, async (cue, focus) => {
      await type(pixel, "/away making tea");
      await expect(pixel.chat.chatWindowTitleBar).toContainText("Away");
      // The window opens on the first sentence: filling it is the second's.
      await lumen.chat.openFileMenu();
      await press(lumen.page, lumen.chat.accountAwayMenuItem);
      await expect(lumen.chat.awayDialog).toBeVisible();
      await focus(lumen.chat.awayDialog);
      await cue("lumen sets the same");
      await press(
        lumen.page,
        lumen.chat.awayDialog.locator('input[type="checkbox"][name="away"]'),
      );
      await typeOnCamera(lumen.chat.accountAwayMessageInput, "back in five");
      await press(
        lumen.page,
        lumen.chat.awayDialog.getByRole("button", { name: "Set Away" }),
      );
      await expect(lumen.chat.chatWindowTitleBar).toContainText("Away");
      left.away = true;
      await closeWindows(lumen);
      await focus(null);
    });
  });

  test("04 another channel", async () => {
    test.setTimeout(3 * 60_000);
    await setUp();
    if (left.elsewhere) {
      for (const user of both())
        await user.chat.sendMessage(`/part ${ELSEWHERE}`);
    }
    const line = `late crowd is over in ${ELSEWHERE}`;
    await film(4, async (cue, focus) => {
      await cast.say(BYTEBARD, line);
      await cue("Pixel types slash join");
      await type(pixel, `/join ${ELSEWHERE}`);
      await pixel.chat.expectTabSelected(ELSEWHERE);
      await cue("lumen clicks the channel's name");
      const link = lumen.chat.messageList.locator(
        `.chat-channel-link[data-channel="${ELSEWHERE}"]`,
      );
      await press(lumen.page, link);
      await lumen.chat.expectTabSelected(ELSEWHERE);
      left.elsewhere = true;
      await focus(lumen.page.getByTestId("tab-bar"));
      await cue("Both are in");
      await restCursor(lumen.page);
    });
  });

  test("05 too much noise", async () => {
    test.setTimeout(3 * 60_000);
    await setUp();
    const hidden = "IS ANYONE LISTENING";
    await film(5, async (cue, focus) => {
      await cast.say(ZEPHYR, "hello??");
      await cast.say(ZEPHYR, "HELLO??");
      await cue("Pixel types slash ignore");
      await type(pixel, `/ignore ${ZEPHYR}`);
      await pixel.chat.expectMessageVisible(`* ${ZEPHYR} is now ignored`);
      await lumen.chat.nicklistItem(ZEPHYR).scrollIntoViewIfNeeded();
      await press(lumen.page, lumen.chat.nicklistItem(ZEPHYR), "right");
      await press(lumen.page, lumen.chat.nicklistContextIgnoreMenuItem);
      await lumen.chat.expectMessageVisible(`* ${ZEPHYR} is now ignored`);
      await cue("From then on");
      await cast.say(ZEPHYR, hidden);
      await pixel.page.waitForTimeout(800);
      for (const user of both()) await user.chat.expectMessageHidden(hidden);
      await focus(null);
      await restCursor(lumen.page);
    });
  });

  test("06 keeping order", async () => {
    test.setTimeout(3 * 60_000);
    await setUp();
    const kicked = `${ZEPHYR} was kicked by`;
    await film(6, async (cue, focus) => {
      await cue("Pixel types slash kick");
      await type(pixel, `/kick ${ZEPHYR}`);
      await pixel.chat.expectMessageVisible(`${kicked} ${PIXEL}`);
      await cue("zephyr comes back");
      await cast.command(ZEPHYR, `/join ${ROOM}`);
      await lumen.chat.expectNickInList(ZEPHYR);
      await press(lumen.page, lumen.chat.nicklistItem(ZEPHYR), "right");
      await press(
        lumen.page,
        lumen.page.getByTestId("context-menu-item-context_kick"),
      );
      await lumen.chat.expectMessageVisible(`${kicked} ${LUMEN}`);
      await focus(lumen.chat.messageList);
      await cue("The channel sees the very same line");
      await cast.command(ZEPHYR, `/join ${ROOM}`);
      await restCursor(lumen.page);
    });
  });

  test("07 time to go", async () => {
    test.setTimeout(3 * 60_000);
    if (!left.elsewhere) {
      for (const user of both()) {
        await user.chat.sendMessage(`/join ${ELSEWHERE}`);
        await user.chat.expectTabVisible(ELSEWHERE);
      }
      left.elsewhere = true;
    }
    await setUp(ELSEWHERE);
    await film(7, async (cue, focus) => {
      await type(pixel, "/part");
      await pixel.chat.expectTabHidden(ELSEWHERE);
      const row = lumen.chat.channelConversationItem(ELSEWHERE);
      await press(lumen.page, row, "right");
      await expect(lumen.chat.conversationsContextMenu).toBeVisible();
      await press(lumen.page, lumen.chat.conversationsLeaveMenuItem);
      await lumen.chat.expectTabHidden(ELSEWHERE);
      left.elsewhere = false;
      await cue("Type it like it is");
      await focus(null);
      await cue("Try both");
      await restCursor(lumen.page);
    });
  });

  test("00 cold open", async () => {
    test.setTimeout(3 * 60_000);
    await setUp();
    const line = "anyone want to trade floppy disks";
    await cast.say(BYTEBARD, line);
    await film(0, async (cue, focus) => {
      await type(pixel, `/whois ${BYTEBARD}`);
      await pixel.chat.expectWhoisCard(BYTEBARD);
      await focus(pixel.chat.lookupResultCard);
      await cue("Today, most of them");
      await hoverCard(BYTEBARD);
      await focus(lumen.page.getByTestId(`hover-card-${BYTEBARD}`));
      await cue("Here are two hands");
      await focus(null);
    });
  });
});
