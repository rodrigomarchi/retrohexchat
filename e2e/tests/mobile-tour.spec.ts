/**
 * @section MB - Mobile & Touch
 * @flow MB29 [done] Tour on a phone, the cold open: in a busy channel the people button opens the list of people, and Start ▸ Games offers the Retro Games and the Arcade
 * @flow MB30 [done] Tour on a phone, signing up: a nickname and a password typed with the on-screen keyboard up, Register, and the desktop shows one window and the taskbar
 * @flow MB31 [done] Tour on a phone, real IRC: the people grouped by rank, /join with the message box growing to two lines, /me, a coloured line from the toolbar, and the command list filtered as /jo is typed
 * @flow MB32 [done] Tour on a phone, running a channel: Channel Central from the tab row, Moderated and Topic lock applied and shown in the topic bar, the access lists, and registration with ChanServ
 * @flow MB33 [done] Tour on a phone, a bot: it greets someone who walks in, answers a dice roll and asks the first trivia question
 * @flow MB34 [done] Tour on two phones, a private session: the invite's toast opens the private chat, both starting rooms keep Ready and Start on screen and the camera previewed after Ready, the call is live both ways, a file arrives complete, and Hex Pong is played with the pad on screen
 * @flow MB35 [done] Tour on two phones, a group call: the device check, both on one grid, a raised hand on the raiser's picture for the other, and a heart sent
 * @flow MB36 [done] Tour on a phone, a Space: the character creator, the map, a walk with the pad on screen, and a line said there floating over the speaker and landing in the channel
 * @flow MB37 [done] Tour on a phone, the Arcade: Start ▸ Games ▸ Arcade ▸ a DOOM-engine game's sheet (DOOM, Freedoom 1 and 2, FreeDM, Chex Quest, HacX, REKKR), Play opens the game in a tab of its own with its touch pad, and the pad drives the game through its menus into a game of the player's own (not the title's demo) and in play
 * @flow MB40 [done] Tour on a phone, LibreQuake: Start ▸ Games ▸ Arcade ▸ First-Person Shooters ▸ LibreQuake's sheet, Play opens it in a tab of its own with its touch pad, its data loads whole, and the pad's Enter picks Solo and New Game into a game of the player's own, where the disc walks and Fire fires
 * @flow MB41 [done] Tour on a phone, Wolfenstein 3D: Start ▸ Games ▸ Arcade ▸ First-Person Shooters ▸ Wolfenstein 3D's sheet, Play opens it in a tab of its own with its touch pad, ECWolf loads the shareware episode's data, the pad's Esc and Enter go from the title into Floor 1, where the disc walks and Fire fires
 * @flow MB42 [done] Tour on a phone, Quake shareware: Start ▸ Games ▸ Arcade ▸ First-Person Shooters ▸ Quake's sheet, Play opens it in a tab of its own with its touch pad, its shareware pak loads whole, the pad's Esc and Enter go from the title's demo into the start hall, where the disc walks and Fire fires
 * @flow MB43 [done] Tour on a phone, the Quake II demo: Start ▸ Games ▸ Arcade ▸ First-Person Shooters ▸ the Quake II demo's sheet, Play opens it in a tab of its own with its touch pad, the demo's pak loads whole, the pad's Esc and Enter go from the title's demo into Outer Base, where the disc walks and Fire fires
 * @flow MB44 [done] Tour on a phone, Beneath a Steel Sky: Start ▸ Games ▸ Arcade ▸ Adventures ▸ its sheet, Play opens it in a tab of its own with the point-and-click pad (Esc, No, Menu, Action, Keys), its CD data loads whole, the pad's Esc skips the introduction, a tap on the picture walks Foster, and Action turns the next tap into a right click
 * @flow MB45 [done] Tour on a phone, Drascula: Start ▸ Games ▸ Arcade ▸ Adventures ▸ its sheet, Play opens it in a tab of its own with the point-and-click pad (Esc, No, Menu, Action, Keys), the pad's Esc skips the introduction, Action then a tap opens and closes the verbs and inventory, a tap held on the floor walks John Hacker, Esc asks to quit and the pad's No stays, and Menu opens ScummVM's menu, whose Resume takes a tap
 * @flow MB46 [done] Tour on a phone, Dreamweb: Start ▸ Games ▸ Arcade ▸ Adventures ▸ its sheet, Play opens it in a tab of its own with the point-and-click pad (Esc, No, Menu, Action, Keys), the pad's Esc skips the introduction into Eden's bedroom, a tap on the jeans names them, the disk icon leads to ScummVM's save list, and Keys opens the phone's keyboard, whose typing names the save
 * @flow MB47 [done] Tour on a phone, Flight of the Amazon Queen: Start ▸ Games ▸ Arcade ▸ Adventures ▸ its sheet, Play opens it in a tab of its own with the point-and-click pad (Esc, No, Menu, Action, Keys), the pad's Esc skips the introduction into Joe's hotel room, a tap walks Joe, and Look at from the panel then a tap on the chest makes him say what he sees
 * @flow MB48 [done] Tour on a phone, Lure of the Temptress: Start ▸ Games ▸ Arcade ▸ Adventures ▸ its sheet, Play opens it in a tab of its own with the point-and-click pad and Lure's own ▲ ▼, the pad's Esc skips the introduction into Diermot's cell, a tap walks him, Action then a tap opens a menu of actions, ▼ lights Status and a tap picks it, and the pad's Esc asks whether to quit and No stays
 * @flow MB49 [done] Tour on a phone, Soltys: Start ▸ Games ▸ Arcade ▸ Adventures ▸ its sheet, Play opens it in a tab of its own with the point-and-click pad, the pad's Esc skips the opening credits into the chief's yard, a tap on the shed's door walks him to it, and Action then a tap opens it
 * @flow MB38 [done] Tour on a phone, the small things: a link preview, the URL Catcher, the Notify list seeing a friend come online, Find with the keyboard up keeping the match in view, and the Help window
 * @flow MB39 [done] Tour on a phone, open source: Start ▸ Help holds GitHub, the MIT License and About, which opens and closes
 *
 * The phone tour: every beat of the "tour on a phone" episode, walked on a
 * 360x640 touch phone, one test per scene. The video director for that
 * episode (e2e/director/ep37-tour-on-a-phone.director.ts) films these steps.
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import {
  Browser,
  BrowserContext,
  chromium,
  devices,
  expect,
  Locator,
  Page,
  test,
} from "@playwright/test";
import { closeUsers, TestUser } from "../helpers/chatUsers";
import { enterAs } from "../helpers/characters";
import { adminNick, adminPassword, e2eURL } from "../helpers/env";
import { remoteVideoLive } from "../helpers/p2pFlows";
import { shot } from "../helpers/screenshots";
import { pastRatingCard } from "../helpers/wolfensteinTitle";
import { inTavern, promptRed } from "../helpers/drascula";
import { inPlay } from "../helpers/dreamweb";
import { inPlay as fotaqInPlay } from "../helpers/fotaq";
import { actionsOpen, inCell } from "../helpers/lure";
import {
  chiefAtStart,
  inPlay as soltysInPlay,
  shedOpen,
} from "../helpers/soltys";
import { pictureBox } from "../helpers/scummvmPicture";
import { enterThroughNewCard, enterViaCard } from "../helpers/surfaceEntry";
import { installSyntheticMedia } from "../helpers/syntheticMedia";
import {
  holdTouch,
  installOnScreenKeyboard,
  ON_SCREEN_KEYBOARD,
  setOnScreenKeyboard,
} from "../helpers/touch";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage, uniqueNickname } from "../pages/ConnectPage";
import { writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";

const PHONE = { width: 360, height: 640 };
const PHONE_CONTEXT = {
  viewport: PHONE,
  userAgent: devices["Pixel 5"].userAgent,
  isMobile: true,
  hasTouch: true,
};
const PASSWORD = "pass12345";

test.use(PHONE_CONTEXT);
test.describe.configure({ mode: "serial" });

/** Someone signed in, on a phone unless `desk`; with a camera when `media`. */
async function person(
  browser: Browser,
  prefix: string,
  { desk = false, media = false } = {},
): Promise<TestUser> {
  const ctx: BrowserContext = await browser.newContext({
    ...(desk ? {} : PHONE_CONTEXT),
    ...(media ? { permissions: ["microphone", "camera"] } : {}),
  });
  if (media) await installSyntheticMedia(ctx);
  await ctx.addInitScript(installOnScreenKeyboard);
  const page = await ctx.newPage();
  const connect = new ConnectPage(page);
  const chat = new ChatPage(page);
  const nick = uniqueNickname(prefix);
  await connect.open();
  await connect.enterNickname(nick);
  await connect.registerWithPassword(PASSWORD);
  await chat.waitUntilConnected();
  return { chat, connect, ctx, page, nick, password: PASSWORD };
}

/** The server operator, who alone can make a bot. */
async function operator(browser: Browser): Promise<TestUser> {
  const ctx = await browser.newContext({});
  const page = await ctx.newPage();
  const connect = new ConnectPage(page);
  const chat = new ChatPage(page);
  await connect.open();
  await connect.signIn(adminNick(), adminPassword());
  await chat.waitUntilConnected();
  return {
    chat,
    connect,
    ctx,
    page,
    nick: adminNick(),
    password: adminPassword(),
  };
}

function channel(prefix: string): string {
  return `#${prefix}${Math.random().toString(36).slice(2, 7)}`;
}

/** The phone's drawers put away: the conversation itself on screen. */
async function chatInView(page: Page) {
  for (const drawer of ["conversations", "nicklist"]) {
    const toggle = page.getByTestId(`conversation-toolbar-${drawer}`);
    if ((await toggle.getAttribute("aria-pressed")) === "true") {
      await toggle.tap();
      await expect(toggle).toHaveAttribute("aria-pressed", "false");
    }
  }
}

/** Taps the message box, types with the keyboard up, taps Send. */
async function send(chat: ChatPage, text: string) {
  await chat.chatInput.tap();
  await setOnScreenKeyboard(chat.page, ON_SCREEN_KEYBOARD);
  await chat.chatInput.fill(text);
  await chat.chatSendButton.tap();
  await expect(chat.chatInput).toHaveValue("");
  await setOnScreenKeyboard(chat.page, 0);
}

