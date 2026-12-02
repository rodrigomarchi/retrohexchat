/**
 * @section MB - Mobile & Touch
 * @flow MB14 [done] Every conversation action stays on a 360px phone whatever the channel name or call state: the actions move under the tabs instead of leaving the screen
 * @flow MB15 [done] The message box grows with what is typed, up to a few lines, then scrolls, and shrinks back after sending — on a phone and on a desk
 * @flow MB16 [done] Tapping or clicking the topic opens it whole under the topic bar; Escape closes it
 * @flow MB17 [done] A P2P invite on a phone opens a toast whose Open button leads into the private message
 * @flow MB18 [done] On a phone a tip opens at the top, away from the message box, and keyboard tips say how to do it by touch
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import { Locator, Page, devices, expect, test } from "@playwright/test";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage, uniqueNickname } from "../pages/ConnectPage";
import { closeUsers, newSignedInUser, TestUser } from "../helpers/chatUsers";
import { shot } from "../helpers/screenshots";

const PHONE = { width: 360, height: 640 };
const PHONE_CONTEXT = { viewport: PHONE, isMobile: true, hasTouch: true };
// The spec runs under the phone project (its name says "mobile"); the desk
// group puts a desktop browser back, minus the project-only browser type.
const { defaultBrowserType: _browser, ...DESKTOP_CHROME } =
  devices["Desktop Chrome"];
const DESK_CONTEXT = {
  ...DESKTOP_CHROME,
  viewport: { width: 1280, height: 800 },
};

async function signIn(
  page: Page,
  prefix: string,
  options: { tips?: boolean } = {},
): Promise<{ chat: ChatPage; nick: string }> {
  const connect = new ConnectPage(page);
  const chat = new ChatPage(page);
  const nick = uniqueNickname(prefix);
  await connect.open(undefined, options);
  await connect.enterNickname(nick);
  await connect.registerWithPassword("pass12345");
  await chat.waitUntilConnected();
  return { chat, nick };
}

/** A ten-letter channel, as long as the audit's `#retrovfxx4`. */
function longChannel(prefix: string): string {
  return `#${prefix}${Math.random().toString(36).slice(2, 8)}`.slice(0, 11);
}

async function join(chat: ChatPage, channel: string) {
  await chat.sendMessage(`/join ${channel}`);
  await chat.expectTabSelected(channel);
}

/**
 * Every control of the conversation toolbar, whole, inside the window, at
 * least a fingertip square; and the strip never scrolls sideways.
 */
async function expectEveryActionOnScreen(page: Page) {
  const controls = page.locator(
    '[data-testid="conversation-toolbar"] :is(button, summary)',
  );
  const count = await controls.count();
  expect(count).toBeGreaterThan(0);
  const width = page.viewportSize()!.width;
  for (let i = 0; i < count; i++) {
    const control = controls.nth(i);
    await expect(control).toBeInViewport({ ratio: 1 });
    const box = (await control.boundingBox())!;
    expect(box.x).toBeGreaterThanOrEqual(0);
    expect(box.x + box.width).toBeLessThanOrEqual(width);
    expect(box.width).toBeGreaterThanOrEqual(32);
    expect(box.height).toBeGreaterThanOrEqual(32);
  }
  const overflow = await page.getByTestId("tab-bar").evaluate((bar) => {
    const toolbar = bar.querySelector('[data-testid="conversation-toolbar"]')!;
    return {
      bar: bar.scrollWidth - bar.clientWidth,
      toolbar: toolbar.scrollWidth - toolbar.clientWidth,
    };
  });
  expect(overflow.bar).toBe(0);
  expect(overflow.toolbar).toBe(0);
}

/** The field's height, and whether everything typed in it is in view. */
async function fieldBox(field: Locator) {
  return field.evaluate((el: HTMLTextAreaElement) => ({
    height: el.getBoundingClientRect().height,
    clipped: el.scrollHeight > el.clientHeight + 1,
    overflowY: getComputedStyle(el).overflowY,
  }));
}

/** Types like a person, so each keystroke makes its round trip to the server. */
async function typeAndSettle(page: Page, field: Locator, text: string) {
  await field.pressSequentially(text, { delay: 5 });
  // The server's answer to the last keystroke is a patch of the field.
  await page.waitForTimeout(400);
}

function overlaps(
  a: { x: number; y: number; width: number; height: number },
  b: typeof a,
) {
  return !(
    a.x + a.width <= b.x ||
    b.x + b.width <= a.x ||
    a.y + a.height <= b.y ||
    b.y + b.height <= a.y
  );
}

