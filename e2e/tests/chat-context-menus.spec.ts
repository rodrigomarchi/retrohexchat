/**
 * @section O - Chat UI Micro-Journeys
 * @flow O12 [done] Nicklist context menu query/whois/ignore/op/voice actions (features P1)
 * @flow O13 [done] Conversation context menu mark-read, mute, copy, leave/settings (features P2)
 * @flow O40 [done] Typed and clicked give one result: nick double-click opens the PM, a #channel in a message joins it, menu Kick says what /kick says
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import { Browser, BrowserContext, Page, test, expect } from "@playwright/test";
import { ConnectPage, uniqueNickname } from "../pages/ConnectPage";
import { ChatPage } from "../pages/ChatPage";
import { e2eOrigin } from "../helpers/env";

type TestUser = {
  chat: ChatPage;
  ctx: BrowserContext;
  nick: string;
};

function uniqueChannel(prefix = "ctxmenu"): string {
  return `#${prefix}${Math.random().toString(36).slice(2, 9)}`;
}

async function signedInUser(page: Page, prefix = "ctx") {
  const connect = new ConnectPage(page);
  const chat = new ChatPage(page);
  const nick = uniqueNickname(prefix);

  await connect.open();
  await connect.enterNickname(nick);
  await connect.registerWithPassword("pass12345");
  await chat.waitUntilConnected();

  return { chat, nick };
}

async function newSignedInUser(
  browser: Browser,
  prefix = "ctx",
): Promise<TestUser> {
  const ctx = await browser.newContext();
  const page = await ctx.newPage();
  const user = await signedInUser(page, prefix);

  return { chat: user.chat, ctx, nick: user.nick };
}

async function setupTwoUsersInChannel(browser: Browser, channel: string) {
  const alice = await newSignedInUser(browser, "ctxa");
  const bob = await newSignedInUser(browser, "ctxb");

  await alice.chat.sendMessage(`/join ${channel}`);
  await alice.chat.expectTabVisible(channel);

  await bob.chat.sendMessage(`/join ${channel}`);
  await bob.chat.expectTabVisible(channel);

  await alice.chat.switchToTab(channel);
  await alice.chat.expectNickInList(bob.nick);
  await bob.chat.expectNickInList(alice.nick);

  return { alice, bob };
}

async function closeUsers(users: TestUser[]) {
  await Promise.all(users.map((user) => user.ctx.close()));
}

test.describe("Chat context menus", () => {
  test("nicklist context menu opens PM, shows whois, toggles ignore, and grants voice/op (O12)", async ({
    browser,
  }) => {
    const channel = uniqueChannel();
    const { alice, bob } = await setupTwoUsersInChannel(browser, channel);
    const ignoredText = `ctx-ignore-hidden-${Date.now()}`;
    const restoredText = `ctx-ignore-restored-${Date.now()}`;

    try {
      await alice.chat.openNicklistContextMenu(bob.nick);
      await expect(alice.chat.nicklistContextQueryMenuItem).toBeVisible();
      await expect(alice.chat.nicklistContextWhoisMenuItem).toBeVisible();
      await expect(alice.chat.nicklistContextIgnoreMenuItem).toBeVisible();
      await expect(alice.chat.nicklistContextVoiceMenuItem).toBeVisible();
      await expect(alice.chat.nicklistContextOpMenuItem).toBeVisible();

      await alice.chat.nicklistContextQueryMenuItem.click();
      await expect(alice.chat.nicklistContextMenu).toBeHidden();
      await alice.chat.expectTabVisible(bob.nick);
      await alice.chat.expectTabSelected(bob.nick);

      await alice.chat.switchToTab(channel);
      await alice.chat.openNicklistContextMenu(bob.nick);
      await alice.chat.nicklistContextWhoisMenuItem.click();
      await alice.chat.expectWhoisCard(bob.nick);
      await alice.chat.expectLookupCardField("Shared channels", channel);
      await alice.chat.closeLookupResult();

      await alice.chat.openNicklistContextMenu(bob.nick);
      await alice.chat.nicklistContextIgnoreMenuItem.click();
      await alice.chat.expectMessageVisible(`* ${bob.nick} is now ignored`);

      await bob.chat.sendMessage(ignoredText);
      await alice.chat.expectMessageHidden(ignoredText);

      await alice.chat.openNicklistContextMenu(bob.nick);
      await expect(alice.chat.nicklistContextUnignoreMenuItem).toBeVisible();
      await alice.chat.nicklistContextUnignoreMenuItem.click();
      await alice.chat.expectMessageVisible(
        `* ${bob.nick} is no longer ignored`,
      );

      await bob.chat.sendMessage(restoredText);
      await alice.chat.expectMessageVisible(restoredText);

      await alice.chat.openNicklistContextMenu(bob.nick);
      await alice.chat.nicklistContextVoiceMenuItem.click();
      await alice.chat.expectNickRole(bob.nick, "voiced");
      await bob.chat.expectNickRole(bob.nick, "voiced");

      await alice.chat.openNicklistContextMenu(bob.nick);
      await alice.chat.nicklistContextOpMenuItem.click();
      await alice.chat.expectNickRole(bob.nick, "operator");
      await bob.chat.expectNickRole(bob.nick, "operator");
    } finally {
      await closeUsers([alice, bob]);
    }
  });

  test("a click does what the typed command does: PM, join, kick (O40)", async ({
    browser,
  }) => {
    const channel = uniqueChannel();
    const elsewhere = uniqueChannel("ctxjoin");
    const { alice, bob } = await setupTwoUsersInChannel(browser, channel);

    try {
      // /query, clicked: a double click on the nickname in the user list.
      await alice.chat.nicklistItem(bob.nick).dblclick();
      await alice.chat.expectTabVisible(bob.nick);
      await alice.chat.expectTabSelected(bob.nick);

      // /join, clicked: the channel named in a message.
      await alice.chat.switchToTab(channel);
      await bob.chat.sendMessage(`come over to ${elsewhere}`);
      await alice.chat.messageList
        .locator(`.chat-channel-link[data-channel="${elsewhere}"]`)
        .click();
      await alice.chat.expectTabVisible(elsewhere);
      await alice.chat.expectTabSelected(elsewhere);

      // /kick, clicked: the same line in the channel, for everyone in it.
      await alice.chat.switchToTab(channel);
      await alice.chat.openNicklistContextMenu(bob.nick);
      await alice.chat.page
        .getByTestId("context-menu-item-context_kick")
        .click();
      await alice.chat.expectMessageVisible(
        `${bob.nick} was kicked by ${alice.nick}`,
      );
      await alice.chat.expectNickNotInList(bob.nick);

      await bob.chat.sendMessage(`/join ${channel}`);
      await alice.chat.expectNickInList(bob.nick);
      await alice.chat.sendMessage(`/kick ${bob.nick}`);
      await expect(
        alice.chat.messageList.getByText(
          `${bob.nick} was kicked by ${alice.nick}`,
        ),
      ).toHaveCount(2);
      // The menu used to add a reason of its own the typed command never had.
      await expect(alice.chat.messageList.getByText("(Kicked)")).toHaveCount(0);
    } finally {
      await closeUsers([alice, bob]);
    }
  });

  test("conversation context menu marks read, toggles mute, copies channel name, opens settings, and leaves (O13)", async ({
    browser,
  }) => {
    const channelA = uniqueChannel("ctxa");
    const channelB = uniqueChannel("ctxb");
    const { alice, bob } = await setupTwoUsersInChannel(browser, channelA);
    const unreadText = `ctx-unread-${Date.now()}`;

    try {
      await alice.ctx.grantPermissions(["clipboard-read", "clipboard-write"], {
        origin: e2eOrigin(),
      });

      await alice.chat.sendMessage(`/join ${channelB}`);
      await alice.chat.expectTabVisible(channelB);
      await bob.chat.sendMessage(`/join ${channelB}`);
      await bob.chat.expectTabVisible(channelB);

      await alice.chat.switchToTab(channelA);
      await alice.chat.expectTabSelected(channelA);
      await bob.chat.switchToTab(channelB);
      await bob.chat.sendMessage(unreadText);

      await expect(alice.chat.channelUnreadBadge(channelB)).toHaveText("1");
      await alice.chat.expectTabSelected(channelA);

      await alice.chat.openConversationContextMenu(channelB);
      await expect(alice.chat.conversationsMarkReadMenuItem).toBeVisible();
      await expect(alice.chat.conversationsMuteMenuItem).toContainText(
        "Mute Channel",
      );
      await expect(alice.chat.conversationsCopyNameMenuItem).toBeVisible();
      await expect(alice.chat.conversationsSettingsMenuItem).toBeVisible();
      await expect(alice.chat.conversationsLeaveMenuItem).toBeVisible();

      await alice.chat.conversationsMarkReadMenuItem.click();
      await expect(alice.chat.conversationsContextMenu).toBeHidden();
      await expect(alice.chat.channelUnreadBadge(channelB)).toHaveCount(0);
      await alice.chat.expectTabSelected(channelA);

      await alice.chat.openConversationContextMenu(channelB);
      await alice.chat.conversationsMuteMenuItem.click();
      await expect(
        alice.chat.channelConversationItem(channelB),
      ).toHaveAttribute("data-muted", "true");

      await alice.chat.openConversationContextMenu(channelB);
      await expect(alice.chat.conversationsMuteMenuItem).toContainText(
        "Unmute Channel",
      );
      await alice.chat.conversationsMuteMenuItem.click();
      await expect(
        alice.chat.channelConversationItem(channelB),
      ).toHaveAttribute("data-muted", "false");

      await alice.chat.openConversationContextMenu(channelB);
      await alice.chat.conversationsCopyNameMenuItem.click();
      await expect
        .poll(() =>
          alice.chat.page.evaluate(() => navigator.clipboard.readText()),
        )
        .toBe(channelB);

      await alice.chat.openConversationContextMenu(channelB);
      await alice.chat.conversationsSettingsMenuItem.click();
      await expect(alice.chat.channelCentralDialog).toBeVisible();
      await expect(alice.chat.channelCentralDialog).toContainText(channelB);
      await alice.chat.closeChannelCentral();

      await alice.chat.openConversationContextMenu(channelB);
      await alice.chat.conversationsLeaveMenuItem.click();
      await expect(alice.chat.conversationsContextMenu).toBeHidden();
      await alice.chat.expectTabHidden(channelB);
      await expect(alice.chat.channelConversationItem(channelB)).toHaveCount(0);
      await alice.chat.expectTabSelected(channelA);
    } finally {
      await closeUsers([alice, bob]);
    }
  });
});
