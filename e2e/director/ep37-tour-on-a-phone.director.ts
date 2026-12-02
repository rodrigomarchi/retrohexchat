/**
 * Director — EP37, "RetroHexChat on a phone: the whole tour, one thumb at a time".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/37-tour-on-a-phone/script.md`;
 * every beat is a step of the phone tour spec (tests/mobile-tour.spec.ts,
 * MB29–MB39) with a camera on it.
 *
 * The shot list's frame is `handheld`: every browser is a phone held upright
 * (360x640 CSS at 3x, touch — `camera.ts`), and the edit stands it in a frame
 * lying down — one phone (`full`) or two side by side (`split`). Pixel is the
 * viewer; lumen is a friend on a phone of their own, on film in the private
 * session and the group call. Both cameras show pixel-art characters.
 *
 * Every scene sets up off camera what it needs, so any one can be retaken
 * alone — with FRESH=1, since scene 1 registers Pixel on camera and scene 3
 * registers a channel.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Locator, Page, test } from "@playwright/test";
import { TestUser } from "../helpers/chatUsers";
import { adminNick, adminPassword, e2eURL } from "../helpers/env";
import { remoteVideoLive, statusBarP2P } from "../helpers/p2pFlows";
import {
  enterThroughNewCard,
  enterViaCard,
  followCard,
} from "../helpers/surfaceEntry";
import { holdTouch, installOnScreenKeyboard } from "../helpers/touch";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage } from "../pages/ConnectPage";
import {
  DOOM_TITLE,
  playDoomOnPad,
  readyDoomOnPhone,
  warmDoom,
} from "./arcade";
import { consoleSection, joinConference, propFile } from "./calls";
import { DIRECTOR_FRAME } from "./camera";
import { Cast, Line } from "./cast";
import { keyboardDown, keyboardUp } from "./keyboard";
import { openSpace, pickAvatar, wander } from "./space";
import { Look } from "../helpers/characters";
import { cameraContext, filmCrew, shotFor, turnTipsOff } from "./shots";

// The viewer, registered on camera in scene 1: a fresh database (FRESH=1).
const PIXEL = "Pixel";
const LUMEN = "lumen";
const PASSWORD = "retro1998";
const ZONES: Record<string, string> = {
  [PIXEL]: "Europe/London",
  [LUMEN]: "America/Los_Angeles",
};

// Already in #lobby when Pixel arrives. nova joins first and owns it.
const CAST = ["nova", "kestrel", "bytebard", "dialup_dan", "m0dem"];
const TOPIC = "Welcome to #lobby — be excellent to each other";
const EARLIER: Line[] = [
  {
    by: "bytebard",
    says: "anyone else still have a 56k modem in a drawer somewhere?",
  },
  { by: "dialup_dan", says: "mine is on the shelf next to the zip drive 😄" },
  { by: "kestrel", says: "just beat E1M3 in the arcade without saving" },
  { by: LUMEN, says: "no way, the secret exit too?" },
  { by: "kestrel", says: "of course. took me an hour to find it in 1994" },
  { by: "nova", says: "trivia starts at 9, bring your best 90s facts" },
];

// #retro, founded by kestrel, for Pixel to /join in scene 2.
const RETRO = "#retro";
const RETRO_CAST = ["kestrel", LUMEN, "bytebard", "m0dem"];
const RETRO_TOPIC = "Old machines, old games, old friends";
const RETRO_EARLIER: Line[] = [
  { by: "m0dem", says: "found my old Sound Blaster manual today" },
  { by: LUMEN, says: "the one with the IRQ jumper chart? classic" },
  { by: "bytebard", says: "IRQ 5, DMA 1. some things you never forget" },
];

// Scene 3: Pixel's own channel, and the friends who drop in.
const HAVEN = "#pixelhaven";
const HAVEN_EARLIER: Line[] = [
  { by: LUMEN, says: "nice place you've got here" },
  { by: "kestrel", says: "needs a topic lock before m0dem finds it 😄" },
];

// #lobby's bot, made by the server operator off camera.
const BOT = "Patches";
const BOT_SETUP = [
  `/bot create ${BOT} Lobby attendant`,
  `/bot set ${BOT} cooldown 1000`,
  `/bot set ${BOT} greeting_delivery public`,
  `/bot set ${BOT} greeting Welcome to #lobby, {nickname}! I'm ${BOT}, the lobby attendant.`,
  `/bot set ${BOT} dice_default 1d20`,
  `/bot set ${BOT} trivia_category general`,
  `/bot set ${BOT} trivia_time 30`,
  `/bot set ${BOT} trivia_questions 3`,
  `/bot join ${BOT} #lobby`,
];
// Walks into #lobby in scene 4, for Patches to greet.
const NEWCOMER = "zephyr";

// Scene 5: the file lumen sends, big enough for its bar to be seen filling.
const FILE = "retro-games-pack.zip";
const FILE_MB = 120;

// Scene 6: already in #retro's conference when the two friends arrive.
const CONFERENCE = ["kestrel", "bytebard"];

// Scene 7: already walking around #retro's Space.
const SPACE_CROWD: [string, Look][] = [
  ["kestrel", "ranger"],
  ["bytebard", "scout"],
  ["m0dem", "rogue"],
];

// Scene 9: a link that goes by, and a friend Pixel watches for.
const LINK = e2eURL("/games");
const FRIEND = "orbit";

// Scene 0: #lobby talking — the first two just before the camera arrives,
// the rest while it watches.
const LIVELY: Line[] = [
  { by: "bytebard", says: "who's still up?" },
  { by: "m0dem", says: "always 😄" },
  { by: "kestrel", says: "anyone up for a deathmatch later?", then: 1300 },
  {
    by: LUMEN,
    says: "only if I get the rocket launcher this time",
    then: 1300,
  },
  {
    by: "dialup_dan",
    says: "brb, someone needs the phone line 😄",
    then: 1300,
  },
  { by: "nova", says: "some things never change", then: 1300 },
];

// Scenes 8 and 10: #lobby talks just before the camera arrives.
const ARCADE_TALK: Line[] = [
  { by: "dialup_dan", says: "anyone tried the arcade tonight?" },
  { by: "kestrel", says: "E1M1 in under a minute 🏃" },
];
const NIGHT_TALK: Line[] = [
  { by: "nova", says: "night all, same time tomorrow?" },
  { by: "m0dem", says: "wouldn't miss it" },
];

// The e2e server allows two new sessions every ten seconds.
const SESSION_GAP_MS = 6_000;

/** Types like a thumb, a little quicker than ten fingers would not. */
async function thumb(field: Locator, text: string, delay = 70) {
  await field.pressSequentially(text, { delay });
}