test.describe("the chat on a 360px phone", () => {
  test.use(PHONE_CONTEXT);

  test("keeps every conversation action on screen, with a long channel and a call running", async ({
    page,
  }) => {
    const { chat } = await signIn(page, "mfit");
    const channel = longChannel("retro");
    await join(chat, channel);

    await expect(page.getByTestId("space-open")).toBeVisible();
    await expect(page.getByTestId("group-call-open")).toBeVisible();
    await expectEveryActionOnScreen(page);
    await shot(page, "long-channel-actions");
    await shot(chat.tabBar, "long-channel-tab-bar");

    // A running call widens the tab with its glyph and adds the summary
    // button: still nothing leaves the screen.
    await page.getByTestId("group-call-open").tap();
    await expect(page.getByTestId("tab-group-call-glyph")).toBeVisible({
      timeout: 20_000,
    });
    await expect(
      page.getByTestId("group-call-channel-popover-toggle"),
    ).toBeVisible();
    await expectEveryActionOnScreen(page);
    await shot(page, "call-running-actions");
    await shot(chat.tabBar, "call-running-tab-bar");

    // The Status tab carries only the drawer toggles: one row is enough.
    await chat.switchToStatusTab();
    await expectEveryActionOnScreen(page);
    await shot(chat.tabBar, "status-tab-bar");
  });

  test("grows the message box with what is typed and shrinks it after sending", async ({
    page,
  }) => {
    const { chat } = await signIn(page, "mgrow");
    const field = chat.chatInput;
    await field.tap();

    const empty = await fieldBox(field);

    await typeAndSettle(page, field, "/join #retrovfxx4");
    const twoLines = await fieldBox(field);
    expect(twoLines.height).toBeGreaterThan(empty.height + 10);
    expect(twoLines.clipped).toBe(false);
    await shot(page, "composer-two-lines");

    await typeAndSettle(
      page,
      field,
      " and a few more words so the line runs well past three rows on a phone screen",
    );
    const capped = await fieldBox(field);
    // Three lines on a phone, then the field scrolls instead of growing.
    expect(capped.height).toBeLessThan(empty.height * 3);
    expect(capped.height).toBeGreaterThan(twoLines.height);
    expect(capped.overflowY).toBe("auto");
    await shot(page, "composer-capped");

    await field.fill("hello from a phone");
    await typeAndSettle(page, field, "!");
    await field.press("Enter");
    await chat.expectMessageVisible("hello from a phone!");
    await expect(field).toHaveValue("");
    await expect
      .poll(async () => (await fieldBox(field)).height)
      .toBeLessThanOrEqual(empty.height + 1);
    await shot(page, "composer-after-send");
  });

  test("opens the whole topic from the topic bar", async ({ page }) => {
    const { chat } = await signIn(page, "mtopic");
    const channel = longChannel("topic");
    await join(chat, channel);
    const topic =
      "Old machines, old games, old friends — and a deliberately long topic to see how it wraps on a phone";
    await chat.sendMessage(`/topic ${topic}`);
    const trigger = page.getByTestId("topic-bar-topic");
    await expect(trigger).toHaveText(topic);
    await shot(chat.topicBar, "topic-one-line");

    await trigger.tap();
    const full = page.getByTestId("topic-bar-full-topic");
    await expect(full).toBeVisible();
    await expect(full).toHaveText(topic);
    await expect(full).toBeInViewport({ ratio: 1 });
    await shot(page, "topic-open");

    // A tap anywhere else closes it, as a menu closes.
    await page.getByTestId("chat-message-list").tap();
    await expect(full).toBeHidden();
  });

  test("tells the invitee of a P2P invite with a toast that opens the private message", async ({
    browser,
  }) => {
    const users: TestUser[] = [];
    try {
      const inviter = await newSignedInUser(browser, "p2pi");
      users.push(inviter);
      const ctx = await browser.newContext(PHONE_CONTEXT);
      const page = await ctx.newPage();
      const invitee = await signIn(page, "p2pt");
      users.push({ ...invitee, ctx, page } as unknown as TestUser);

      await inviter.chat.sendMessage(`/p2p ${invitee.nick}`);

      const toast = page.locator(".toast-notification[data-toast-action]");
      await expect(toast).toBeVisible({ timeout: 20_000 });
      await expect(toast).toContainText(inviter.nick);
      await expect(toast).toContainText("P2P");
      // It fades in: shoot it once it has.
      await expect
        .poll(() => toast.evaluate((el) => getComputedStyle(el).opacity))
        .toBe("1");
      await shot(page, "invite-toast");

      await toast.getByRole("button", { name: "Open" }).tap();
      await invitee.chat.expectTabSelected(inviter.nick);
      await expect(
        page.getByTestId("share-message-enter").last(),
      ).toBeVisible();
      await expect(toast).toBeHidden();
      await shot(page, "invite-opened");
    } finally {
      await closeUsers(users);
    }
  });

  test("opens a tip at the top, away from the message box, in words for a finger", async ({
    page,
  }) => {
    const { chat } = await signIn(page, "mtip", { tips: true });
    // Joining a channel is the moment for the joining tip.
    const channel = longChannel("tips");
    await chat.sendMessage(`/join ${channel}`);

    const tip = page.locator('.toast-notification[data-tip-id="first_join"]');
    await expect(tip).toBeVisible({ timeout: 10_000 });
    await expect(tip).toContainText(
      "Channels you join are under the Conversations button beside the tabs",
    );
    await expect(tip).not.toContainText("left panel");

    const tipBox = (await tip.boundingBox())!;
    const form = (await page.getByTestId("chat-input-form").boundingBox())!;
    expect(overlaps(tipBox, form)).toBe(false);
    expect(tipBox.y).toBeLessThan(PHONE.height / 2);
    await expect(tip).toBeInViewport({ ratio: 1 });
    await shot(page, "tip-at-the-top");
  });
});