/** Joins `name` from the message box, and puts the drawers away. */
async function join(chat: ChatPage, name: string) {
  await send(chat, `/join ${name}`);
  await chat.expectTabSelected(name);
  await chatInView(chat.page);
}

/** Opens a phone's menu-bar drawer on the section holding `action`, and taps it. */
async function tapMenuAction(page: Page, action: string) {
  const rail = page.getByTestId("app-mobile-menu-rail");
  const drawer = page
    .getByTestId("menu-bar")
    .locator("[data-menubar-dropdown]:not(.u-hidden)");
  for (const section of await rail.locator("[data-mobile-menu-open]").all()) {
    await section.tap();
    const item = drawer.getByTestId(`context-menu-item-${action}`);
    if (await item.isVisible().catch(() => false)) {
      await item.tap();
      return;
    }
    if (await drawer.isVisible().catch(() => false)) await section.tap();
  }
  throw new Error(`no section of the phone's menu holds ${action}`);
}

/** A window's own close control. */
async function closeWindow(window: Locator) {
  await window.locator('[data-window-control="close"]').first().tap();
  await expect(window).toBeHidden();
}

/** `inner` lies whole inside `outer`'s box. */
async function expectInside(inner: Locator, outer: Locator) {
  const a = (await inner.boundingBox())!;
  const b = (await outer.boundingBox())!;
  expect(a.x).toBeGreaterThanOrEqual(b.x - 1);
  expect(a.y).toBeGreaterThanOrEqual(b.y - 1);
  expect(a.x + a.width).toBeLessThanOrEqual(b.x + b.width + 1);
  expect(a.y + a.height).toBeLessThanOrEqual(b.y + b.height + 1);
}

/** A picture of a canvas, to tell whether what it draws has changed. */
function canvasPicture(canvas: Locator): Promise<Buffer> {
  return canvas.screenshot({ animations: "allow" });
}