/**
 * The server operator makes the bot and leaves. It runs after nova has
 * founded #lobby and before Pixel arrives, so the operator is never on screen.
 */
async function setUpBot(cast: Cast) {
  const operator = await cast.enterAs(adminNick(), adminPassword());
  for (const command of BOT_SETUP) await operator.chat.sendMessage(command);
  await expect(cast.member("nova").chat.nicklist).toContainText(BOT, {
    timeout: 15_000,
  });
  await cast.leave(adminNick(), "/quit");
}

test.describe.configure({ mode: "serial" });

test.describe("EP37 tour on a phone", () => {
  let cast: Cast;
  let viewerCtx: BrowserContext;
  let viewer: Page;
  let lumen: TestUser;
  let lastSessionAt = 0;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(5 * 60_000);
    expect(DIRECTOR_FRAME, "this episode is filmed on phones").toBe("handheld");
    cast = await Cast.assemble(browser, CAST, PASSWORD);
    await cast.command("nova", `/topic ${TOPIC}`);
    await cast.command("nova", "/op kestrel");
    await cast.command("nova", "/voice bytebard");
    await cast.command("nova", "/voice dialup_dan");
    await expect(
      cast.member("nova").page.getByText(TOPIC).first(),
    ).toBeVisible();
    await setUpBot(cast);

    lumen = await friend(browser, LUMEN);
    cast.adopt(lumen);
    // Everyone is in #retro before the talk starts: a command typed right
    // after a burst of lines found the phone's Send still disabled.
    for (const nick of RETRO_CAST) {
      await cast.command(nick, `/join ${RETRO}`);
      await cast.member(nick).chat.expectTabSelected(RETRO);
    }
    for (const nick of RETRO_CAST)
      await cast.member(nick).chat.switchToTab("#lobby");
    await cast.play(EARLIER);

    for (const nick of RETRO_CAST)
      await cast.member(nick).chat.switchToTab(RETRO);
    await cast.command("kestrel", `/topic ${RETRO_TOPIC}`);
    await cast.play(RETRO_EARLIER);
    await lumen.chat.switchToTab("#lobby");
    await chatInView(lumen.page);

    viewerCtx = await cameraContext(browser, PIXEL, {
      face: "character",
      timezoneId: ZONES[PIXEL],
    });
    await viewerCtx.addInitScript(installOnScreenKeyboard);
    viewer = await viewerCtx.newPage();
  });

  test.afterAll(async () => {
    await viewerCtx?.close();
    await cast?.dismiss();
  });

  /** lumen, signed in off camera on a phone, their camera a character. */
  async function friend(
    browser: Parameters<typeof cameraContext>[0],
    nick: string,
  ): Promise<TestUser> {
    const ctx = await cameraContext(browser, nick, {
      face: "character",
      timezoneId: ZONES[nick],
    });
    await ctx.addInitScript(installOnScreenKeyboard);
    const page = await ctx.newPage();
    const connect = new ConnectPage(page);
    const chat = new ChatPage(page);
    await connect.open();
    await connect.signIn(nick, PASSWORD);
    await chat.waitUntilConnected();
    await turnTipsOff(page, nick);
    await chat.waitUntilConnected();
    return { chat, connect, ctx, page, nick, password: PASSWORD };
  }

  /** Pixel as the suite's helpers expect a user. */
  function pixel(chat: ChatPage): TestUser {
    return {
      chat,
      connect: new ConnectPage(viewer),
      ctx: viewerCtx,
      page: viewer,
      nick: PIXEL,
      password: PASSWORD,
    };
  }

  /** Pixel's chat, signing in off camera when scene 1 did not run. */
  async function viewerChat(): Promise<ChatPage> {
    const chat = new ChatPage(viewer);
    const member = await viewer
      .evaluate(() => document.documentElement.dataset.member)
      .catch(() => undefined);
    if (member !== "true") {
      const connect = new ConnectPage(viewer);
      await connect.open();
      await connect.signIn(PIXEL, PASSWORD);
      await chat.waitUntilConnected();
      await turnTipsOff(viewer, PIXEL);
    }
    await chat.waitUntilConnected();
    await viewer.bringToFront();
    return chat;
  }

  /**
   * The cast's lines go to the conversation each speaker has open, so every
   * line is said where it belongs: the speaker switches there first.
   */
  async function sayIn(channel: string, lines: Line[]) {
    for (const line of lines) {
      const { chat } = cast.member(line.by);
      const placeholder = await chat.chatInput.getAttribute("placeholder");
      if (!placeholder?.includes(channel)) await chat.switchToTab(channel);
      await cast.say(line.by, line.says);
      await chat.page.waitForTimeout(line.then ?? 700);
    }
  }

  /**
   * Off camera: the conversation in view. On a phone the conversations and
   * the people are drawers over the chat, and one opens on its own after a
   * join; a Start menu or a toast left over goes too.
   */
  async function chatInView(page: Page) {
    const chat = new ChatPage(page);
    // A click made off camera leaves the pointer over whatever comes to lie
    // there — a drawer opened later showed that row's profile card. A phone
    // has no pointer: it is parked on the window's title.
    await page.mouse.move(4, 4);
    // What is on screen decides, not the toggle's state: a row tapped in the
    // drawer closes it while the toggle is still catching up.
    await page.waitForTimeout(400);
    for (const [drawer, back] of [
      [chat.conversationsSidebar, "conversations-collapse-toggle"],
      [chat.nicklist, "nicklist-collapse-toggle"],
    ] as const) {
      if (await drawer.isVisible()) {
        const arrow = page.getByTestId(back);
        if (await arrow.isVisible()) await arrow.tap();
        else
          await page
            .getByTestId(
              drawer === chat.nicklist
                ? "conversation-toolbar-nicklist"
                : "conversation-toolbar-conversations",
            )
            .tap();
        await expect(drawer).toBeHidden();
      }
    }
    if (await chat.startMenu.isVisible()) {
      await chat.startButton.tap();
      await expect(chat.startMenu).toBeHidden();
    }
    for (const close of await page
      .locator(
        ".toast-notification [data-toast-dismiss], .toast-notification button[aria-label='Close']",
      )
      .all()) {
      if (await close.isVisible()) await close.click();
    }
  }

  /**
   * Off camera: in `channel`, its lines in view. A channel already joined is
   * picked from the drawer — `/join` there only answers "You are already in"
   * — and the pick is retried until the message box is addressed to it: on a
   * phone a row picked right after a command once left the box addressed to
   * the conversation before.
   */
  async function inChannel(chat: ChatPage, channel: string) {
    const addressed = new RegExp(
      channel.replace(/[.*+?^${}()|[\]\\]/g, "\\$&"),
    );
    if ((await chat.conversationRow(channel).count()) === 0) {
      await chat.sendMessage(`/join ${channel}`);
    } else {
      await expect(async () => {
        await chat.ensureConversationsVisible();
        await chat.conversationRow(channel).click();
        await expect(chat.chatInput).toHaveAttribute("placeholder", addressed, {
          timeout: 2_000,
        });
      }).toPass({ timeout: 20_000 });
    }
    await chat.expectTabSelected(channel);
    await expect(chat.chatInput).toHaveAttribute("placeholder", addressed);
    await chatInView(chat.page);
  }

  /** Taps a section of the phone's menu bar and the item in its drawer. */
  async function tapMenu(page: Page, section: string, action: string) {
    await page.getByTestId(`app-mobile-menu-rail-${section}`).tap();
    const item = page
      .getByTestId("menu-bar")
      .locator("[data-menubar-dropdown]:not(.u-hidden)")
      .getByTestId(`context-menu-item-${action}`);
    await expect(item).toBeVisible();
    await item.tap();
  }

  /** Waits out the server's limit on new sessions. */
  async function sessionAllowed() {
    const wait = lastSessionAt + SESSION_GAP_MS - Date.now();
    if (wait > 0) await viewer.waitForTimeout(wait);
    lastSessionAt = Date.now();
  }

  /** Off camera: the Arcade closed, with no game in progress, its folders shut. */
  async function arcadeClosed(page: Page) {
    const window = page.getByTestId("arcade-games-window");
    if (await window.isVisible()) {
      const end = page.getByTestId("solo-session-end");
      if (await end.isVisible()) await end.tap();
      else await window.locator('[data-window-control="close"]').tap();
      await expect(window).toBeHidden();
    }
    for (const id of [
      "desktop-launcher-window-arcade-fps",
      "desktop-launcher-window-arcade",
    ]) {
      const folder = page.getByTestId(id);
      if (await folder.isVisible()) {
        await folder.locator('[data-window-control="close"]').tap();
        await expect(folder).toBeHidden();
      }
    }
  }

  test("01 in, in a minute", async () => {
    const shot = shotFor(1);
    const page = viewer;
    const chat = new ChatPage(page);

    // Off camera: the Connect page has painted, its fonts in.
    await new ConnectPage(page).open();
    await page.evaluate(() => document.fonts.ready);

    await filmCrew(
      { [PIXEL]: page },
      shot,
      async ({ cue, focus, pace }) => {
        await pace(1600);
        const nickname = page.locator("#nickname");
        await nickname.tap();
        await keyboardUp(page);

        await cue("Pick a nickname");
        await thumb(nickname, PIXEL);
        await page.getByTestId("connect-btn").tap();
        const password = page.locator("#reg-password");
        await expect(
          password,
          `"${PIXEL}" is already registered — film with FRESH=1`,
        ).toBeVisible({ timeout: 15_000 });
        await password.tap();
        await thumb(password, PASSWORD, 55);
        const confirm = page.locator("#reg-password-confirm");
        await confirm.tap();
        await thumb(confirm, PASSWORD, 55);
        const register = page.getByTestId("register-btn");
        await register.scrollIntoViewIfNeeded();
        await register.tap();
        await keyboardDown(page);

        await cue("No app store");
        await chat.waitUntilConnected();
        await chatInView(page);

        await cue("What loads is a little Windows desktop");
        await focus(page.locator(".desktop-taskbar"));
        await sayIn("#lobby", [
          { by: "nova", says: `hey ${PIXEL}, welcome to #lobby 👋`, then: 0 },
        ]);
        await pace(1500);
        await focus(null);
      },
      { kind: "full", cameras: [PIXEL] },
    );
    await turnTipsOff(page, PIXEL);
    await chat.waitUntilConnected();
  });

  test("02 real IRC, with your thumb", async () => {
    const shot = shotFor(2);
    const chat = await viewerChat();
    const page = viewer;
    await inChannel(chat, "#lobby");

    await filmCrew(
      { [PIXEL]: page },
      shot,
      async ({ cue, focus, pace }) => {
        await pace(900);
        await sayIn("#lobby", [
          { by: "bytebard", says: "is it trivia time yet?", then: 0 },
        ]);

        // The people, grouped by rank.
        await cue("grouped by rank");
        await page.getByTestId("conversation-toolbar-nicklist").tap();
        await expect(chat.nicklist).toBeVisible();
        await focus(chat.nicklist);
        await pace(3600);
        await page.getByTestId("conversation-toolbar-nicklist").tap();
        await expect(chat.nicklist).toBeHidden();
        await focus(null);

        await cue("Type slash join");
        await chat.chatInput.tap();
        await thumb(chat.chatInput, `/join ${RETRO}`);
        await chat.chatSendButton.tap();
        await chat.expectTabSelected(RETRO);
        await chatInView(page);

        // A long line: the box grows to two lines while it is typed.
        await cue("The message box grows");
        await chat.chatInput.tap();
        await thumb(chat.chatInput, "/me waves to everyone from the bus", 55);
        await focus(chat.chatInput);
        await pace(600);
        await chat.chatSendButton.tap();
        await focus(null);

        await cue("Colours and bold");
        await chat.formattingToolbarToggle.tap();
        await expect(chat.formattingToolbarPanel).toBeVisible();
        await chat.formatColorButton.tap();
        await chat.formatColorSwatch(4).tap();
        await chat.chatInput.tap();
        await thumb(chat.chatInput, "like it's 1999", 55);
        await chat.chatSendButton.tap();
        await chat.expectMessageVisible("like it's 1999");
        // On a phone the toolbar folds away once the line is sent.
        await expect(chat.formattingToolbarPanel).toBeHidden();

        await cue("type a slash");
        await chat.chatInput.tap();
        await thumb(chat.chatInput, "/");
        await expect(chat.autocompleteDropdown).toBeVisible();
        await focus(chat.autocompleteDropdown);
        await pace(2000);
        await thumb(chat.chatInput, "jo", 160);
        await chat.expectAutocompleteContains("/join");
      },
      { kind: "full", cameras: [PIXEL] },
    );

    // Off camera: the half-typed command goes.
    await chat.chatInput.fill("");
    await expect(chat.autocompleteDropdown).toBeHidden();
  });

  test("03 a channel of your own", async () => {
    const shot = shotFor(3);
    const chat = await viewerChat();
    const page = viewer;

    // Off camera: Pixel founds the channel, and friends drop in.
    if ((await chat.conversationRow(HAVEN).count()) === 0) {
      await chat.sendMessage(`/join ${HAVEN}`);
      await chat.expectTabVisible(HAVEN);
      await chat.sendMessage(`/topic my own little corner of the net`);
      for (const nick of [LUMEN, "kestrel"]) {
        await cast.command(nick, `/join ${HAVEN}`);
        await cast.member(nick).chat.expectTabSelected(HAVEN);
      }
      await cast.play(HAVEN_EARLIER);
    }
    await inChannel(chat, HAVEN);
    const tab = (name: string) =>
      chat.channelCentralDialog
        .locator(
          `button[data-target="${name}"], button[phx-value-tab="${name}"]`,
        )
        .first();

    await filmCrew(
      { [PIXEL]: page },
      shot,
      async ({ cue, focus, pace }) => {
        await pace(800);
        await cue("Channel Central puts it");
        await page.getByTestId("conversation-toolbar-channel-central").tap();
        await expect(chat.channelCentralPanel("general")).toBeVisible();
        await pace(1300);
        await tab("modes").tap();
        await expect(chat.channelCentralPanel("modes")).toBeVisible();
        await pace(1000);
        await tab("access_lists").tap();
        await expect(chat.channelCentralPanel("access_lists")).toBeVisible();

        await cue("Tick moderated");
        await tab("modes").tap();
        const modes = chat.channelCentralPanel("modes");
        await modes.getByLabel("Moderated (+m)").tap();
        await pace(250);
        await modes.getByLabel("Topic Lock (+t)").tap();
        const apply = modes.getByRole("button", { name: "Apply Modes" });
        await apply.scrollIntoViewIfNeeded();
        await apply.tap();
        await expect(modes.getByLabel("Moderated (+m)")).toBeChecked();

        await cue("Register the channel");
        const registration = tab("registration");
        await registration.scrollIntoViewIfNeeded();
        await registration.tap();
        const status = chat.channelCentralDialog.getByTestId("cc-cs-status");
        await expect(status).toContainText("Not registered");
        await page.getByTestId("cc-cs-register").tap();
        await expect(status).toContainText("Registered");
        await focus(status);
        await pace(900);
        await chat.channelCentralDialog
          .locator('[data-window-control="close"]')
          .first()
          .tap();
        await expect(chat.channelCentralDialog).toBeHidden();
        await focus(chat.topicBar);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  test("04 bots that do real work", async () => {
    const shot = shotFor(4);
    const chat = await viewerChat();
    const page = viewer;
    await inChannel(chat, "#lobby");

    try {
      await filmCrew(
        { [PIXEL]: page },
        shot,
        async ({ cue, focus }) => {
          // The newcomer is on the way in while the bot is introduced.
          const arriving = cast.enter(NEWCOMER);

          await cue("Patches greets everyone");
          await arriving;
          await chat.expectMessageVisible(`Welcome to #lobby, ${NEWCOMER}!`);
          await focus(chat.messageList);

          await cue("roll two dice");
          await chat.chatInput.tap();
          await thumb(chat.chatInput, `!${BOT} roll 2d6`, 60);
          await chat.chatSendButton.tap();
          await chat.expectMessageVisible("Rolling 2d6");

          await cue("Start a round of trivia");
          await chat.chatInput.tap();
          await thumb(chat.chatInput, `!${BOT} trivia start`, 60);
          await chat.chatSendButton.tap();
          await chat.expectMessageVisible("Q1/");
        },
        { kind: "full", cameras: [PIXEL] },
      );
    } finally {
      // Off camera: a running quiz would keep posting into #lobby, and the
      // newcomer leaves so a retake can greet them again.
      await page.waitForTimeout(1100);
      await chat.sendMessage(`!${BOT} trivia stop`);
      if (cast.nicks.includes(NEWCOMER)) await cast.leave(NEWCOMER);
    }
  });

  test("05 just the two of you", async () => {
    test.setTimeout(6 * 60_000);
    const shot = shotFor(5);
    const chat = await viewerChat();
    const page = viewer;
    const me = pixel(chat);
    const file = propFile(FILE, FILE_MB);

    // Off camera: Pixel is in lumen's private chat, which holds one line;
    // lumen is in #lobby. This is the only scene that opens a session, so
    // the private chat shows no other.
    if ((await chat.conversationRow(LUMEN).count()) === 0) {
      await chat.sendMessage(`/query ${LUMEN}`);
      await chat.expectTabVisible(LUMEN);
      await lumen.chat.sendMessage(`/msg ${PIXEL} got a minute? 📞`);
      await chat.expectMessageVisible("got a minute?");
    }
    // /query focuses the private chat, whichever conversation is open.
    await chat.sendMessage(`/query ${LUMEN}`);
    await chat.expectTabSelected(LUMEN);
    await expect(chat.chatInput).toHaveAttribute("placeholder", /lumen/);
    await chatInView(page);
    await inChannel(lumen.chat, "#lobby");
    await sessionAllowed();

    let mine: Page | undefined;
    let theirs: Page | undefined;
    let done = false;
    let rally: Promise<void> | undefined;
    try {
      await filmCrew(
        { [PIXEL]: page, [LUMEN]: lumen.page },
        shot,
        async ({ cue, follow, focus, pace }) => {
          await pace(400);
          await chat.chatInput.tap();
          await thumb(chat.chatInput, `/p2p ${LUMEN}`, 110);

          await cue("Pixel types slash p2p lumen");
          await chat.chatSendButton.tap();
          // The host goes into the starting room while the invite travels;
          // lumen follows once the host is in.
          const hostEntering = enterViaCard(page, viewerCtx);

          // The invitation reaches lumen's phone as a toast.
          const toast = lumen.page.locator(
            ".toast-notification[data-toast-action]",
          );
          await expect(toast).toBeVisible({ timeout: 20_000 });
          await focus(toast);
          mine = await hostEntering;
          await follow(mine);
          await expect(mine.getByTestId("p2p-starting-room")).toBeVisible();
          // The toast stays up for the sentence that names it.
          await pace(1400);
          await toast.getByRole("button", { name: "Open" }).tap();
          await lumen.chat.expectTabSelected(PIXEL);
          theirs = await enterViaCard(lumen.page, lumen.ctx);
          await follow(theirs);

          await cue("checks your camera");
          for (const tab of [mine, theirs]) {
            await expect(tab.getByTestId("p2p-starting-room")).toBeVisible();
          }
          await pace(1300);
          await theirs.getByTestId("p2p-room-ready").tap();
          await pace(300);
          await mine.getByTestId("p2p-room-ready").tap();
          const start = mine.getByTestId("p2p-room-start");
          await expect(start).toBeEnabled({ timeout: 20_000 });
          await start.tap();

          await cue("The call goes straight");
          for (const tab of [mine, theirs]) {
            await expect(tab.getByTestId("p2p-session-console")).toBeVisible({
              timeout: 20_000,
            });
          }
          for (const tab of [mine, theirs]) {
            await expect
              .poll(() => remoteVideoLive(tab), { timeout: 30_000 })
              .toBe(true);
          }

          await cue("lumen sends a file");
          await Promise.all(
            [mine, theirs].map((tab) => phoneSection(tab, "files")),
          );
          await theirs.locator("#lobby-file-input").setInputFiles(file);
          const panel = mine.getByTestId("lobby-file-panel");
          await expect(panel.getByTestId("file-transfer")).toContainText(FILE, {
            timeout: 15_000,
          });
          const accept = panel.getByTestId("file-transfer-accept");
          await accept.scrollIntoViewIfNeeded();
          await accept.tap();
          await focus(panel.getByTestId("file-transfer").first());

          await cue("Then a game");
          await focus(null);
          await Promise.all(
            [mine, theirs].map((tab) => phoneSection(tab, "games")),
          );
          await mine
            .getByTestId("lobby-game-panel")
            .getByRole("button", { name: "Hex Pong" })
            .tap();
          const consent = theirs.getByTestId("lobby-game-consent");
          await expect(consent).toBeVisible({ timeout: 15_000 });
          await consent.getByRole("button", { name: "Accept" }).tap();
          for (const tab of [mine, theirs]) {
            await expect(tab.locator("#lobby-game-canvas canvas")).toBeVisible({
              timeout: 20_000,
            });
          }
          rally = padRally([mine, theirs], () => done);
        },
        { kind: "split", cameras: [PIXEL, LUMEN] },
      );
    } finally {
      done = true;
      await rally;
      await endSession(mine, theirs);
    }
  });

  test("06 everyone at once", async () => {
    test.setTimeout(5 * 60_000);
    const shot = shotFor(6);
    const chat = await viewerChat();
    const page = viewer;
    await inChannel(chat, RETRO);
    await inChannel(lumen.chat, RETRO);

    // Off camera: part of the cast is already in #retro's conference.
    const conference: Page[] = [];
    for (const nick of CONFERENCE) {
      const member = cast.member(nick);
      await member.chat.switchToTab(RETRO);
      const call = await enterThroughNewCard(
        member.page,
        member.ctx,
        "group-call-open",
      );
      await expect(call.getByTestId("group-call-prejoin")).toBeVisible({
        timeout: 20_000,
      });
      await joinConference(call);
      conference.push(call);
    }
    await chatInView(page);
    await chatInView(lumen.page);
    const address = (await page
      .getByTestId("share-message-enter")
      .last()
      .getAttribute("href"))!;

    let mine: Page | undefined;
    let theirs: Page | undefined;
    try {
      await filmCrew(
        { [PIXEL]: page, [LUMEN]: lumen.page },
        shot,
        async ({ cue, follow, focus, pace }) => {
          await pace(300);
          // The press writes the running conference's card again; its
          // address is already known, so each follows it at once.
          const enter = async (p: Page, c: BrowserContext) => {
            await p.getByTestId("group-call-open").tap();
            return followCard(p, c, address);
          };
          [mine, theirs] = await Promise.all([
            enter(page, viewerCtx),
            enter(lumen.page, lumen.ctx),
          ]);
          await follow(mine);
          await follow(theirs);

          await cue("A device check first");
          for (const tab of [mine, theirs]) {
            await expect(tab.getByTestId("group-call-prejoin")).toBeVisible({
              timeout: 20_000,
            });
          }
          await pace(900);
          for (const tab of [mine, theirs]) {
            await tab.getByTestId("group-call-prejoin-join").tap();
          }
          for (const tab of [mine, theirs]) {
            await expect(tab.getByTestId("group-call-webrtc")).toBeVisible({
              timeout: 20_000,
            });
          }

          await cue("Raise your hand");
          const hand = theirs.getByTestId("group-call-hand-toggle");
          await hand.scrollIntoViewIfNeeded();
          await hand.tap();
          const seen = mine
            .locator(
              `[data-group-call-video-tile][data-local="false"]:has([data-group-call-hand-badge])`,
            )
            .first();
          await expect(seen).toBeVisible({ timeout: 10_000 });
          await seen.scrollIntoViewIfNeeded();
          await focus(seen);

          await cue("Reactions say the rest");
          await focus(null);
          const reactions = mine.getByTestId("group-call-reactions-toggle");
          await reactions.scrollIntoViewIfNeeded();
          await reactions.tap();
          await mine.getByTestId("group-call-reaction-heart").tap();
        },
        { kind: "split", cameras: [PIXEL, LUMEN] },
      );
    } finally {
      for (const tab of [mine, theirs, ...conference])
        if (tab && !tab.isClosed()) await tab.close();
      await page.bringToFront();
      await lumen.page.bringToFront();
    }
  });

  test("07 walk into the conversation", async () => {
    test.setTimeout(5 * 60_000);
    const shot = shotFor(7);
    const chat = await viewerChat();
    const page = viewer;

    // Off camera: the crowd is already in #retro's Space, pacing about.
    const crowd: Page[] = [];
    for (const [nick, avatar] of SPACE_CROWD) {
      const member = cast.member(nick);
      await member.chat.switchToTab(RETRO);
      const space = await openSpace(member.page, member.ctx);
      await pickAvatar(space, avatar);
      crowd.push(space);
    }
    let done = false;
    const pacing = crowd.map((space, i) => wander(space, i * 450, () => done));
    await inChannel(chat, RETRO);

    let space: Page | undefined;
    try {
      await filmCrew(
        { [PIXEL]: page },
        shot,
        async ({ cue, follow, pace }) => {
          await pace(500);
          space = await openSpace(page, viewerCtx);
          await follow(space);

          await cue("pick a character");
          await pickAvatar(space, "monk");

          await cue("Walk with the pad");
          await holdTouch(space, space.locator('[data-pad-dir="right"]'), 750);
          await holdTouch(space, space.locator('[data-pad-dir="up"]'), 450);

          await cue("What you say floats");
          const say = space.getByTestId("space-say-input");
          await say.tap();
          await thumb(say, "hi all!", 60);
          await say.press("Enter");
          await expect(space.getByTestId("space-said")).toHaveText(
            `${PIXEL}: hi all!`,
          );
          await pace(500);
          await sayIn(RETRO, [
            { by: "kestrel", says: `hey ${PIXEL}! over here`, then: 0 },
          ]);
        },
        { kind: "full", cameras: [PIXEL] },
      );
    } finally {
      done = true;
      await Promise.all(pacing);
      await space?.close();
      for (const tab of crowd) await tab.close();
      await page.bringToFront();
    }
  });

  test("08 the arcade", async () => {
    test.setTimeout(5 * 60_000);
    const shot = shotFor(8);
    const chat = await viewerChat();
    const page = viewer;

    // Off camera: DOOM's 7.5 MB are cached, so Play is quick on camera.
    await warmDoom(viewerCtx);
    await page.bringToFront();
    await arcadeClosed(page);
    await inChannel(chat, "#lobby");
    await sayIn("#lobby", ARCADE_TALK);
    await chatInView(page);

    let doom: Page | undefined;
    try {
      await filmCrew(
        { [PIXEL]: page },
        shot,
        async ({ cue, follow, focus, pace }) => {
          await pace(200);
          await chat.startButton.tap();
          await chat.startGamesSubmenuTrigger.tap();
          await page.getByTestId("start-menu-folder-arcade").tap();
          await page.getByTestId("start-menu-folder-arcade-fps").tap();

          await cue("DOOM, Quake and Wolfenstein");
          await page.getByTestId("start-menu-item-game-doom_shareware").tap();
          await expect(page.getByTestId("arcade-game-preview")).toBeVisible();
          await pace(1200);
          // Play now: the game loads while the sentence is still being said.
          doom = await startDoomTapped(page, "e1m1");
          await follow(doom);

          await cue("a pad appears on screen");
          await readyDoomOnPhone(doom);
          await focus(doom.locator(".rhc-pad"));

          await cue("Walk, turn, and fire");
          await focus(null);
          await playDoomOnPad(doom, 2500);
        },
        { kind: "full", cameras: [PIXEL] },
      );
    } finally {
      if (doom && !doom.isClosed()) await doom.close();
      await page.bringToFront();
      await arcadeClosed(page);
    }
  });

  test("09 small things that add up", async () => {
    test.setTimeout(5 * 60_000);
    const shot = shotFor(9);
    const chat = await viewerChat();
    const page = viewer;

    // Off camera: a friend on Pixel's notify list, registered but offline;
    // a link has gone by in #retro.
    if (!cast.nicks.includes(FRIEND)) {
      await cast.enter(FRIEND);
      await cast.leave(FRIEND);
    }
    await chat.switchToStatusTab();
    await chat.sendMessage(`/notify add ${FRIEND}`);
    await inChannel(chat, RETRO);
    await sayIn(RETRO, [
      { by: "m0dem", says: `and every game we have: ${LINK}` },
      { by: "bytebard", says: "IRQ 5 is the one you want, trust me" },
    ]);
    const card = chat.messageRowByText(LINK).locator(".chat-link-card");
    await expect(card).toBeVisible({ timeout: 30_000 });
    await chatInView(page);

    // The notify list reports an arrival some seconds after it happens, so
    // the friend starts signing in before the camera does.
    const arriving = cast.enter(FRIEND);
    await page.waitForTimeout(9000);

    try {
      await filmCrew(
        { [PIXEL]: page },
        shot,
        async ({ cue, focus, pace }) => {
          await cue("Link previews");
          await card.scrollIntoViewIfNeeded();
          await focus(card);

          await cue("A catcher for every link");
          await focus(null);
          await tapMenu(page, "tools", "toggle_url_catcher");
          await expect(chat.urlCatcherDialog).toBeVisible();

          await cue("when friends come online");
          await chat.urlCatcherDialog
            .locator('[data-window-control="close"]')
            .first()
            .tap();
          await tapMenu(page, "view", "toggle_notify_list");
          await expect(chat.notifyListDialog).toBeVisible();
          await expect(chat.notifyListRow(FRIEND)).toContainText("Online", {
            timeout: 6_000,
          });
          await focus(chat.notifyListRow(FRIEND));

          await cue("Search, with the keyboard up");
          await focus(null);
          await chat.notifyListDialog
            .locator('[data-window-control="close"]')
            .first()
            .tap();
          await tapMenu(page, "edit", "toggle_search");
          await expect(chat.searchBar).toBeVisible();
          await chat.searchBarInput.tap();
          await keyboardUp(page);
          await thumb(chat.searchBarInput, "IRQ", 90);
          await expect(
            page.locator("mark.search-highlight-active"),
          ).toHaveCount(1);
          await focus(page.locator("mark.search-highlight-active"));

          await cue("help for everything");
          await focus(null);
          await keyboardDown(page);
          await pace(200);
          await tapMenu(page, "help", "help_topics");
          await expect(chat.helpContentPane).toBeVisible();
        },
        { kind: "full", cameras: [PIXEL] },
      );
    } finally {
      await arriving;
      // Off camera: back from Help to the chat, Find closed.
      if (/\/chat\/help/.test(page.url())) {
        await page.goBack();
        await chat.waitUntilConnected();
      }
      if (await chat.searchBar.isVisible()) {
        await chat.searchBar
          .locator('[data-window-control="close"]')
          .first()
          .tap();
      }
    }
  });

  test("10 open source", async () => {
    const shot = shotFor(10);
    const chat = await viewerChat();
    const page = viewer;
    await inChannel(chat, "#lobby");
    await sayIn("#lobby", NIGHT_TALK);
    await chatInView(page);

    await filmCrew(
      { [PIXEL]: page },
      shot,
      async ({ cue, focus, pace }) => {
        await pace(200);
        await chat.startButton.tap();
        await chat.helpSubmenuTrigger.tap();
        await expect(chat.startAboutItem).toBeVisible();
        await focus(page.getByTestId("start-menu-item-license"));
        await pace(1500);
        await chat.startAboutItem.tap();
        await expect(chat.aboutDialog).toBeVisible();
        await focus(chat.aboutDialog);

        await cue("Use it on your phone");
        await pace(2500);
        await chat.aboutOkButton.tap();
        await expect(chat.aboutDialog).toBeHidden();
        await focus(null);
      },
      { kind: "full", cameras: [PIXEL] },
    );
  });

  // Filmed last: the room at its liveliest, and a session in scene 5's
  // private chat stays the only one there.
  test("00 cold open", async () => {
    test.setTimeout(5 * 60_000);
    const shot = shotFor(0);
    const chat = await viewerChat();
    const page = viewer;
    await inChannel(chat, "#lobby");

    // Off camera: DOOM already running in a tab of its own, its pad drawn,
    // for the glimpse at the end of the second sentence.
    const doom = await viewerCtx.newPage();
    await doom.goto(`${DOOM_TITLE}?-warp&1&1&-skill&3`);
    await readyDoomOnPhone(doom);
    await page.bringToFront();
    await sayIn("#lobby", LIVELY.slice(0, 2));
    await chatInView(page);

    try {
      await filmCrew(
        { [PIXEL]: page },
        shot,
        async ({ cue, follow, pace }) => {
          // #lobby keeps talking while the camera watches.
          const talking = sayIn("#lobby", LIVELY.slice(2));

          await cue("Channels, operators, bots");
          await page.getByTestId("conversation-toolbar-nicklist").tap();
          await expect(chat.nicklist).toBeVisible();
          await pace(1700);
          await page.getByTestId("conversation-toolbar-nicklist").tap();
          await expect(chat.nicklist).toBeHidden();
          await pace(200);
          await chat.startButton.tap();
          await chat.startGamesSubmenuTrigger.tap();
          await expect(
            page.getByTestId("start-menu-folder-arcade"),
          ).toBeVisible();
          await pace(1500);
          await follow(doom);
          await doom.bringToFront();
          await playDoomOnPad(doom, 1800);

          await cue("All in the browser");
          await playDoomOnPad(doom, 2400);
          await talking;
        },
        { kind: "full", cameras: [PIXEL] },
      );
    } finally {
      await doom.close();
      await page.bringToFront();
      await chatInView(page);
    }
  });

  /** A session tab's console on one of its sections, tapped like a thumb. */
  async function phoneSection(tab: Page, section: "call" | "files" | "games") {
    const nav = tab.getByTestId(`p2p-console-nav-${section}`);
    await nav.scrollIntoViewIfNeeded();
    await nav.tap();
    await expect(
      tab.getByTestId(`p2p-console-section-${section}`),
    ).toBeVisible();
  }

  /** Both players work their paddles with the pad until `done` says stop. */
  async function padRally(tabs: Page[], done: () => boolean) {
    await Promise.all(
      tabs.map(async (tab, offset) => {
        let i = offset;
        while (!done() && !tab.isClosed()) {
          const dir = i % 2 === 0 ? "up" : "down";
          await holdTouch(
            tab,
            tab.locator(`[data-pad-dir="${dir}"]`).first(),
            240 + ((i * 97) % 220),
          ).catch(() => {});
          i++;
        }
      }),
    );
  }

  /** Off camera: the session ends, its tabs close, both are back in the chat. */
  async function endSession(mine?: Page, theirs?: Page) {
    if (mine && !mine.isClosed()) {
      if (await mine.getByTestId("p2p-session-console").isVisible()) {
        await consoleSection(mine, "call");
        await mine.getByTestId("p2p-console-end-session").click();
        await mine.getByTestId("p2p-confirm-dialog-confirm").click();
      } else if (await mine.getByTestId("p2p-room-cancel").isVisible()) {
        await mine.getByTestId("p2p-room-cancel").click();
      }
    }
    for (const tab of [mine, theirs])
      if (tab && !tab.isClosed()) await tab.close();
    await expect(statusBarP2P(viewer)).toBeHidden({ timeout: 20_000 });
    await viewer.bringToFront();
    await lumen.page.bringToFront();
  }

  /** Taps Play and the tab's confirm; DOOM opens at its title, or in E1M1. */
  async function startDoomTapped(
    page: Page,
    at: "title" | "e1m1",
  ): Promise<Page> {
    await page.getByTestId("solo-game-start-doom_shareware").tap();
    const popup = viewerCtx.waitForEvent("page");
    await page.getByTestId("open-tab-confirm-open").tap();
    const doom = await popup;
    if (at === "e1m1") await doom.goto(`${DOOM_TITLE}?-warp&1&1&-skill&3`);
    return doom;
  }
});
