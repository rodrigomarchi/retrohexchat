/**
 * @section MB - Mobile & Touch
 * @flow MB19 [done] A P2P starting room on a phone keeps Ready and Start on screen for both people, clear of the ← Chat bar, while the panels above scroll
 * @flow MB20 [done] A P2P call on a phone shows each camera whole, the self view keeps its name, and ← Chat stays whole and finger-sized beside the status message
 * @flow MB21 [done] A P2P session that ends says what happened and offers Back to chat, on a phone and on a desk
 * @flow MB22 [done] In a group call a raised hand shows on the raiser's picture for everyone and goes away when lowered; on a phone the reactions open clear of the self view and cameras are shown whole
 * @flow MB23 [done] On a desk the P2P starting room, the P2P call and the group call keep filling their tiles as before
 *
 * These @flow lines are the source of truth for e2e/TEST_CATALOG.md.
 * Edit them here, then run `make e2e.catalog` to regenerate the index.
 */
import { Locator, Page, devices, expect, test } from "@playwright/test";
import {
  closeP2PUsers,
  enterP2PSession,
  newP2PUser,
  P2PTestUser,
  remoteVideoLive,
} from "../helpers/p2pFlows";
import {
  closeGroupCallUsers,
  GroupCallUser,
  newGroupCallUser,
  openConference,
} from "../helpers/groupCallUsers";
import { shot } from "../helpers/screenshots";

const PHONE_CONTEXT = {
  viewport: { width: 360, height: 640 },
  isMobile: true,
  hasTouch: true,
};
// The spec runs under the phone project (its name says "mobile"); the desk
// contexts put a desktop browser back, minus the project-only browser type.
const { defaultBrowserType: _browser, ...DESKTOP_CHROME } =
  devices["Desktop Chrome"];
const DESK_CONTEXT = {
  ...DESKTOP_CHROME,
  viewport: { width: 1280, height: 800 },
};

test.use(PHONE_CONTEXT);

/** The window's own status bar — where `← Chat` lives. */
function statusBar(page: Page): Locator {
  return page.locator("[data-window-status]").first();
}

/** `control` is whole on screen and ends above the window's status bar. */
async function expectAboveStatusBar(page: Page, control: Locator) {
  await expect(control).toBeInViewport({ ratio: 1 });
  const box = (await control.boundingBox())!;
  const bar = (await statusBar(page).boundingBox())!;
  expect(box.y + box.height).toBeLessThanOrEqual(bar.y);
}

/** Whether an element's text is cut short by its own box. */
async function truncated(locator: Locator): Promise<boolean> {
  return locator.evaluate((el) => el.scrollWidth > el.clientWidth + 1);
}

function objectFit(locator: Locator): Promise<string> {
  return locator.evaluate((el) => getComputedStyle(el).objectFit);
}

function overlaps(
  a: { x: number; y: number; width: number; height: number },
  b: { x: number; y: number; width: number; height: number },
): boolean {
  return (
    a.x < b.x + b.width &&
    b.x < a.x + a.width &&
    a.y < b.y + b.height &&
    b.y < a.y + a.height
  );
}

/** The invitee opens the private message from the invite's toast. */
async function openInviteConversation(invitee: P2PTestUser, inviter: string) {
  const toast = invitee.page.locator(".toast-notification[data-toast-action]");
  await expect(toast).toBeVisible({ timeout: 20_000 });
  await toast.getByRole("button", { name: "Open" }).click();
  await invitee.chat.expectTabSelected(inviter);
}

/** Two people in a P2P starting room, each on their own page. */
async function twoInTheStartingRoom(
  inviter: P2PTestUser,
  invitee: P2PTestUser,
): Promise<{ host: Page; guest: Page }> {
  await inviter.chat.sendMessage(`/p2p ${invitee.nick}`);
  const host = await enterP2PSession(inviter);
  await expect(host.getByTestId("p2p-starting-room")).toBeVisible();

  await openInviteConversation(invitee, inviter.nick);
  const guest = await enterP2PSession(invitee);
  await expect(guest.getByTestId("p2p-starting-room")).toBeVisible();

  return { host, guest };
}