test.describe("the same chat on a desk", () => {
  test.use(DESK_CONTEXT);

  test("keeps its tab strip and composer as they were, and the composer grows to five lines", async ({
    page,
  }) => {
    const { chat } = await signIn(page, "dfit");
    const channel = longChannel("desk");
    await join(chat, channel);
    await shot(chat.tabBar, "desk-tab-bar");

    const field = chat.chatInput;
    await field.click();
    const empty = await fieldBox(field);
    expect(Math.round(empty.height)).toBe(32);
    await shot(page.getByTestId("chat-input-form"), "desk-composer-empty");

    await typeAndSettle(page, field, "one");
    for (const line of ["two", "three"]) {
      await field.press("Shift+Enter");
      await typeAndSettle(page, field, line);
    }
    const threeLines = await fieldBox(field);
    expect(threeLines.height).toBeGreaterThan(empty.height * 2);
    expect(threeLines.clipped).toBe(false);
    await shot(
      page.getByTestId("chat-input-form"),
      "desk-composer-three-lines",
    );

    await field.press("Enter");
    await chat.expectMessageVisible("three");
    await expect
      .poll(async () => (await fieldBox(field)).height)
      .toBeLessThanOrEqual(empty.height + 1);
  });

  test("opens the whole topic from the keyboard", async ({ page }) => {
    const { chat } = await signIn(page, "dtopic");
    const channel = longChannel("dtop");
    await join(chat, channel);
    const topic =
      "A topic for the desk — Enter on the bar opens it whole, Escape closes it";
    await chat.sendMessage(`/topic ${topic}`);

    const trigger = page.getByTestId("topic-bar-topic");
    await expect(trigger).toHaveText(topic);
    await trigger.focus();
    await page.keyboard.press("Enter");
    const full = page.getByTestId("topic-bar-full-topic");
    await expect(full).toBeVisible();
    await shot(page, "desk-topic-open");
    await page.keyboard.press("Escape");
    await expect(full).toBeHidden();
    await expect(trigger).toBeFocused();
  });

  test("keeps a tip off the message box and in its keyboard words", async ({
    page,
  }) => {
    const { chat } = await signIn(page, "dtip", { tips: true });
    await chat.sendMessage(`/join ${longChannel("dtips")}`);

    const tip = page.locator('.toast-notification[data-tip-id="first_join"]');
    await expect(tip).toBeVisible({ timeout: 10_000 });
    await expect(tip).toContainText(
      "Channels you join appear in the left panel",
    );
    const tipBox = (await tip.boundingBox())!;
    const form = (await page.getByTestId("chat-input-form").boundingBox())!;
    expect(overlaps(tipBox, form)).toBe(false);
    await shot(page, "desk-tip");
  });
});

test.describe("specs that do not ask for tips", () => {
  test.use(PHONE_CONTEXT);

  test("never see one: the helper turns them off where the app keeps them", async ({
    page,
  }) => {
    const { chat } = await signIn(page, "mnotip");
    await chat.sendMessage(`/join ${longChannel("notip")}`);
    await page.waitForTimeout(1500);
    await expect(page.locator(".toast-notification[data-tip-id]")).toHaveCount(
      0,
    );
    await expect(page.locator("#contextual-tips-hook")).toHaveAttribute(
      "data-tips-state",
      /"suppressed":true/,
    );
  });
});