test.describe("The tour on a 360x640 phone", () => {
  test("00 cold open: the people button and Start ▸ Games", async ({
    browser,
  }) => {
    const room = channel("lobby");
    const me = await person(browser, "mbcold");
    const pal = await person(browser, "mbpal", { desk: true });
    try {
      await join(me.chat, room);
      await pal.chat.sendMessage(`/join ${room}`);
      await pal.chat.sendMessage("anyone up for a deathmatch later?");
      await me.chat.expectMessageVisible("anyone up for a deathmatch later?");

      await me.page.getByTestId("conversation-toolbar-nicklist").tap();
      await expect(me.chat.nicklist).toBeVisible();
      await expect(me.chat.nicklistItem(pal.nick)).toBeVisible();
      await shot(me.page, "people");
      await chatInView(me.page);

      await me.chat.startButton.tap();
      await expect(me.chat.startMenu).toBeVisible();
      await me.chat.startGamesSubmenuTrigger.tap();
      for (const folder of ["games", "arcade"]) {
        await expect(
          me.page.getByTestId(`start-menu-folder-${folder}`),
        ).toBeInViewport();
      }
      await shot(me.page, "start-games");
    } finally {
      await closeUsers([me, pal]);
    }
  });

  test("01 signing up with the keyboard up, onto the phone desktop", async ({
    page,
  }) => {
    await page.addInitScript(installOnScreenKeyboard);
    const connect = new ConnectPage(page);
    const chat = new ChatPage(page);
    await connect.open();
    const nickname = page.locator("#nickname");
    await nickname.tap();
    await setOnScreenKeyboard(page, ON_SCREEN_KEYBOARD);
    await nickname.fill(uniqueNickname("mbjoin"));
    await expect(connect.connectButton).toBeInViewport();
    await connect.connectButton.tap();

    const password = page.locator("#reg-password");
    await expect(password).toBeVisible({ timeout: 15_000 });
    await password.tap();
    await password.fill(PASSWORD);
    const confirm = page.locator("#reg-password-confirm");
    await confirm.tap();
    await confirm.fill(PASSWORD);
    // The window shrinks to the space above the keyboard; Register is
    // scrolled to, the way the browser brings a focused form's button up.
    const register = page.getByTestId("register-btn");
    await register.scrollIntoViewIfNeeded();
    await expect(register).toBeInViewport();
    expect(
      (await register.boundingBox())!.y +
        (await register.boundingBox())!.height,
    ).toBeLessThanOrEqual(PHONE.height - ON_SCREEN_KEYBOARD);
    await shot(page, "register-keyboard-up");
    await register.tap();
    await setOnScreenKeyboard(page, 0);

    await chat.waitUntilConnected();
    // One window at a time, the whole screen, and the taskbar under it.
    const window = page.getByTestId("chat-window");
    await expect(window).toBeVisible();
    const box = (await window.boundingBox())!;
    expect(box.width).toBeGreaterThanOrEqual(PHONE.width - 2);
    await expect(chat.startButton).toBeInViewport();
    await shot(page, "desktop");
  });

  test("02 real IRC with a thumb", async ({ browser }) => {
    const lobby = channel("lobby");
    const retro = channel("retro");
    const owner = await person(browser, "mbown", { desk: true });
    const op = await person(browser, "mbop", { desk: true });
    const voice = await person(browser, "mbvce", { desk: true });
    const me = await person(browser, "mbirc");
    const { chat, page } = me;
    try {
      for (const u of [owner, op, voice]) {
        await u.chat.sendMessage(`/join ${lobby}`);
        await u.chat.expectTabSelected(lobby);
      }
      await owner.chat.sendMessage(`/op ${op.nick}`);
      await owner.chat.sendMessage(`/voice ${voice.nick}`);
      await owner.chat.sendMessage(`/join ${retro}`);
      await owner.chat.expectTabSelected(retro);
      await join(chat, lobby);

      // The people, grouped by rank.
      await page.getByTestId("conversation-toolbar-nicklist").tap();
      const section = (label: string) =>
        chat.nicklist.locator(".chat-nicklist-section").filter({
          has: page.locator(".chat-nicklist-section__label", {
            hasText: new RegExp(`^${label}$`),
          }),
        });
      await expect(section("Owner")).toContainText(owner.nick);
      await expect(section("Operator")).toContainText(op.nick);
      await expect(section("Voiced")).toContainText(voice.nick);
      await shot(page, "people-by-rank");
      await chatInView(page);

      // The box grows to two lines while a command is typed.
      await chat.chatInput.tap();
      await setOnScreenKeyboard(page, ON_SCREEN_KEYBOARD);
      const oneLine = (await chat.chatInput.boundingBox())!.height;
      await chat.chatInput.pressSequentially(
        `/join ${retro} — the room for old machines`,
      );
      await expect
        .poll(async () => (await chat.chatInput.boundingBox())!.height)
        .toBeGreaterThan(oneLine + 8);
      await shot(page, "box-grown");
      await chat.chatInput.fill(`/join ${retro}`);
      await chat.chatSendButton.tap();
      await setOnScreenKeyboard(page, 0);
      await chat.expectTabSelected(retro);
      await chatInView(page);

      await send(chat, "/me waves");
      await expect(chat.messageList).toContainText("* waves");

      // A red line from the formatting toolbar.
      await chat.formattingToolbarToggle.tap();
      await expect(chat.formattingToolbarPanel).toBeVisible();
      await chat.formatColorButton.tap();
      await chat.formatColorSwatch(4).tap();
      await chat.chatInput.tap();
      await chat.chatInput.pressSequentially("colors work like it's 1999");
      await chat.chatSendButton.tap();
      await chat.expectMessageVisible("colors work like it's 1999");
      await expect(
        chat
          .messageRowByText("colors work like it's 1999")
          .locator("[style*='color'], [class*='irc-fg'], [class*='mirc']")
          .first(),
      ).toBeVisible();
      await shot(page, "coloured-line");
      // On a phone the toolbar folds away once the line is sent.
      await expect(chat.formattingToolbarPanel).toBeHidden();

      // Every command, one slash away, filtered as you type.
      await chat.chatInput.tap();
      await chat.chatInput.pressSequentially("/");
      await expect(chat.autocompleteDropdown).toBeVisible();
      await expect(chat.autocompleteDropdown).toBeInViewport();
      await chat.chatInput.pressSequentially("jo");
      await chat.expectAutocompleteContains("/join");
      await shot(page, "commands-filtered");
      await chat.chatInput.fill("");
    } finally {
      await closeUsers([owner, op, voice, me]);
    }
  });

  test("03 Channel Central from the tab row", async ({ browser }) => {
    const me = await person(browser, "mbcc");
    const { chat, page } = me;
    const haven = channel("haven");
    try {
      await join(chat, haven);
      const button = page.getByTestId("conversation-toolbar-channel-central");
      await expect(button).toBeInViewport({ ratio: 1 });
      await button.tap();
      await expect(chat.channelCentralDialog).toBeVisible();
      await expect(chat.channelCentralPanel("general")).toBeVisible();
      await shot(page, "cc-general");

      const tab = (name: string) =>
        chat.channelCentralDialog
          .locator(
            `button[data-target="${name}"], button[phx-value-tab="${name}"]`,
          )
          .first();
      await tab("modes").tap();
      const modes = chat.channelCentralPanel("modes");
      await expect(modes).toBeVisible();
      await modes.getByLabel("Moderated (+m)").tap();
      await modes.getByLabel("Topic Lock (+t)").tap();
      const apply = modes.getByRole("button", { name: "Apply Modes" });
      await apply.scrollIntoViewIfNeeded();
      await apply.tap();
      await expect(modes.getByLabel("Moderated (+m)")).toBeChecked();
      await expect(modes.getByLabel("Topic Lock (+t)")).toBeChecked();
      await shot(page, "cc-modes-applied");

      await tab("access_lists").tap();
      await expect(chat.channelCentralPanel("access_lists")).toBeVisible();
      await shot(page, "cc-access-lists");

      const registration = tab("registration");
      await registration.scrollIntoViewIfNeeded();
      await registration.tap();
      const status = chat.channelCentralDialog.getByTestId("cc-cs-status");
      await expect(status).toContainText("Not registered");
      await page.getByTestId("cc-cs-register").tap();
      await expect(status).toContainText("Registered");
      await shot(page, "cc-registered");

      await closeWindow(chat.channelCentralDialog);
      // The topic bar says the channel is moderated with its topic locked.
      await expect(chat.topicBar).toContainText(/\+[a-z]*m[a-z]*/);
      await expect(chat.topicBar).toContainText(/\+[a-z]*t[a-z]*/);
      await shot(chat.topicBar, "topic-bar-modes");
    } finally {
      await closeUsers([me]);
    }
  });

  test("04 a bot greets, rolls and asks", async ({ browser }) => {
    const bot = `Patch${Math.random().toString(36).slice(2, 6)}`;
    const room = channel("bots");
    const admin = await operator(browser);
    let me: TestUser | undefined;
    let newcomer: TestUser | undefined;
    try {
      for (const command of [
        `/join ${room}`,
        `/bot create ${bot} Lobby attendant`,
        `/bot set ${bot} cooldown 1000`,
        `/bot set ${bot} greeting_delivery public`,
        `/bot set ${bot} greeting Welcome to ${room}, {nickname}!`,
        `/bot set ${bot} dice_default 1d20`,
        `/bot set ${bot} trivia_category general`,
        `/bot set ${bot} trivia_questions 3`,
        `/bot join ${bot} ${room}`,
      ])
        await admin.chat.sendMessage(command);
      await expect(admin.chat.nicklist).toContainText(bot, { timeout: 15_000 });

      me = await person(browser, "mbbot");
      const { chat, page } = me;
      await join(chat, room);

      newcomer = await person(browser, "mbnew", { desk: true });
      await newcomer.chat.sendMessage(`/join ${room}`);
      await chat.expectMessageVisible(`Welcome to ${room}, ${newcomer.nick}!`);
      await shot(page, "greeting");

      // The bot answers once a second at most, and it has just greeted.
      await page.waitForTimeout(1100);
      await send(chat, `!${bot} roll 2d6`);
      await chat.expectMessageVisible("Rolling 2d6");
      await shot(page, "roll");

      await page.waitForTimeout(1100);
      await send(chat, `!${bot} trivia start`);
      await chat.expectMessageVisible("Q1/", 20_000);
      await expect(chat.messageList.getByText("Q1/").last()).toBeInViewport();
      await shot(page, "trivia");
      await page.waitForTimeout(1100);
      await send(chat, `!${bot} trivia stop`);
    } finally {
      await admin.chat.sendMessage(`/bot destroy ${bot}`).catch(() => {});
      await closeUsers([
        admin,
        ...(me ? [me] : []),
        ...(newcomer ? [newcomer] : []),
      ]);
    }
  });

  test("05 a private session between two phones", async ({ browser }) => {
    test.setTimeout(4 * 60_000);
    const host = await person(browser, "mbph", { media: true });
    const guest = await person(browser, "mbpg", { media: true });
    const file = path.join(tmpdir(), "mobile-tour-pack.zip");
    writeFileSync(file, Buffer.alloc(20 * 1024 * 1024, 7));
    try {
      await send(host.chat, `/query ${guest.nick}`);
      await host.chat.expectTabSelected(guest.nick);
      await chatInView(host.page);
      await send(host.chat, `/p2p ${guest.nick}`);

      // The invite reaches the other phone as a toast that opens the chat.
      const toast = guest.page.locator(
        ".toast-notification[data-toast-action]",
      );
      await expect(toast).toBeVisible({ timeout: 20_000 });
      await expect(toast).toContainText(host.nick);
      await shot(guest.page, "invite-toast");
      await toast.getByRole("button", { name: "Open" }).tap();
      await guest.chat.expectTabSelected(host.nick);

      const hostTab = await enterViaCard(host.page, host.ctx);
      const guestTab = await enterViaCard(guest.page, guest.ctx);
      for (const tab of [hostTab, guestTab]) {
        await expect(tab.getByTestId("p2p-starting-room")).toBeVisible();
        await expect(tab.getByTestId("p2p-room-ready")).toBeInViewport({
          ratio: 1,
        });
      }
      await expect(hostTab.getByTestId("p2p-room-start")).toBeInViewport({
        ratio: 1,
      });
      await shot(hostTab, "starting-room-host");
      await shot(guestTab, "starting-room-guest");
      await hostTab.getByTestId("p2p-room-ready").tap();
      await guestTab.getByTestId("p2p-room-ready").tap();
      const start = hostTab.getByTestId("p2p-room-start");
      await expect(start).toBeEnabled({ timeout: 20_000 });
      // Ready keeps the camera previewed: nothing else opens it before Start.
      for (const tab of [hostTab, guestTab]) {
        await expect(tab.getByTestId("p2p-setup-preview-empty")).toBeHidden();
      }
      await shot(hostTab, "starting-room-host-ready");
      await start.tap();

      for (const tab of [hostTab, guestTab]) {
        await expect(tab.getByTestId("p2p-session-console")).toBeVisible({
          timeout: 20_000,
        });
        await expect
          .poll(() => remoteVideoLive(tab), { timeout: 30_000 })
          .toBe(true);
        // Each camera whole: the picture is fitted, never cropped.
        await expect
          .poll(() =>
            tab
              .locator("#lobby-remote-video")
              .evaluate((v) => getComputedStyle(v).objectFit),
          )
          .toBe("contain");
      }
      await shot(hostTab, "call-host");
      await shot(guestTab, "call-guest");

      // The guest sends a file; the host takes it; it arrives whole.
      const section = async (tab: Page, name: string) => {
        const nav = tab.getByTestId(`p2p-console-nav-${name}`);
        await nav.scrollIntoViewIfNeeded();
        await nav.tap();
        await expect(
          tab.getByTestId(`p2p-console-section-${name}`),
        ).toBeVisible();
      };
      await section(guestTab, "files");
      await section(hostTab, "files");
      await guestTab.locator("#lobby-file-input").setInputFiles(file);
      const panel = hostTab.getByTestId("lobby-file-panel");
      await expect(panel.getByTestId("file-transfer")).toContainText(
        "mobile-tour-pack.zip",
        { timeout: 15_000 },
      );
      const accept = panel.getByTestId("file-transfer-accept");
      await accept.scrollIntoViewIfNeeded();
      await accept.tap();
      await expect(panel.getByTestId("file-transfer-status")).toHaveText(
        /\d+%/,
      );
      await shot(hostTab, "file-progress");
      // Once it is whole, the private chat keeps the transfer as a line.
      await host.chat.expectMessageVisible("File transfer completed", 60_000);
      await shot(host.page, "file-complete");

      // Hex Pong, both playing with the pad on screen.
      await section(hostTab, "games");
      await section(guestTab, "games");
      await hostTab
        .getByTestId("lobby-game-panel")
        .getByRole("button", { name: "Hex Pong" })
        .tap();
      const consent = guestTab.getByTestId("lobby-game-consent");
      await expect(consent).toBeVisible({ timeout: 15_000 });
      await consent.getByRole("button", { name: "Accept" }).tap();
      for (const tab of [hostTab, guestTab]) {
        await expect(tab.locator("#lobby-game-canvas canvas")).toBeVisible({
          timeout: 20_000,
        });
        await expect(tab.locator('[data-pad-dir="up"]')).toBeInViewport();
      }
      // Past the countdown, the match runs and the pad moves the paddle.
      await hostTab.waitForTimeout(3500);
      const canvas = hostTab.locator("#lobby-game-canvas canvas");
      const before = await canvasPicture(canvas);
      await holdTouch(hostTab, hostTab.locator('[data-pad-dir="up"]'), 700);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await shot(hostTab, "hex-pong-host");
      await shot(guestTab, "hex-pong-guest");

      await section(hostTab, "call");
      const end = hostTab.getByTestId("p2p-console-end-session");
      await end.scrollIntoViewIfNeeded();
      await end.tap();
      await hostTab.getByTestId("p2p-confirm-dialog-confirm").tap();
      await expect(hostTab.getByTestId("p2p-left")).toBeVisible({
        timeout: 15_000,
      });
    } finally {
      await closeUsers([host, guest]);
    }
  });

  test("06 a group call on two phones", async ({ browser }) => {
    test.setTimeout(3 * 60_000);
    const room = channel("conf");
    const a = await person(browser, "mbga", { media: true });
    const b = await person(browser, "mbgb", { media: true });
    try {
      await join(a.chat, room);
      await join(b.chat, room);

      const callA = await enterThroughNewCard(a.page, a.ctx, "group-call-open");
      await expect(callA.getByTestId("group-call-prejoin")).toBeVisible({
        timeout: 20_000,
      });
      await shot(callA, "device-check");
      const joinA = callA.getByTestId("group-call-prejoin-join");
      await expect(joinA).toBeInViewport();
      await joinA.tap();
      await expect(callA.getByTestId("group-call-webrtc")).toBeVisible({
        timeout: 20_000,
      });

      const callB = await enterViaCard(b.page, b.ctx);
      await callB.getByTestId("group-call-prejoin-join").tap();
      await expect(callB.getByTestId("group-call-webrtc")).toBeVisible({
        timeout: 20_000,
      });
      const remote = '[data-group-call-video-tile][data-local="false"]';
      for (const call of [callA, callB])
        await expect(call.locator(remote)).toHaveCount(1, { timeout: 20_000 });
      await shot(callA, "grid-a");

      // B raises a hand: A sees it on B's picture.
      const hand = callB.getByTestId("group-call-hand-toggle");
      await hand.scrollIntoViewIfNeeded();
      await hand.tap();
      const seen = callA.locator(`${remote} [data-group-call-hand-badge]`);
      await expect(seen).toBeVisible({ timeout: 10_000 });
      await expect(seen).toBeInViewport();
      await shot(callA, "hand-on-a-tile");

      // A sends a heart.
      const reactions = callA.getByTestId("group-call-reactions-toggle");
      await reactions.scrollIntoViewIfNeeded();
      await reactions.tap();
      const heart = callA.getByTestId("group-call-reaction-heart");
      await expect(heart).toBeInViewport();
      await heart.tap();
      await shot(callB, "heart-seen");

      for (const call of [callA, callB]) await call.close();
    } finally {
      await closeUsers([a, b]);
    }
  });

  test("07 a Space with the pad on screen", async ({ browser }) => {
    test.setTimeout(3 * 60_000);
    const room = channel("space");
    const me = await person(browser, "mbsp");
    const pal = await person(browser, "mbfr", { desk: true });
    try {
      await join(me.chat, room);
      await pal.chat.sendMessage(`/join ${room}`);
      await pal.chat.expectTabSelected(room);

      const space = await enterThroughNewCard(me.page, me.ctx, "space-open");
      await expect(space.getByTestId("space-character-creator")).toBeVisible({
        timeout: 15_000,
      });
      await shot(space, "creator");
      await enterAs(space, "monk");
      await expect(space.getByTestId("channel-space-shell")).toBeVisible({
        timeout: 15_000,
      });
      await expect(space.getByTestId("space-loading")).toBeHidden({
        timeout: 20_000,
      });

      const right = space.locator('[data-pad-dir="right"]');
      await expect(right).toBeInViewport();
      const canvas = space
        .locator('[data-testid="channel-space-shell"] canvas')
        .first();
      const before = await canvasPicture(canvas);
      await holdTouch(space, right, 900);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await shot(space, "walked");

      const say = space.getByTestId("space-say-input");
      await say.tap();
      await setOnScreenKeyboard(space, ON_SCREEN_KEYBOARD);
      await say.fill("hello from my phone");
      await say.press("Enter");
      await setOnScreenKeyboard(space, 0);
      await expect(space.getByTestId("space-said")).toHaveText(
        `${me.nick}: hello from my phone`,
      );
      await pal.chat.expectMessageVisible("hello from my phone");
      await shot(space, "said");
      await space.close();
    } finally {
      await closeUsers([me, pal]);
    }
  });

  // Each DOOM-engine game's way from its title into a game of the player's
  // own, on the pad: Esc opens the main menu over the title's demo, Enter picks
  // New Game and whatever that game asks next. FreeDM starts on MAP01 itself.
  const PAD_GAMES = [
    {
      id: "doom_shareware",
      nick: "mbar",
      menu: ["Esc", "Enter", "Enter", "Enter"],
    },
    { id: "freedoom1", nick: "mbf1", menu: ["Esc", "Enter", "Enter", "Enter"] },
    { id: "freedoom2", nick: "mbf2", menu: ["Esc", "Enter", "Enter"] },
    { id: "freedm", nick: "mbfd", menu: [] },
    { id: "chex_quest", nick: "mbcq", menu: ["Esc", "Enter", "Enter"] },
    { id: "hacx", nick: "mbhx", menu: ["Esc", "Enter", "Enter"] },
    { id: "rekkr", nick: "mbrk", menu: ["Esc", "Enter", "Enter", "Enter"] },
  ];

  for (const game of PAD_GAMES) {
    test(`08 ${game.id} from the Start menu, played with its pad`, async () => {
      test.setTimeout(5 * 60_000);
      // Full Chromium, not the headless shell: the shell refuses the pointer
      // lock a phone's Chrome grants, which hid the pad going dead after the
      // first press.
      const phoneChrome = await chromium.launch({ channel: "chromium" });
      const me = await person(phoneChrome, game.nick);
      const { chat, page } = me;
      try {
        await chat.openStartPath([
          chat.startGamesSubmenuTrigger,
          page.getByTestId("start-menu-folder-arcade"),
          page.getByTestId("start-menu-folder-arcade-fps"),
        ]);
        const doomItem = page.getByTestId(`start-menu-item-game-${game.id}`);
        await expect(doomItem).toBeInViewport();
        await shot(page, "start-arcade-fps");
        await doomItem.tap();
        await expect(page.getByTestId("arcade-game-preview")).toBeVisible();
        await shot(page, `${game.id}-sheet`);

        const play = page.getByTestId(`solo-game-start-${game.id}`);
        await play.scrollIntoViewIfNeeded();
        await play.tap();
        const confirm = page.getByTestId("open-tab-confirm-open");
        await expect(confirm).toBeVisible();
        const [doom] = await Promise.all([
          me.ctx.waitForEvent("page"),
          confirm.tap(),
        ]);
        // Listening from the start: FreeDM's game begins on its own.
        const started = doom.waitForEvent("console", {
          predicate: (m) => m.text().includes("Delayed pointer lock requested"),
          timeout: 240_000,
        });
        await doom.waitForLoadState("domcontentloaded");
        expect(new URL(doom.url()).host).toBe("static.retrohexchat.app");

        // The pad, over the bottom of the screen, under the picture.
        const pad = doom.locator(".rhc-pad");
        await expect(pad).toBeVisible({ timeout: 30_000 });
        for (const label of ["Fire", "Use", "Enter", "Esc"]) {
          await expect(
            pad.locator(".rhc-btn", { hasText: new RegExp(`^${label}$`) }),
          ).toBeInViewport();
        }
        await expect(pad.locator(".rhc-dpad")).toBeInViewport();
        const canvas = doom.locator("#canvas");
        await expect(canvas).toBeVisible({ timeout: 150_000 });
        await expect(doom.getByText(/Downloading/)).toHaveCount(0, {
          timeout: 150_000,
        });
        // The engine ignores input while it sets up.
        await doom.waitForTimeout(4000);
        await shot(doom, `${game.id}-title`);

        // The pad's Esc opens the main menu over the title's demo (Enter alone
        // does not); its Enter picks New Game, the episode and the skill. The
        // engine says "Delayed pointer lock requested." when a game of the
        // player's starts — never for the demo, whose picture moves just the same.
        for (const label of game.menu) {
          await holdTouch(
            doom,
            pad.locator(".rhc-btn", { hasText: new RegExp(`^${label}$`) }),
            150,
          );
          await doom.waitForTimeout(500);
        }
        await started;
        await doom.waitForTimeout(1500);
        await shot(doom, `${game.id}-in-level`);

        // Walking forward with the d-pad changes the picture.
        const before = await canvasPicture(canvas);
        const dpad = pad.locator(".rhc-dpad");
        const box = (await dpad.boundingBox())!;
        const cdp = await doom.context().newCDPSession(doom);
        await cdp.send("Input.dispatchTouchEvent", {
          type: "touchStart",
          touchPoints: [
            { x: box.x + box.width / 2, y: box.y + box.height * 0.15, id: 1 },
          ],
        });
        await doom.waitForTimeout(1200);
        await cdp.send("Input.dispatchTouchEvent", {
          type: "touchEnd",
          touchPoints: [],
        });
        expect((await canvasPicture(canvas)).equals(before)).toBe(false);
        await holdTouch(
          doom,
          pad.locator(".rhc-btn", { hasText: /^Fire$/ }),
          250,
        );
        await shot(doom, `${game.id}-played`);
        // The engine asks for the pointer lock on the first key; a phone's
        // Chrome grants it, and the pad then lost every touch after the first.
        // The pad refuses the lock on a touch device.
        expect(
          await doom.evaluate(() => document.pointerLockElement),
        ).toBeNull();

        await doom.close();
        await page.bringToFront();
        await page.getByTestId("solo-session-end").tap();
        await expect(page.getByTestId("arcade-games-window")).toBeHidden();
      } finally {
        await closeUsers([me]);
        await phoneChrome.close();
      }
    });
  }

  test("08 LibreQuake from the Start menu, played with its pad", async () => {
    // FTEQW fetches LibreQuake's ~110 MB (gzipped) before it starts.
    test.setTimeout(15 * 60_000);
    const phoneChrome = await chromium.launch({ channel: "chromium" });
    const me = await person(phoneChrome, "mblq");
    const { chat, page } = me;
    try {
      await chat.openStartPath([
        chat.startGamesSubmenuTrigger,
        page.getByTestId("start-menu-folder-arcade"),
        page.getByTestId("start-menu-folder-arcade-fps"),
      ]);
      const item = page.getByTestId("start-menu-item-game-librequake");
      await expect(item).toBeInViewport();
      await item.tap();
      await expect(page.getByTestId("arcade-game-preview")).toBeVisible();
      await shot(page, "librequake-sheet");

      const play = page.getByTestId("solo-game-start-librequake");
      await play.scrollIntoViewIfNeeded();
      await play.tap();
      const confirm = page.getByTestId("open-tab-confirm-open");
      await expect(confirm).toBeVisible();
      const [game] = await Promise.all([
        me.ctx.waitForEvent("page"),
        confirm.tap(),
      ]);
      // LibreQuake's own paks in whole ("Quake Initialized" when one is cut
      // short), then a game of the player's own.
      const loaded = game.waitForEvent("console", {
        predicate: (m) => m.text().includes("LibreQuake Initialized"),
        timeout: 12 * 60_000,
      });
      const started = game.waitForEvent("console", {
        predicate: (m) => m.text().includes("joined the server"),
        timeout: 13 * 60_000,
      });
      await game.waitForLoadState("domcontentloaded");
      expect(new URL(game.url()).host).toBe("static.retrohexchat.app");

      const pad = game.locator(".rhc-pad");
      await expect(pad).toBeVisible({ timeout: 30_000 });
      for (const label of ["Fire", "Jump", "Enter", "Esc"]) {
        await expect(
          pad.locator(".rhc-btn", { hasText: new RegExp(`^${label}$`) }),
        ).toBeInViewport();
      }
      await expect(pad.locator(".rhc-dpad")).toBeInViewport();
      await loaded;
      const canvas = game.locator("#canvas");
      await expect(canvas).toBeVisible();
      await game.waitForTimeout(3000);
      await shot(game, "librequake-title");

      // The title opens on the main menu: the pad's Enter picks Solo, then
      // New Game.
      for (const label of ["Enter", "Enter"]) {
        await holdTouch(
          game,
          pad.locator(".rhc-btn", { hasText: new RegExp(`^${label}$`) }),
          150,
        );
        await game.waitForTimeout(500);
      }
      await started;
      await game.waitForTimeout(1500);
      await shot(game, "librequake-in-level");

      // Walking forward with the d-pad changes the picture.
      const before = await canvasPicture(canvas);
      const box = (await pad.locator(".rhc-dpad").boundingBox())!;
      const cdp = await game.context().newCDPSession(game);
      await cdp.send("Input.dispatchTouchEvent", {
        type: "touchStart",
        touchPoints: [
          { x: box.x + box.width / 2, y: box.y + box.height * 0.15, id: 1 },
        ],
      });
      await game.waitForTimeout(1200);
      await cdp.send("Input.dispatchTouchEvent", {
        type: "touchEnd",
        touchPoints: [],
      });
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await holdTouch(
        game,
        pad.locator(".rhc-btn", { hasText: /^Fire$/ }),
        250,
      );
      await shot(game, "librequake-played");
      expect(await game.evaluate(() => document.pointerLockElement)).toBeNull();

      await game.close();
      await page.bringToFront();
      await page.getByTestId("solo-session-end").tap();
      await expect(page.getByTestId("arcade-games-window")).toBeHidden();
    } finally {
      await closeUsers([me]);
      await phoneChrome.close();
    }
  });

  test("08b Wolfenstein 3D from the Start menu, played with its pad", async () => {
    test.setTimeout(6 * 60_000);
    const phoneChrome = await chromium.launch({ channel: "chromium" });
    const me = await person(phoneChrome, "mbwf");
    const { chat, page } = me;
    try {
      await chat.openStartPath([
        chat.startGamesSubmenuTrigger,
        page.getByTestId("start-menu-folder-arcade"),
        page.getByTestId("start-menu-folder-arcade-fps"),
      ]);
      const item = page.getByTestId("start-menu-item-game-wolfenstein_3d");
      await item.scrollIntoViewIfNeeded();
      await expect(item).toBeInViewport();
      await item.tap();
      await expect(page.getByTestId("arcade-game-preview")).toBeVisible();
      await shot(page, "wolfenstein-sheet");

      const play = page.getByTestId("solo-game-start-wolfenstein_3d");
      await play.scrollIntoViewIfNeeded();
      await play.tap();
      const confirm = page.getByTestId("open-tab-confirm-open");
      await expect(confirm).toBeVisible();
      const [game] = await Promise.all([
        me.ctx.waitForEvent("page"),
        confirm.tap(),
      ]);
      const loaded = game.waitForEvent("console", {
        predicate: (m) => m.text().includes("VSWAP.WL1"),
        timeout: 3 * 60_000,
      });
      const looping = game.waitForEvent("console", {
        predicate: (m) => m.text().includes("DemoLoop: Starting"),
        timeout: 3 * 60_000,
      });
      const started = game.waitForEvent("console", {
        predicate: (m) => m.text().includes("MAP01"),
        timeout: 4 * 60_000,
      });
      await game.waitForLoadState("domcontentloaded");
      expect(new URL(game.url()).host).toBe("static.retrohexchat.app");

      const pad = game.locator(".rhc-pad");
      await expect(pad).toBeVisible({ timeout: 30_000 });
      for (const label of ["Fire", "Open", "Esc", "Enter"]) {
        await expect(
          pad.locator(".rhc-btn", { hasText: new RegExp(`^${label}$`) }),
        ).toBeInViewport();
      }
      await expect(pad.locator(".rhc-dpad")).toBeInViewport();
      await loaded;
      await looping;
      const canvas = game.locator("#canvas");
      await expect(canvas).toBeVisible();
      // The PC-13 card, then the title: Esc on the card only skips it.
      await pastRatingCard(game);
      await shot(game, "wolfenstein-title");

      // The pad's Esc opens the menu; Enter picks New Game, the first
      // episode and the default skill.
      for (const label of ["Esc", "Enter", "Enter", "Enter"]) {
        await holdTouch(
          game,
          pad.locator(".rhc-btn", { hasText: new RegExp(`^${label}$`) }),
          150,
        );
        await game.waitForTimeout(600);
      }
      await started;
      await game.waitForTimeout(2500);
      await shot(game, "wolfenstein-in-level");

      // Walking forward with the d-pad changes the picture.
      const before = await canvasPicture(canvas);
      const box = (await pad.locator(".rhc-dpad").boundingBox())!;
      const cdp = await game.context().newCDPSession(game);
      await cdp.send("Input.dispatchTouchEvent", {
        type: "touchStart",
        touchPoints: [
          { x: box.x + box.width / 2, y: box.y + box.height * 0.15, id: 1 },
        ],
      });
      await game.waitForTimeout(1000);
      await cdp.send("Input.dispatchTouchEvent", {
        type: "touchEnd",
        touchPoints: [],
      });
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await holdTouch(
        game,
        pad.locator(".rhc-btn", { hasText: /^Fire$/ }),
        250,
      );
      await shot(game, "wolfenstein-played");
      expect(await game.evaluate(() => document.pointerLockElement)).toBeNull();

      await game.close();
      await page.bringToFront();
      await page.getByTestId("solo-session-end").tap();
      await expect(page.getByTestId("arcade-games-window")).toBeHidden();
    } finally {
      await closeUsers([me]);
      await phoneChrome.close();
    }
  });

  test("08c Quake from the Start menu, played with its pad", async () => {
    test.setTimeout(8 * 60_000);
    const phoneChrome = await chromium.launch({ channel: "chromium" });
    const me = await person(phoneChrome, "mbqk");
    const { chat, page } = me;
    try {
      await chat.openStartPath([
        chat.startGamesSubmenuTrigger,
        page.getByTestId("start-menu-folder-arcade"),
        page.getByTestId("start-menu-folder-arcade-fps"),
      ]);
      const item = page.getByTestId("start-menu-item-game-quake_shareware");
      await item.scrollIntoViewIfNeeded();
      await expect(item).toBeInViewport();
      await item.tap();
      await expect(page.getByTestId("arcade-game-preview")).toBeVisible();
      await shot(page, "quake-sheet");

      const play = page.getByTestId("solo-game-start-quake_shareware");
      await play.scrollIntoViewIfNeeded();
      await play.tap();
      const confirm = page.getByTestId("open-tab-confirm-open");
      await expect(confirm).toBeVisible();
      const [game] = await Promise.all([
        me.ctx.waitForEvent("page"),
        confirm.tap(),
      ]);
      const loaded = game.waitForEvent("console", {
        predicate: (m) => m.text().includes("pak0.pak (339 files)"),
        timeout: 5 * 60_000,
      });
      const started = game.waitForEvent("console", {
        predicate: (m) => m.text().includes("entered the game"),
        timeout: 6 * 60_000,
      });
      await game.waitForLoadState("domcontentloaded");
      expect(new URL(game.url()).host).toBe("static.retrohexchat.app");

      const pad = game.locator(".rhc-pad");
      await expect(pad).toBeVisible({ timeout: 30_000 });
      for (const label of ["Fire", "Jump", "Enter", "Esc"]) {
        await expect(
          pad.locator(".rhc-btn", { hasText: new RegExp(`^${label}$`) }),
        ).toBeInViewport();
      }
      await expect(pad.locator(".rhc-dpad")).toBeInViewport();
      await loaded;
      const canvas = game.locator("#canvas");
      await expect(canvas).toBeVisible();
      await game.waitForTimeout(4000);
      await shot(game, "quake-title");

      // The pad's Esc opens the main menu over the demo; Enter picks Single
      // Player, then New Game.
      for (const label of ["Esc", "Enter", "Enter", "Enter"]) {
        await holdTouch(
          game,
          pad.locator(".rhc-btn", { hasText: new RegExp(`^${label}$`) }),
          150,
        );
        await game.waitForTimeout(600);
      }
      await started;
      await game.waitForTimeout(2000);
      await shot(game, "quake-in-level");

      // Walking forward with the d-pad changes the picture.
      const before = await canvasPicture(canvas);
      const box = (await pad.locator(".rhc-dpad").boundingBox())!;
      const cdp = await game.context().newCDPSession(game);
      await cdp.send("Input.dispatchTouchEvent", {
        type: "touchStart",
        touchPoints: [
          { x: box.x + box.width / 2, y: box.y + box.height * 0.15, id: 1 },
        ],
      });
      await game.waitForTimeout(1000);
      await cdp.send("Input.dispatchTouchEvent", {
        type: "touchEnd",
        touchPoints: [],
      });
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await holdTouch(
        game,
        pad.locator(".rhc-btn", { hasText: /^Fire$/ }),
        250,
      );
      await shot(game, "quake-played");
      expect(await game.evaluate(() => document.pointerLockElement)).toBeNull();

      await game.close();
      await page.bringToFront();
      await page.getByTestId("solo-session-end").tap();
      await expect(page.getByTestId("arcade-games-window")).toBeHidden();
    } finally {
      await closeUsers([me]);
      await phoneChrome.close();
    }
  });

  test("08d the Quake II demo from the Start menu, played with its pad", async () => {
    test.setTimeout(8 * 60_000);
    const phoneChrome = await chromium.launch({ channel: "chromium" });
    const me = await person(phoneChrome, "mbq2");
    const { chat, page } = me;
    try {
      await chat.openStartPath([
        chat.startGamesSubmenuTrigger,
        page.getByTestId("start-menu-folder-arcade"),
        page.getByTestId("start-menu-folder-arcade-fps"),
      ]);
      const item = page.getByTestId("start-menu-item-game-quake2_shareware");
      await item.scrollIntoViewIfNeeded();
      await expect(item).toBeInViewport();
      await item.tap();
      await expect(page.getByTestId("arcade-game-preview")).toBeVisible();
      await shot(page, "quake2-sheet");

      const play = page.getByTestId("solo-game-start-quake2_shareware");
      await play.scrollIntoViewIfNeeded();
      await play.tap();
      const confirm = page.getByTestId("open-tab-confirm-open");
      await expect(confirm).toBeVisible();
      const [game] = await Promise.all([
        me.ctx.waitForEvent("page"),
        confirm.tap(),
      ]);
      const loaded = game.waitForEvent("console", {
        predicate: (m) => m.text().includes("pak0.pak' (1106 files)"),
        timeout: 5 * 60_000,
      });
      const started = game.waitForEvent("console", {
        predicate: (m) => m.text().includes("Changing map"),
        timeout: 6 * 60_000,
      });
      await game.waitForLoadState("domcontentloaded");
      expect(new URL(game.url()).host).toBe("static.retrohexchat.app");

      const pad = game.locator(".rhc-pad");
      await expect(pad).toBeVisible({ timeout: 30_000 });
      for (const label of ["Fire", "Jump", "Enter", "Esc"]) {
        await expect(
          pad.locator(".rhc-btn", { hasText: new RegExp(`^${label}$`) }),
        ).toBeInViewport();
      }
      await expect(pad.locator(".rhc-dpad")).toBeInViewport();
      await loaded;
      const canvas = game.locator("#canvas");
      await expect(canvas).toBeVisible();
      await game.waitForTimeout(4000);
      await shot(game, "quake2-title");

      // The pad's Esc opens the main menu over the demo; Enter picks Game,
      // then Easy.
      for (const label of ["Esc", "Enter", "Enter"]) {
        await holdTouch(
          game,
          pad.locator(".rhc-btn", { hasText: new RegExp(`^${label}$`) }),
          150,
        );
        await game.waitForTimeout(600);
      }
      await started;
      await game.waitForTimeout(2000);
      await shot(game, "quake2-in-level");

      // Walking forward with the d-pad changes the picture.
      const before = await canvasPicture(canvas);
      const box = (await pad.locator(".rhc-dpad").boundingBox())!;
      const cdp = await game.context().newCDPSession(game);
      await cdp.send("Input.dispatchTouchEvent", {
        type: "touchStart",
        touchPoints: [
          { x: box.x + box.width / 2, y: box.y + box.height * 0.15, id: 1 },
        ],
      });
      await game.waitForTimeout(1000);
      await cdp.send("Input.dispatchTouchEvent", {
        type: "touchEnd",
        touchPoints: [],
      });
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await holdTouch(
        game,
        pad.locator(".rhc-btn", { hasText: /^Fire$/ }),
        250,
      );
      await shot(game, "quake2-played");
      expect(await game.evaluate(() => document.pointerLockElement)).toBeNull();

      await game.close();
      await page.bringToFront();
      await page.getByTestId("solo-session-end").tap();
      await expect(page.getByTestId("arcade-games-window")).toBeHidden();
    } finally {
      await closeUsers([me]);
      await phoneChrome.close();
    }
  });

  test("08e Beneath a Steel Sky from the Start menu, played with taps", async () => {
    test.setTimeout(15 * 60_000);
    const phoneChrome = await chromium.launch({ channel: "chromium" });
    const me = await person(phoneChrome, "mbss");
    const { chat, page } = me;
    try {
      await chat.openStartPath([
        chat.startGamesSubmenuTrigger,
        page.getByTestId("start-menu-folder-arcade"),
        page.getByTestId("start-menu-folder-arcade-adventure"),
      ]);
      const item = page.getByTestId("start-menu-item-game-scummvm_bass");
      await item.scrollIntoViewIfNeeded();
      await expect(item).toBeInViewport();
      await item.tap();
      await expect(page.getByTestId("arcade-game-preview")).toBeVisible();
      await shot(page, "bass-sheet");

      const play = page.getByTestId("solo-game-start-scummvm_bass");
      await play.scrollIntoViewIfNeeded();
      await play.tap();
      const confirm = page.getByTestId("open-tab-confirm-open");
      await expect(confirm).toBeVisible();
      const [game] = await Promise.all([
        me.ctx.waitForEvent("page"),
        confirm.tap(),
      ]);
      const loaded = game.waitForEvent("console", {
        predicate: (m) => m.text().includes("Found BASS version"),
        timeout: 12 * 60_000,
      });
      await game.waitForLoadState("domcontentloaded");
      expect(new URL(game.url()).host).toBe("static.retrohexchat.app");

      const pad = game.locator(".rhc-pad");
      await expect(pad).toBeVisible({ timeout: 30_000 });
      const button = (label: string) =>
        pad.locator(".rhc-btn", { hasText: new RegExp(`^${label}$`) });
      for (const label of ["Esc", "No", "Menu", "Action", "Keys"]) {
        await expect(button(label)).toBeInViewport();
      }
      await loaded;
      const canvas = game.locator("#canvas");
      await expect(canvas).toBeVisible();
      await game.waitForTimeout(3000);

      // The pad's Esc skips the introduction into the first scene.
      await holdTouch(game, button("Esc"), 150);
      await game.waitForTimeout(12_000);
      await shot(game, "bass-gantry");

      // A tap on the gantry walks Foster there: a left click.
      const box = (await canvas.boundingBox())!;
      const tapAt = async (fx: number, fy: number) => {
        const cdp = await game.context().newCDPSession(game);
        const point = { x: box.x + box.width * fx, y: box.y + box.height * fy };
        await cdp.send("Input.dispatchTouchEvent", {
          type: "touchStart",
          touchPoints: [{ ...point, id: 1 }],
        });
        await game.waitForTimeout(120);
        await cdp.send("Input.dispatchTouchEvent", {
          type: "touchEnd",
          touchPoints: [],
        });
        await cdp.detach();
      };
      const before = await canvasPicture(canvas);
      await tapAt(0.3, 0.47);
      await game.waitForTimeout(3000);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);

      // Action arms a right click; the next tap on the picture spends it.
      await holdTouch(game, button("Action"), 120);
      await expect(button("Action")).toHaveAttribute("aria-pressed", "true");
      await tapAt(0.6, 0.3);
      await expect(button("Action")).toHaveAttribute("aria-pressed", "false");
      await game.waitForTimeout(1500);
      await shot(game, "bass-played");

      await game.close();
      await page.bringToFront();
      await page.getByTestId("solo-session-end").tap();
      await expect(page.getByTestId("arcade-games-window")).toBeHidden();
    } finally {
      await closeUsers([me]);
      await phoneChrome.close();
    }
  });

  test("08f Drascula from the Start menu, played with taps", async () => {
    test.setTimeout(15 * 60_000);
    const phoneChrome = await chromium.launch({ channel: "chromium" });
    const me = await person(phoneChrome, "mdra");
    const { chat, page } = me;
    try {
      await chat.openStartPath([
        chat.startGamesSubmenuTrigger,
        page.getByTestId("start-menu-folder-arcade"),
        page.getByTestId("start-menu-folder-arcade-adventure"),
      ]);
      const item = page.getByTestId("start-menu-item-game-scummvm_drascula");
      await item.scrollIntoViewIfNeeded();
      await expect(item).toBeInViewport();
      await item.tap();
      await expect(page.getByTestId("arcade-game-preview")).toBeVisible();
      await shot(page, "drascula-sheet");

      const play = page.getByTestId("solo-game-start-scummvm_drascula");
      await play.scrollIntoViewIfNeeded();
      await play.tap();
      const confirm = page.getByTestId("open-tab-confirm-open");
      await expect(confirm).toBeVisible();
      const [game] = await Promise.all([
        me.ctx.waitForEvent("page"),
        confirm.tap(),
      ]);
      const running = game.waitForEvent("console", {
        predicate: (m) => m.text().includes("Running Drascula"),
        timeout: 12 * 60_000,
      });
      await game.waitForLoadState("domcontentloaded");
      expect(new URL(game.url()).host).toBe("static.retrohexchat.app");

      const pad = game.locator(".rhc-pad");
      await expect(pad).toBeVisible({ timeout: 30_000 });
      const button = (label: string) =>
        pad.locator(".rhc-btn", { hasText: new RegExp(`^${label}$`) });
      for (const label of ["Esc", "No", "Menu", "Action", "Keys"]) {
        await expect(button(label)).toBeInViewport();
      }
      await running;
      const canvas = game.locator("#canvas");
      await expect(canvas).toBeVisible();
      await game.waitForTimeout(20_000);

      // The pad's Esc skips the introduction into the tavern.
      await holdTouch(game, button("Esc"), 150);
      await expect.poll(() => inTavern(game), { timeout: 15_000 }).toBe(true);
      await shot(game, "drascula-tavern");

      // Drascula reads a touch while it lasts: a tap is held a moment.
      const box = (await canvas.boundingBox())!;
      const tapAt = async (fx: number, fy: number) => {
        const cdp = await game.context().newCDPSession(game);
        const point = { x: box.x + box.width * fx, y: box.y + box.height * fy };
        await cdp.send("Input.dispatchTouchEvent", {
          type: "touchStart",
          touchPoints: [{ ...point, id: 1 }],
        });
        await game.waitForTimeout(250);
        await cdp.send("Input.dispatchTouchEvent", {
          type: "touchEnd",
          touchPoints: [],
        });
        await cdp.detach();
      };
      // Action, then a tap: a right click opens the verbs and the inventory;
      // the same again closes them, with no verb chosen.
      await holdTouch(game, button("Action"), 120);
      await expect(button("Action")).toHaveAttribute("aria-pressed", "true");
      await tapAt(0.5, 0.72);
      await expect(button("Action")).toHaveAttribute("aria-pressed", "false");
      await game.waitForTimeout(1500);
      await shot(game, "drascula-inventory");
      await holdTouch(game, button("Action"), 120);
      await tapAt(0.5, 0.72);
      await game.waitForTimeout(1500);
      // A tap on the floor walks John Hacker there.
      await tapAt(0.5, 0.72);
      await game.waitForTimeout(3500);
      await shot(game, "drascula-walked");

      // Esc in play asks to press it again to exit; the pad's No stays.
      const calm = await promptRed(game);
      await holdTouch(game, button("Esc"), 150);
      await game.waitForTimeout(1500);
      expect(await promptRed(game)).toBeGreaterThan(calm + 50);
      await shot(game, "drascula-quit-prompt");
      await holdTouch(game, button("No"), 150);
      await game.waitForTimeout(1500);
      expect(await promptRed(game)).toBeLessThan(calm + 50);
      await shot(game, "drascula-stayed");
      await holdTouch(game, button("Menu"), 150);
      await game.waitForTimeout(2500);
      await shot(game, "drascula-menu");
      // ScummVM's own menu takes taps too: Resume closes it.
      const inMenu = await canvasPicture(canvas);
      await tapAt(0.5, 0.736);
      await game.waitForTimeout(2000);
      expect((await canvasPicture(canvas)).equals(inMenu)).toBe(false);
      await shot(game, "drascula-resumed");

      await game.close();
      await page.bringToFront();
      await page.getByTestId("solo-session-end").tap();
      await expect(page.getByTestId("arcade-games-window")).toBeHidden();
    } finally {
      await closeUsers([me]);
      await phoneChrome.close();
    }
  });

  test("08g Dreamweb from the Start menu, played with taps and typed into with Keys", async () => {
    test.setTimeout(20 * 60_000);
    const phoneChrome = await chromium.launch({ channel: "chromium" });
    const me = await person(phoneChrome, "mdw");
    const { chat, page } = me;
    try {
      await chat.openStartPath([
        chat.startGamesSubmenuTrigger,
        page.getByTestId("start-menu-folder-arcade"),
        page.getByTestId("start-menu-folder-arcade-adventure"),
      ]);
      const item = page.getByTestId("start-menu-item-game-scummvm_dreamweb");
      await item.scrollIntoViewIfNeeded();
      await item.tap();
      await expect(page.getByTestId("arcade-game-preview")).toBeVisible();
      const play = page.getByTestId("solo-game-start-scummvm_dreamweb");
      await play.scrollIntoViewIfNeeded();
      await play.tap();
      const confirm = page.getByTestId("open-tab-confirm-open");
      const [game] = await Promise.all([
        me.ctx.waitForEvent("page"),
        confirm.tap(),
      ]);
      const running = game.waitForEvent("console", {
        predicate: (m) => m.text().includes("Running DreamWeb"),
        timeout: 15 * 60_000,
      });
      await game.waitForLoadState("domcontentloaded");
      const pad = game.locator(".rhc-pad");
      await expect(pad).toBeVisible({ timeout: 30_000 });
      const button = (label: string) =>
        pad.locator(".rhc-btn", { hasText: new RegExp(`^${label}$`) });
      for (const label of ["Esc", "No", "Menu", "Action", "Keys"]) {
        await expect(button(label)).toBeInViewport();
      }
      await running;
      const canvas = game.locator("#canvas");
      const pictureTap = async (fx: number, fy: number) => {
        const r = (await canvas.boundingBox())!;
        let w = r.width;
        let h = r.height;
        let x0 = r.x;
        let y0 = r.y;
        if (w / h > 4 / 3) {
          x0 += (w - (h * 4) / 3) / 2;
          w = (h * 4) / 3;
        } else {
          y0 += (h - (w * 3) / 4) / 2;
          h = (w * 3) / 4;
        }
        const cdp = await game.context().newCDPSession(game);
        const point = { x: x0 + w * fx, y: y0 + h * fy };
        await cdp.send("Input.dispatchTouchEvent", {
          type: "touchStart",
          touchPoints: [{ ...point, id: 1 }],
        });
        await game.waitForTimeout(200);
        await cdp.send("Input.dispatchTouchEvent", {
          type: "touchEnd",
          touchPoints: [],
        });
        await cdp.detach();
      };
      // The pad's Esc skips the introduction, a part at a time.
      await expect
        .poll(
          async () => {
            if (await inPlay(game)) return true;
            await holdTouch(game, button("Esc"), 150);
            await game.waitForTimeout(6000);
            return inPlay(game);
          },
          { timeout: 3 * 60_000, intervals: [0] },
        )
        .toBe(true);
      await shot(game, "dw-bedroom");
      // A tap on the jeans: the box at the bottom left names them.
      const before = await canvasPicture(canvas);
      await pictureTap(0.62, 0.75);
      await game.waitForTimeout(2500);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await shot(game, "dw-jeans");
      // The disk icon, Save, ScummVM's save list.
      await pictureTap(0.873, 0.164);
      await game.waitForTimeout(2000);
      await pictureTap(0.6875, 0.472);
      await game.waitForTimeout(2000);
      await pictureTap(0.323, 0.417);
      await game.waitForTimeout(2500);
      await shot(game, "dw-save");
      const tapPage = async (x: number, y: number) => {
        const cdp = await game.context().newCDPSession(game);
        await cdp.send("Input.dispatchTouchEvent", {
          type: "touchStart",
          touchPoints: [{ x, y, id: 1 }],
        });
        await game.waitForTimeout(200);
        await cdp.send("Input.dispatchTouchEvent", {
          type: "touchEnd",
          touchPoints: [],
        });
        await cdp.detach();
      };
      // Slot 1, then its name typed on the phone's own keyboard: Keys.
      await tapPage(30, 69);
      await game.waitForTimeout(1500);
      await holdTouch(game, button("Keys"), 120);
      await expect(button("Keys")).toHaveAttribute("aria-pressed", "true");
      await expect(game.locator(".rhc-typing")).toBeFocused();
      const unnamed = await canvasPicture(canvas);
      await game.keyboard.type("ryan");
      await game.waitForTimeout(1500);
      expect((await canvasPicture(canvas)).equals(unnamed)).toBe(false);
      await shot(game, "dw-typed");

      await game.close();
      await page.bringToFront();
      await page.getByTestId("solo-session-end").tap();
      await expect(page.getByTestId("arcade-games-window")).toBeHidden();
    } finally {
      await closeUsers([me]);
      await phoneChrome.close();
    }
  });

  test("08h Flight of the Amazon Queen from the Start menu, played with taps", async () => {
    test.setTimeout(20 * 60_000);
    const phoneChrome = await chromium.launch({ channel: "chromium" });
    const me = await person(phoneChrome, "mfq");
    const { chat, page } = me;
    try {
      await chat.openStartPath([
        chat.startGamesSubmenuTrigger,
        page.getByTestId("start-menu-folder-arcade"),
        page.getByTestId("start-menu-folder-arcade-adventure"),
      ]);
      const item = page.getByTestId("start-menu-item-game-scummvm_fotaq");
      await item.scrollIntoViewIfNeeded();
      await item.tap();
      await expect(page.getByTestId("arcade-game-preview")).toBeVisible();
      await shot(page, "fotaq-sheet");
      const play = page.getByTestId("solo-game-start-scummvm_fotaq");
      await play.scrollIntoViewIfNeeded();
      await play.tap();
      const confirm = page.getByTestId("open-tab-confirm-open");
      const [game] = await Promise.all([
        me.ctx.waitForEvent("page"),
        confirm.tap(),
      ]);
      const running = game.waitForEvent("console", {
        predicate: (m) =>
          m.text().includes("Running Flight of the Amazon Queen"),
        timeout: 15 * 60_000,
      });
      await game.waitForLoadState("domcontentloaded");
      expect(new URL(game.url()).host).toBe("static.retrohexchat.app");
      const pad = game.locator(".rhc-pad");
      await expect(pad).toBeVisible({ timeout: 30_000 });
      const button = (label: string) =>
        pad.locator(".rhc-btn", { hasText: new RegExp(`^${label}$`) });
      for (const label of ["Esc", "No", "Menu", "Action", "Keys"]) {
        await expect(button(label)).toBeInViewport();
      }
      await running;
      const canvas = game.locator("#canvas");
      // The pad's Esc skips the introduction, a scene at a time.
      await expect
        .poll(
          async () => {
            if (await fotaqInPlay(game)) return true;
            await holdTouch(game, button("Esc"), 150);
            await game.waitForTimeout(4000);
            return fotaqInPlay(game);
          },
          { timeout: 3 * 60_000, intervals: [0] },
        )
        .toBe(true);
      await shot(game, "fotaq-room");
      const pictureTap = async (fx: number, fy: number) => {
        const r = await pictureBox(game);
        const cdp = await game.context().newCDPSession(game);
        const point = { x: r.x + r.width * fx, y: r.y + r.height * fy };
        await cdp.send("Input.dispatchTouchEvent", {
          type: "touchStart",
          touchPoints: [{ ...point, id: 1 }],
        });
        await game.waitForTimeout(200);
        await cdp.send("Input.dispatchTouchEvent", {
          type: "touchEnd",
          touchPoints: [],
        });
        await cdp.detach();
      };
      // A tap walks Joe; Look at, from the panel, then the chest.
      let before = await canvasPicture(canvas);
      await pictureTap(0.7, 0.72);
      await game.waitForTimeout(3000);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await shot(game, "fotaq-walked");
      await pictureTap(0.31, 0.93);
      await game.waitForTimeout(800);
      before = await canvasPicture(canvas);
      await pictureTap(0.55, 0.5);
      await game.waitForTimeout(3000);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await shot(game, "fotaq-look-at-chest");

      await game.close();
      await page.bringToFront();
      await page.getByTestId("solo-session-end").tap();
      await expect(page.getByTestId("arcade-games-window")).toBeHidden();
    } finally {
      await closeUsers([me]);
      await phoneChrome.close();
    }
  });

  test("08i Lure of the Temptress from the Start menu, played with taps", async () => {
    test.setTimeout(20 * 60_000);
    const phoneChrome = await chromium.launch({ channel: "chromium" });
    const me = await person(phoneChrome, "mlu");
    const { chat, page } = me;
    try {
      await chat.openStartPath([
        chat.startGamesSubmenuTrigger,
        page.getByTestId("start-menu-folder-arcade"),
        page.getByTestId("start-menu-folder-arcade-adventure"),
      ]);
      const item = page.getByTestId("start-menu-item-game-scummvm_lure");
      await item.scrollIntoViewIfNeeded();
      await item.tap();
      await expect(page.getByTestId("arcade-game-preview")).toBeVisible();
      await shot(page, "lure-sheet");
      const play = page.getByTestId("solo-game-start-scummvm_lure");
      await play.scrollIntoViewIfNeeded();
      await play.tap();
      const confirm = page.getByTestId("open-tab-confirm-open");
      const [game] = await Promise.all([
        me.ctx.waitForEvent("page"),
        confirm.tap(),
      ]);
      const running = game.waitForEvent("console", {
        predicate: (m) => m.text().includes("Running Lure of the Temptress"),
        timeout: 15 * 60_000,
      });
      await game.waitForLoadState("domcontentloaded");
      expect(new URL(game.url()).host).toBe("static.retrohexchat.app");
      const pad = game.locator(".rhc-pad");
      await expect(pad).toBeVisible({ timeout: 30_000 });
      const button = (label: string) =>
        pad.locator(".rhc-btn", { hasText: new RegExp(`^${label}$`) });
      for (const label of ["▲", "▼", "Esc", "No", "Menu", "Action", "Keys"]) {
        await expect(button(label)).toBeInViewport();
      }
      await running;
      const canvas = game.locator("#canvas");
      // The pad's Esc skips the introduction (one in a fade is lost); one
      // that reaches the cell asks to quit, and No stays.
      await expect
        .poll(
          async () => {
            if (await inCell(game)) return true;
            await holdTouch(game, button("Esc"), 150);
            await game.waitForTimeout(3000);
            await holdTouch(game, button("No"), 150);
            await game.waitForTimeout(1000);
            return inCell(game);
          },
          { timeout: 3 * 60_000, intervals: [0] },
        )
        .toBe(true);
      await shot(game, "lure-cell");
      const pictureTap = async (fx: number, fy: number) => {
        const r = await pictureBox(game);
        const cdp = await game.context().newCDPSession(game);
        const point = { x: r.x + r.width * fx, y: r.y + r.height * fy };
        await cdp.send("Input.dispatchTouchEvent", {
          type: "touchStart",
          touchPoints: [{ ...point, id: 1 }],
        });
        await game.waitForTimeout(200);
        await cdp.send("Input.dispatchTouchEvent", {
          type: "touchEnd",
          touchPoints: [],
        });
        await cdp.detach();
      };
      // Action, then a tap on the floor: Look and Status. ▼ lights Status,
      // a tap picks it.
      await holdTouch(game, button("Action"), 150);
      await pictureTap(0.5, 0.85);
      await expect.poll(() => actionsOpen(game)).toBe(true);
      await shot(game, "lure-actions");
      await holdTouch(game, button("▼"), 150);
      await game.waitForTimeout(600);
      let before = await canvasPicture(canvas);
      await pictureTap(0.5, 0.5);
      await expect.poll(() => actionsOpen(game)).toBe(false);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await shot(game, "lure-status");
      await pictureTap(0.5, 0.5);
      await game.waitForTimeout(800);
      // A tap walks Diermot to the torch.
      before = await canvasPicture(canvas);
      await pictureTap(0.62, 0.8);
      await game.waitForTimeout(3000);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await shot(game, "lure-walked");
      // The pad's Esc asks whether to quit; No stays.
      before = await canvasPicture(canvas);
      await holdTouch(game, button("Esc"), 150);
      await game.waitForTimeout(1200);
      expect((await canvasPicture(canvas)).equals(before)).toBe(false);
      await shot(game, "lure-quit-prompt");
      await holdTouch(game, button("No"), 150);
      await game.waitForTimeout(1200);
      expect(await inCell(game)).toBe(true);

      await game.close();
      await page.bringToFront();
      await page.getByTestId("solo-session-end").tap();
      await expect(page.getByTestId("arcade-games-window")).toBeHidden();
    } finally {
      await closeUsers([me]);
      await phoneChrome.close();
    }
  });

  test("08j Soltys from the Start menu, played with taps", async () => {
    test.setTimeout(20 * 60_000);
    const phoneChrome = await chromium.launch({ channel: "chromium" });
    const me = await person(phoneChrome, "msl");
    const { chat, page } = me;
    try {
      await chat.openStartPath([
        chat.startGamesSubmenuTrigger,
        page.getByTestId("start-menu-folder-arcade"),
        page.getByTestId("start-menu-folder-arcade-adventure"),
      ]);
      const item = page.getByTestId("start-menu-item-game-scummvm_soltys");
      await item.scrollIntoViewIfNeeded();
      await item.tap();
      await expect(page.getByTestId("arcade-game-preview")).toBeVisible();
      await shot(page, "soltys-sheet");
      const play = page.getByTestId("solo-game-start-scummvm_soltys");
      await play.scrollIntoViewIfNeeded();
      await play.tap();
      const confirm = page.getByTestId("open-tab-confirm-open");
      const [game] = await Promise.all([
        me.ctx.waitForEvent("page"),
        confirm.tap(),
      ]);
      const running = game.waitForEvent("console", {
        predicate: (m) => m.text().includes("Running Sołtys"),
        timeout: 15 * 60_000,
      });
      await game.waitForLoadState("domcontentloaded");
      expect(new URL(game.url()).host).toBe("static.retrohexchat.app");
      const pad = game.locator(".rhc-pad");
      await expect(pad).toBeVisible({ timeout: 30_000 });
      const button = (label: string) =>
        pad.locator(".rhc-btn", { hasText: new RegExp(`^${label}$`) });
      for (const label of ["Esc", "No", "Menu", "Action", "Keys"]) {
        await expect(button(label)).toBeInViewport();
      }
      await expect(button("▲")).toHaveCount(0);
      await running;
      const canvas = game.locator("#canvas");
      // The pad's Esc skips the opening credits into the yard.
      await expect
        .poll(
          async () => {
            if (await soltysInPlay(game)) return true;
            await holdTouch(game, button("Esc"), 150);
            await game.waitForTimeout(3000);
            return soltysInPlay(game);
          },
          { timeout: 3 * 60_000, intervals: [0] },
        )
        .toBe(true);
      // A voice from the house sends the chief off before he takes orders.
      await game.waitForTimeout(7000);
      await shot(game, "soltys-yard");
      const pictureTap = async (fx: number, fy: number) => {
        const r = await pictureBox(game);
        const cdp = await game.context().newCDPSession(game);
        const point = { x: r.x + r.width * fx, y: r.y + r.height * fy };
        await cdp.send("Input.dispatchTouchEvent", {
          type: "touchStart",
          touchPoints: [{ ...point, id: 1 }],
        });
        await game.waitForTimeout(200);
        await cdp.send("Input.dispatchTouchEvent", {
          type: "touchEnd",
          touchPoints: [],
        });
        await cdp.detach();
      };
      // A tap on the shed's door walks the chief to it, once the voice from
      // the house has had its say (the pad's Esc closes the line).
      expect(await chiefAtStart(game)).toBe(true);
      await expect
        .poll(
          async () => {
            await holdTouch(game, button("Esc"), 150);
            await game.waitForTimeout(1000);
            await pictureTap(0.36, 0.4);
            await game.waitForTimeout(3000);
            return chiefAtStart(game);
          },
          { timeout: 60_000, intervals: [0] },
        )
        .toBe(false);
      await shot(game, "soltys-walked");
      // Action, then a tap on it, opens it.
      await holdTouch(game, button("Action"), 150);
      await pictureTap(0.36, 0.4);
      await expect.poll(() => shedOpen(game), { timeout: 10_000 }).toBe(true);
      await shot(game, "soltys-shed-open");

      await game.close();
      await page.bringToFront();
      await page.getByTestId("solo-session-end").tap();
      await expect(page.getByTestId("arcade-games-window")).toBeHidden();
    } finally {
      await closeUsers([me]);
      await phoneChrome.close();
    }
  });

  test("09 the small things", async ({ browser }) => {
    test.setTimeout(3 * 60_000);
    const room = channel("small");
    const me = await person(browser, "mbsm");
    const pal = await person(browser, "mbpl", { desk: true });
    const friend = await person(browser, "mbfn", { desk: true });
    const { chat, page } = me;
    const users = [me, pal];
    try {
      // The friend is registered, and offline.
      await friend.ctx.close();
      await join(chat, room);
      await pal.chat.sendMessage(`/join ${room}`);
      await pal.chat.expectTabSelected(room);
      const link = e2eURL("/games");
      await pal.chat.sendMessage(`and every game we have: ${link}`);
      await pal.chat.sendMessage("IRQ 5 is the one you want");
      // A few more lines, paced like a person: a burst would be ignored as
      // flooding.
      for (let i = 1; i <= 3; i++) {
        await pal.page.waitForTimeout(800);
        await pal.chat.sendMessage(`still here, line ${i}`);
      }

      // A link preview under the line.
      const card = chat.messageRowByText(link).locator(".chat-link-card");
      await expect(card).toBeVisible({ timeout: 30_000 });
      await card.scrollIntoViewIfNeeded();
      await expect(card).toBeInViewport({ ratio: 1 });
      await expect(chat.messageList).not.toContainText("auto-ignored");
      await shot(page, "link-preview");

      // The URL Catcher holds it.
      await tapMenuAction(page, "toggle_url_catcher");
      await expect(chat.urlCatcherDialog).toBeVisible();
      await expect(chat.urlCatcherRowByUrl(link)).toBeVisible();
      await shot(page, "url-catcher");
      await closeWindow(chat.urlCatcherDialog);

      // The Notify list sees the friend come online.
      await send(chat, `/notify add ${friend.nick}`);
      await chat.openNotifyListFromMenu();
      await expect(chat.notifyListRow(friend.nick)).toBeVisible();
      const back = await browser.newContext({});
      const backPage = await back.newPage();
      await new ConnectPage(backPage).open();
      await new ConnectPage(backPage).signIn(friend.nick, PASSWORD);
      await new ChatPage(backPage).waitUntilConnected();
      await expect(chat.notifyListRow(friend.nick)).toContainText("Online", {
        timeout: 30_000,
      });
      await shot(page, "notify-online");
      await back.close();
      await closeWindow(chat.notifyListDialog);

      // Find, with the keyboard up: the match stays in view above it.
      await chat.openSearchFromMobileMenu();
      await chat.searchBarInput.tap();
      await setOnScreenKeyboard(page, ON_SCREEN_KEYBOARD);
      await chat.searchBarInput.fill("IRQ");
      const match = page.locator("mark.search-highlight-active");
      await expect(match).toHaveCount(1);
      await expect
        .poll(async () => {
          const m = (await match.boundingBox())!;
          return m.y + m.height <= PHONE.height - ON_SCREEN_KEYBOARD;
        })
        .toBe(true);
      await shot(page, "find-keyboard-up");
      await setOnScreenKeyboard(page, 0);
      await closeWindow(chat.searchBar);

      // Help for everything.
      await tapMenuAction(page, "help_topics");
      await expect(page).toHaveURL(/\/chat\/help/);
      await expect(chat.helpContentPane).toBeVisible();
      await shot(page, "help");
    } finally {
      await closeUsers(users);
    }
  });

  test("10 open source, from Start ▸ Help", async ({ browser }) => {
    const me = await person(browser, "mbos");
    const { chat, page } = me;
    try {
      await chat.openStartGroup(chat.helpSubmenuTrigger, chat.startAboutItem);
      const github = page.getByTestId("start-menu-item-github");
      const license = page.getByTestId("start-menu-item-license");
      await expect(github).toBeInViewport();
      await expect(license).toBeInViewport();
      await expect(license).toContainText("MIT");
      await shot(page, "start-help");

      await chat.startAboutItem.tap();
      await expect(chat.aboutDialog).toBeVisible();
      await shot(page, "about");
      await chat.aboutOkButton.tap();
      await expect(chat.aboutDialog).toBeHidden();
    } finally {
      await closeUsers([me]);
    }
  });
});