async function endSession(session: Page) {
  await session.getByTestId("p2p-console-end-session").click();
  await session.getByTestId("p2p-confirm-dialog-confirm").click();
  await expect(session.getByTestId("p2p-left")).toBeVisible();
}

test.describe("P2P on two phones", () => {
  test("the starting room keeps Ready and Start on screen, the call shows whole pictures, and the end leads back", async ({
    browser,
  }) => {
    test.setTimeout(180_000);
    const inviter = await newP2PUser(browser, "mbpa", {
      media: true,
      context: PHONE_CONTEXT,
    });
    const invitee = await newP2PUser(browser, "mbpb", {
      media: true,
      context: PHONE_CONTEXT,
    });

    try {
      const { host, guest } = await twoInTheStartingRoom(inviter, invitee);

      // Nothing is scrolled: the panels are taller than the phone, and the
      // decision row stays put above the status bar anyway.
      await expectAboveStatusBar(host, host.getByTestId("p2p-room-ready"));
      await expectAboveStatusBar(host, host.getByTestId("p2p-room-start"));
      await shot(host, "starting-room-host");
      await expectAboveStatusBar(guest, guest.getByTestId("p2p-room-ready"));
      await shot(guest, "starting-room-guest");

      // Scrolled to the very end, the row is still whole above the bar.
      await host
        .getByTestId("p2p-starting-room")
        .evaluate((el) => el.scrollTo(0, el.scrollHeight));
      await expectAboveStatusBar(host, host.getByTestId("p2p-room-ready"));
      await shot(host, "starting-room-host-scrolled");

      await host.getByTestId("p2p-room-ready").click();
      await guest.getByTestId("p2p-room-ready").click();
      await expect(host.getByTestId("p2p-room-start")).toBeEnabled({
        timeout: 20_000,
      });
      await expectAboveStatusBar(host, host.getByTestId("p2p-room-start"));
      await shot(host, "starting-room-start-enabled");
      await host.getByTestId("p2p-room-start").click();

      for (const page of [host, guest]) {
        await expect(page.getByTestId("p2p-session-console")).toBeVisible();
        await expect
          .poll(() => remoteVideoLive(page), { timeout: 30_000 })
          .toBe(true);
      }

      // A camera is wider than a phone's stage is: shown whole, never cropped.
      for (const page of [host, guest]) {
        await expect
          .poll(() => objectFit(page.locator("#lobby-remote-video")))
          .toBe("contain");
        await expect
          .poll(() => objectFit(page.locator("#lobby-local-video")))
          .toBe("contain");
      }
      const pip = host.getByTestId("p2p-call-local-tile");
      await expect(pip).toContainText("You");

      // The status message gives way; the way back keeps its whole width and
      // a fingertip's height.
      const back = host.getByTestId("p2p-back-to-chat");
      await expect(host.getByTestId("p2p-notice")).toBeVisible();
      await expect(back).toHaveText("← Chat");
      expect(await truncated(back)).toBe(false);
      expect(
        await back.evaluate((el) => {
          const field = el.closest("[data-window-status] > *")!;
          return field.scrollWidth <= field.clientWidth + 1;
        }),
      ).toBe(true);
      const backBox = (await back.boundingBox())!;
      expect(backBox.height).toBeGreaterThanOrEqual(32);
      expect(backBox.width).toBeGreaterThanOrEqual(44);
      // The picture settles a moment after the call starts.
      await host.waitForTimeout(1_000);
      await shot(host, "call-host");
      await shot(guest, "call-guest");
      await shot(statusBar(host), "call-host-status-bar");
      await shot(pip, "call-host-self-view");

      await endSession(host);
      await expect(host.getByTestId("p2p-left-reason")).toContainText(
        invitee.nick,
      );
      await expect(host.getByTestId("p2p-left-detail")).toContainText(
        `Your private conversation with ${invitee.nick} is in the chat.`,
      );
      const backButton = host.getByTestId("p2p-left-back-to-chat");
      await expect(backButton).toBeInViewport({ ratio: 1 });
      await expect(backButton).toContainText("Back to chat");
      await shot(host, "ended-host");
      await expect(guest.getByTestId("p2p-left-back-to-chat")).toBeVisible({
        timeout: 15_000,
      });
      await shot(guest, "ended-guest");

      // The chat tab is open, so the button asks it forward instead of
      // opening a second chat over it.
      await expect(backButton).toHaveAttribute(
        "phx-hook",
        "SurfaceTabLinkHook",
      );
    } finally {
      await closeP2PUsers([inviter, invitee]);
    }
  });
});

