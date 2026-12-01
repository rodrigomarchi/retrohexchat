/**
 * Director — EP34, "A channel of your own: from /join to the Channel List".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/34-your-channel/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script (K6, K7, X16, U16, W21, W22, I18, X1, H8, H8b).
 *
 * Pixel opens #retro-art from nothing: joins it, registers it, sets its
 * topic, category, language and modes in Channel Central, makes lumen an auto
 * operator, and finds it in the Channel List, where bytebard walks in.
 *
 * The channel is built up from one scene to the next, so the scenes are
 * filmed in order: 1 to 7, then the cold open.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { Browser, expect, Locator, test } from "@playwright/test";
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
const CHANNEL = "#retro-art";
const PIXEL = "Pixel";
const LUMEN = "lumen";
const BYTEBARD = "bytebard";
const TOPIC = "Pixel art and sprites, share yours!";

test.describe.configure({ mode: "serial" });

test.describe("EP34 Your channel", () => {
  let cast: Cast;
  let pixel: TestUser;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(6 * 60_000);
    cast = await Cast.assemble(browser, [LUMEN, BYTEBARD], PASSWORD);
    pixel = await person(browser, PIXEL, "Europe/Lisbon");
    cast.adopt(pixel);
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
  const id = (testid: string) => page().getByTestId(testid);
  const dialog = () => pixel.chat.channelCentralDialog;

  async function press(target: Locator) {
    await pointAt(page(), target);
    await target.click();
    await page().waitForTimeout(250);
  }

  /** A command typed in the message box, on camera. */
  async function type(command: string) {
    await typeOnCamera(pixel.chat.chatInput, command);
    await pixel.chat.chatInput.press("Enter");
    await page().waitForTimeout(400);
  }

  async function inTheChat(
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
        await action(cue, focus);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  }

  /** One of Channel Central's combo selects, opened and set to `option`. */
  async function combo(testid: string, contentId: string, option: string) {
    await press(id(testid).locator(".retro-combo"));
    await press(
      page()
        .locator(`#${contentId} label[role=option]`, { hasText: option })
        .first(),
    );
  }

  test("01 a new channel", async () => {
    test.setTimeout(3 * 60_000);
    await restCursor(page());
    await inTheChat(1, async (cue, focus) => {
      await type(`/join ${CHANNEL}`);
      await expect(pixel.chat.chatInput).toHaveAttribute(
        "placeholder",
        new RegExp(CHANNEL),
      );
      await cue("The first one in");
      await expect(pixel.chat.nicklistItem(PIXEL)).toHaveAttribute(
        "data-role",
        "owner",
      );
      await focus(pixel.chat.nicklistItem(PIXEL));
    });
  });

  test("02 register it", async () => {
    test.setTimeout(3 * 60_000);
    await inTheChat(2, async (cue, focus) => {
      await type("/cs register");
      await focus(id("chat-message-list"));
      await cue("An unregistered one");
    });
  });

  test("03 channel central", async () => {
    test.setTimeout(3 * 60_000);
    await inTheChat(3, async (cue, focus) => {
      await press(id("conversation-toolbar-channel-central"));
      await expect(dialog()).toBeVisible();
      await focus(dialog());
      const input = dialog().locator(".cc-topic-input").first();
      await press(input);
      await typeOnCamera(input, TOPIC);
      await cue("Pixel writes");
      await press(dialog().getByRole("button", { name: "Save Topic" }).first());
      await expect(id("topic-bar")).toContainText("Pixel art");
    });
  });

  test("04 category and language", async () => {
    test.setTimeout(3 * 60_000);
    await inTheChat(4, async (cue, focus) => {
      await focus(dialog());
      await pixel.chat.switchChannelCentralToTab("registration");
      await combo(
        "cc-category-switch",
        "cc-category-select-content",
        "Culture",
      );
      await combo(
        "cc-language-switch",
        "cc-language-select-content",
        "English",
      );
      await cue("A coloured plaque");
      await focus(id("tab-bar"));
      await expect(
        id("tab-bar").locator(
          '[data-testid="channel-category"][data-category="culture"]',
        ),
      ).toBeVisible();
    });
  });

  test("05 modes", async () => {
    test.setTimeout(3 * 60_000);
    await inTheChat(5, async (cue, focus) => {
      await focus(dialog());
      await pixel.chat.switchChannelCentralToTab("modes");
      const modes = dialog().locator('.tabs-content[value="modes"]');
      await cue("A topic lock");
      await press(modes.locator("#cc-mode-topic_lock"));
      await press(modes.getByLabel("Limit (+l):"));
      await press(modes.getByTestId("cc-limit-input"));
      await modes.getByTestId("cc-limit-input").fill("50");
      await cue("Apply");
      await press(modes.getByRole("button", { name: "Apply Modes" }));
      await page().keyboard.press("Escape");
      await expect(dialog()).toBeHidden();
      await focus(id("chat-message-list"));
    });
  });

  test("06 a friend to help", async () => {
    test.setTimeout(3 * 60_000);
    await inTheChat(6, async (cue, focus) => {
      await type(`/cs aop add ${LUMEN}`);
      await cue("lumen joins");
      await cast.member(LUMEN).chat.sendMessage(`/join ${CHANNEL}`);
      await pixel.chat.expectNickRole(LUMEN, "operator");
      await focus(pixel.chat.nicklistItem(LUMEN));
    });
  });

  test("07 the channel list", async () => {
    test.setTimeout(3 * 60_000);
    await inTheChat(7, async (cue, focus) => {
      await type("/list");
      await expect(pixel.chat.channelListSearch).toBeVisible();
      await focus(pixel.chat.channelListDialog);
      await press(pixel.chat.channelListSearch);
      await typeOnCamera(pixel.chat.channelListSearch, "retro");
      await expect(pixel.chat.channelListRow(CHANNEL)).toBeVisible();
      await cue("A registered channel stays listed");
      await focus(pixel.chat.channelListRow(CHANNEL));
      await cue("Open your own channel");
      await page().keyboard.press("Escape");
      await restCursor(page());
    });
  });

  test("00 cold open", async () => {
    test.setTimeout(3 * 60_000);
    await inTheChat(0, async (cue, focus) => {
      await focus(id("topic-bar"));
      await cue("Your own channel");
      await focus(id("chat-message-list"));
      // bytebard finds it in the list, and walks in.
      const newcomer = cast.member(BYTEBARD);
      await newcomer.chat.sendMessage("/list");
      await newcomer.chat.channelListSearch.fill("retro");
      await newcomer.chat.channelListRow(CHANNEL).click();
      await newcomer.chat.expectTabVisible(CHANNEL);
      await newcomer.chat.sendMessage("found you in the list! love the topic");
    });
  });
});