/** Join the channel, open the conference and walk in through the device check. */
async function joinConference(user: GroupCallUser, channel: string) {
  await user.chat.sendMessage(`/join ${channel}`);
  await user.chat.expectTabSelected(channel);
  const call = await openConference(user);
  await expect(call.getByTestId("group-call-prejoin")).toBeVisible();
  await call.getByTestId("group-call-prejoin-join").click();
  await expect(call.getByTestId("group-call-webrtc")).toBeVisible();
  return call;
}

const REMOTE_TILE = '[data-group-call-video-tile][data-local="false"]';
const LOCAL_TILE = "[data-group-call-local-tile]";

async function waitForRemoteTile(call: Page) {
  await expect
    .poll(
      () =>
        call.evaluate((selector) => {
          const video = document.querySelector<HTMLVideoElement>(selector);
          return !!video && video.readyState >= 2;
        }, `${REMOTE_TILE} video`),
      { timeout: 30_000 },
    )
    .toBe(true);
}

/** A raised hand travels to the other side's tile and comes down again. */
async function raiseAndLowerHand(raiser: Page, watcher: Page) {
  const seen = watcher.locator(`${REMOTE_TILE} [data-group-call-hand-badge]`);
  const own = raiser.locator(`${LOCAL_TILE} [data-group-call-hand-badge]`);
  await expect(seen).toBeHidden();

  await raiser.getByTestId("group-call-hand-toggle").click();
  await expect(seen).toBeVisible({ timeout: 10_000 });
  await expect(own).toBeVisible();
  await expect(watcher.locator(REMOTE_TILE).first()).toHaveAttribute(
    "data-hand-raised",
    "true",
  );

  return async () => {
    await raiser.getByTestId("group-call-hand-toggle").click();
    await expect(seen).toBeHidden({ timeout: 10_000 });
    await expect(own).toBeHidden();
  };
}

test.describe("a group call on two phones", () => {
  test("a raised hand shows on the raiser's picture, the reactions clear the self view, and cameras are whole", async ({
    browser,
  }) => {
    test.setTimeout(150_000);
    const a = await newGroupCallUser(browser, "mbga", PHONE_CONTEXT);
    const b = await newGroupCallUser(browser, "mbgb", PHONE_CONTEXT);
    const channel = `#mbg${Math.random().toString(36).slice(2, 8)}`;

    try {
      const callA = await joinConference(a, channel);
      const callB = await joinConference(b, channel);
      await waitForRemoteTile(callA);
      await waitForRemoteTile(callB);

      for (const call of [callA, callB]) {
        await expect
          .poll(() => objectFit(call.locator(`${REMOTE_TILE} video`).first()))
          .toBe("contain");
        await expect
          .poll(() => objectFit(call.locator(`${LOCAL_TILE} video`)))
          .toBe("contain");
      }
      // The small self view keeps its nickname whole.
      const ownName = callA.locator("[data-group-call-local-name]");
      await expect(ownName).toHaveText(a.nick);
      expect(await truncated(ownName)).toBe(false);
      await callA.waitForTimeout(1_000);
      await shot(callA, "grid-two-a");
      await shot(callA.locator(LOCAL_TILE), "self-view-a");

      const lower = await raiseAndLowerHand(callA, callB);
      await shot(callB, "hand-raised-seen-by-b");
      await shot(callB.locator(REMOTE_TILE).first(), "hand-on-a-tile-zoom");
      await shot(callA, "hand-raised-own-a");
      await lower();
      await shot(callB, "hand-lowered-seen-by-b");

      // The reaction row opens over the corner the self view sits in; the
      // self view rises out of its way while it is open.
      await callA.getByTestId("group-call-reactions-toggle").click();
      const panel = callA.locator(
        '[data-testid="group-call-reactions"] [data-popover-panel]',
      );
      await expect(panel).toBeVisible();
      await expect
        .poll(
          async () =>
            overlaps(
              (await panel.boundingBox())!,
              (await callA.locator(LOCAL_TILE).boundingBox())!,
            ),
          { timeout: 5_000 },
        )
        .toBe(false);
      // The corner moves with a transition: shoot once it has settled.
      await callA.waitForTimeout(600);
      await shot(callA, "reactions-open-clear-of-self-view");
    } finally {
      await closeGroupCallUsers([a, b]);
    }
  });
});

test.describe("on a desk", () => {
  test("the starting room, the P2P call and the group call keep their desk look; a raised hand shows there too", async ({
    browser,
  }) => {
    test.setTimeout(240_000);
    const inviter = await newP2PUser(browser, "mbda", {
      media: true,
      context: DESK_CONTEXT,
    });
    const invitee = await newP2PUser(browser, "mbdb", {
      media: true,
      context: DESK_CONTEXT,
    });
    const a = await newGroupCallUser(browser, "mbdc", DESK_CONTEXT);
    const b = await newGroupCallUser(browser, "mbdd", DESK_CONTEXT);

    try {
      await inviter.chat.sendMessage(`/p2p ${invitee.nick}`);
      const host = await enterP2PSession(inviter);
      await expect(host.getByTestId("p2p-starting-room")).toBeVisible();
      await expect(host.getByTestId("p2p-setup-preview")).toBeVisible();
      await host.waitForTimeout(1_000);
      await shot(host, "starting-room-desk");

      await host.getByTestId("p2p-room-ready").click();
      // A desk lists the private message in the sidebar as it arrives.
      await invitee.chat.expectTabVisible(inviter.nick);
      await invitee.chat.switchToTab(inviter.nick);
      const guest = await enterP2PSession(invitee);
      await guest.getByTestId("p2p-room-ready").click();
      await expect(host.getByTestId("p2p-room-start")).toBeEnabled({
        timeout: 20_000,
      });
      await host.getByTestId("p2p-room-start").click();
      await expect
        .poll(() => remoteVideoLive(host), { timeout: 30_000 })
        .toBe(true);
      // The desk keeps the self view filling its corner.
      expect(await objectFit(host.locator("#lobby-local-video"))).toBe("cover");
      await host.waitForTimeout(1_000);
      await shot(host, "p2p-call-desk");

      await endSession(host);
      await shot(host, "ended-desk");

      const channel = `#mbd${Math.random().toString(36).slice(2, 8)}`;
      const callA = await joinConference(a, channel);
      const callB = await joinConference(b, channel);
      await waitForRemoteTile(callA);
      await waitForRemoteTile(callB);
      // A desk keeps filling its tiles.
      expect(
        await objectFit(callB.locator(`${REMOTE_TILE} video`).first()),
      ).toBe("cover");
      const lower = await raiseAndLowerHand(callA, callB);
      await callB.waitForTimeout(500);
      await shot(callB, "group-call-hand-desk");
      await shot(
        callB.locator(REMOTE_TILE).first(),
        "group-call-hand-desk-zoom",
      );
      await lower();
    } finally {
      await closeP2PUsers([inviter, invitee]);
      await closeGroupCallUsers([a, b]);
    }
  });
});
