/**
 * Director — EP36, "Straight between two browsers: how a P2P session works".
 *
 * Films the episode's scenes for the YouTube channel. Not a test: nothing here
 * guards a behaviour, and it never runs with the suite. The script, narration
 * and timing live in `retro_hex_chat_videos/episodes/36-how-p2p-works/script.md`;
 * every beat is a flow a spec in `e2e/tests/` already proves — its ID is in
 * the script.
 *
 * The episode alternates filmed scenes with diagrams compose draws; only the
 * filmed ones are here. Two people are on film, each in a browser of their own
 * with a camera on it: Pixel, who hosts, and lumen. Each scene sets up off
 * camera everything it needs, so any one of them can be retaken alone.
 *
 *   make e2e.director SHOTS=/abs/shots.json OUT=/abs/takes FRESH=1
 */
import { BrowserContext, expect, Page, test } from "@playwright/test";
import { TestUser } from "../helpers/chatUsers";
import {
  enterP2PSession,
  remoteVideoLive,
  statusBarP2P,
} from "../helpers/p2pFlows";
import { enterViaCard } from "../helpers/surfaceEntry";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage } from "../pages/ConnectPage";
import { consoleSection, propFile } from "./calls";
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

const PIXEL = "Pixel";
const LUMEN = "lumen";
const ZONES: Record<string, string> = {
  [PIXEL]: "Europe/London",
  [LUMEN]: "America/Los_Angeles",
};

// Scene 9: small enough to arrive inside its sentence, big enough for the
// bars to be seen filling.
const MIXTAPE = "friday-mixtape.wav";
const MIXTAPE_MB = 40;

// The e2e server allows two new sessions every ten seconds.
const SESSION_GAP_MS = 6_000;

type Session = { pixel: Page; lumen: Page };

test.describe.configure({ mode: "serial" });

test.describe("EP36 how p2p works", () => {
  let pixel: TestUser;
  let lumen: TestUser;
  let open: Partial<Session> = {};
  let lastSessionAt = 0;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(4 * 60_000);
    pixel = await friend(browser, PIXEL);
    lumen = await friend(browser, LUMEN);
  });

  test.afterAll(async () => {
    await endSession();
    await pixel?.ctx.close();
    await lumen?.ctx.close();
  });

  /** One of the two friends, signed in off camera, their camera a character. */
  async function friend(
    browser: Parameters<typeof cameraContext>[0],
    nick: string,
  ): Promise<TestUser> {
    const ctx: BrowserContext = await cameraContext(browser, nick, {
      face: "character",
      timezoneId: ZONES[nick],
    });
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

  /** Off camera: whatever session is open ends, and both are back in the chat. */
  async function endSession() {
    const { pixel: host, lumen: guest } = open;
    open = {};
    if (host && !host.isClosed()) {
      if (await host.getByTestId("p2p-session-console").isVisible()) {
        await host.getByTestId("p2p-console-end-session").click();
        await host.getByTestId("p2p-confirm-dialog-confirm").click();
      } else if (await host.getByTestId("p2p-room-cancel").isVisible()) {
        await host.getByTestId("p2p-room-cancel").click();
      }
    }
    for (const tab of [host, guest])
      if (tab && !tab.isClosed()) await tab.close();
    if (pixel) {
      await expect(statusBarP2P(pixel.page)).toBeHidden({ timeout: 20_000 });
      await pixel.page.bringToFront();
    }
    await lumen?.page.bringToFront();
  }

  /** Off camera: both friends in the chat, Pixel in lumen's private chat. */
  async function inPrivateChat() {
    await endSession();
    if (!(await pixel.chat.conversationRow(LUMEN).isVisible())) {
      await pixel.chat.sendMessage(`/query ${LUMEN}`);
      await pixel.chat.expectTabVisible(LUMEN);
    }
    await pixel.chat.switchToTab(LUMEN);
    await lumen.chat.switchToTab("#lobby");
  }

  /** Waits out the server's limit on new sessions. */
  async function sessionAllowed() {
    const wait = lastSessionAt + SESSION_GAP_MS - Date.now();
    if (wait > 0) await pixel.page.waitForTimeout(wait);
    lastSessionAt = Date.now();
  }

  /** Off camera: Pixel has invited lumen, and both are in the starting room. */
  async function inStartingRoom(): Promise<Session> {
    await inPrivateChat();
    await sessionAllowed();
    await pixel.chat.sendMessage(`/p2p ${LUMEN}`);
    open.pixel = await enterP2PSession(pixel);
    await lumen.chat.expectTabVisible(PIXEL);
    await lumen.chat.switchToTab(PIXEL);
    open.lumen = await enterP2PSession(lumen);
    for (const tab of [open.pixel, open.lumen]) {
      await expect(tab.getByTestId("p2p-starting-room")).toBeVisible();
      await expect(tab.getByTestId("p2p-setup-preview")).toBeVisible();
    }
    return open as Session;
  }

  /** Both press Ready, and the host starts. */
  async function start(session: Session) {
    await session.pixel.getByTestId("p2p-room-ready").click();
    await session.lumen.getByTestId("p2p-room-ready").click();
    await expect(session.pixel.getByTestId("p2p-room-start")).toBeEnabled({
      timeout: 20_000,
    });
    await session.pixel.getByTestId("p2p-room-start").click();
  }

  async function callUp(session: Session) {
    for (const tab of [session.pixel, session.lumen]) {
      await expect(tab.getByTestId("p2p-session-console")).toBeVisible({
        timeout: 20_000,
      });
      await expect
        .poll(() => remoteVideoLive(tab), { timeout: 30_000 })
        .toBe(true);
    }
  }

  /** Off camera: a session live both ways, both looking at `section`. */
  async function liveSession(
    section: "call" | "files" | "games" = "call",
  ): Promise<Session> {
    const session = await inStartingRoom();
    await start(session);
    await callUp(session);
    for (const tab of [session.pixel, session.lumen]) {
      await consoleSection(tab, section);
      await restCursor(tab);
    }
    return session;
  }

  /** Pixel opens Stats. A relayed pair can restart ICE once while it settles,
   * and a restart brings the console back to the call, so Stats is chosen
   * until it holds (as N20 does). */
  async function statsOpen(page: Page, relay = false) {
    await expect(async () => {
      await page.getByTestId("p2p-console-nav-stats").click();
      await expect(page.getByTestId("p2p-console-section-stats")).toBeVisible({
        timeout: 2_000,
      });
      if (relay)
        await expect(page.getByTestId("p2p-stats-relay")).toBeVisible({
          timeout: 2_000,
        });
    }).toPass({ timeout: 25_000 });
  }

  /** Proposes Hex Pong from Pixel's side, so Pixel hosts; lumen accepts. */
  async function hexPong(session: Session) {
    const pick = session.pixel
      .getByTestId("lobby-game-panel")
      .getByRole("button", { name: "Hex Pong" });
    await pointAt(session.pixel, pick);
    await pick.click();
    const consent = session.lumen.getByTestId("lobby-game-consent");
    await expect(consent).toBeVisible({ timeout: 15_000 });
    await pointAt(session.lumen, consent);
    await consent.getByRole("button", { name: "Accept" }).click();
    for (const tab of [session.pixel, session.lumen]) {
      await expect(tab.locator("#lobby-game-canvas canvas")).toBeVisible({
        timeout: 20_000,
      });
      await restCursor(tab);
    }
  }

  /** Both players move their paddles until `done` says stop. */
  async function rally(session: Session, done: () => boolean) {
    const players: [Page, number][] = [
      [session.pixel, 0],
      [session.lumen, 1],
    ];
    await Promise.all(
      players.map(async ([page, offset]) => {
        let i = offset;
        while (!done() && !page.isClosed()) {
          const key = i % 2 === 0 ? "ArrowUp" : "ArrowDown";
          await page.keyboard.down(key);
          await page.waitForTimeout(260 + ((i * 97) % 240));
          await page.keyboard.up(key);
          i++;
        }
      }),
    );
  }

  // First, while the private chat has no session in its history yet.
  test("01 the invitation", async () => {
    const shot = shotFor(1);
    await inPrivateChat();
    await restCursor(pixel.page);
    await restCursor(lumen.page);
    try {
      await filmCrew(
        { [PIXEL]: pixel.page, [LUMEN]: lumen.page },
        shot,
        async ({ cue, follow, focus, layout, pace }) => {
          await cue("It starts in a private chat");
          await pixel.chat.chatInput.click();
          await sessionAllowed();
          await typeOnCamera(pixel.chat.chatInput, `/p2p ${LUMEN}`);
          await pixel.chat.chatInput.press("Enter");
          const card = pixel.page.getByTestId("share-message-card").last();
          await expect(card).toBeVisible({ timeout: 10_000 });
          await restCursor(pixel.page);
          await focus(card);

          await cue("lumen gets a card and joins");
          layout("full", LUMEN);
          await lumen.chat.expectTabVisible(PIXEL);
          await lumen.chat.switchToTab(PIXEL);
          const theirs = lumen.page.getByTestId("share-message-card").last();
          await expect(theirs).toBeVisible();
          await focus(theirs);
          await pointAt(lumen.page, theirs);
          // Pixel goes in too, off screen: the room is waiting for both.
          const host = enterP2PSession(pixel);
          open.lumen = await enterViaCard(lumen.page, lumen.ctx);
          await follow(open.lumen);
          await expect(
            open.lumen.getByTestId("p2p-starting-room"),
          ).toBeVisible();
          await restCursor(open.lumen);
          open.pixel = await host;

          await cue("Under the hood");
          await focus(null);
          await pace(300);
        },
        { kind: "full", cameras: [PIXEL] },
      );
    } finally {
      await endSession();
    }
  });

  test("04 the starting room", async () => {
    const shot = shotFor(4);
    const session = await inStartingRoom();
    try {
      await filmCrew(
        { [PIXEL]: session.pixel, [LUMEN]: session.lumen },
        shot,
        async ({ cue, focus, layout, pace }) => {
          await cue("checks your camera");
          await pointAt(
            session.pixel,
            session.pixel.getByTestId("p2p-setup-preview"),
          );
          await pace(400);
          await pointAt(
            session.lumen,
            session.lumen.getByTestId("p2p-setup-preview"),
          );

          await cue("Pixel opens Route and privacy");
          layout("full", PIXEL);
          const advanced = session.pixel.getByTestId("p2p-setup-advanced");
          await pointAt(session.pixel, advanced.locator("summary"));
          await advanced.locator("summary").click();
          const relay = session.pixel.getByTestId("p2p-setup-turn-only");
          await expect(relay).toBeEnabled();
          await focus(advanced);
          await pointAt(session.pixel, relay);
          await relay.setChecked(true);
          // Both ready while the sentence ends: the call is slow to come up.
          await session.pixel.getByTestId("p2p-room-ready").click();
          await session.lumen.getByTestId("p2p-room-ready").click();
          const startButton = session.pixel.getByTestId("p2p-room-start");
          await expect(startButton).toBeEnabled({ timeout: 20_000 });
          await pointAt(session.pixel, startButton);

          await cue("Then the call starts");
          await focus(null);
          await startButton.click();
          await restCursor(session.pixel);
          await callUp(session);
          await statsOpen(session.pixel, true);
          await restCursor(session.pixel);
          await focus(session.pixel.getByTestId("p2p-stats-relay"));
        },
        { kind: "split", cameras: [PIXEL, LUMEN] },
      );
    } finally {
      await endSession();
    }
  });

  test("07 a match", async () => {
    const shot = shotFor(7);
    const session = await liveSession("games");
    let done = false;
    let play: Promise<void> | undefined;
    try {
      await filmCrew(
        { [PIXEL]: session.pixel, [LUMEN]: session.lumen },
        shot,
        async ({ cue }) => {
          await cue("Here it is in Hex Pong");
          await hexPong(session);
          play = rally(session, () => done);

          await cue("lumen presses keys");
        },
        { kind: "split", cameras: [PIXEL, LUMEN] },
      );
    } finally {
      done = true;
      await play;
      await endSession();
    }
  });

  test("09 it arrives", async () => {
    const shot = shotFor(9);
    const mixtape = propFile(MIXTAPE, MIXTAPE_MB);
    const session = await liveSession("files");
    try {
      await filmCrew(
        { [PIXEL]: session.pixel, [LUMEN]: session.lumen },
        shot,
        async ({ cue, focus }) => {
          await cue("lumen sends a file");
          await pointAt(
            session.lumen,
            session.lumen.getByTestId("p2p-files-dropzone"),
          );
          await session.lumen
            .locator("#lobby-file-input")
            .setInputFiles(mixtape);
          await restCursor(session.lumen);
          const panel = session.pixel.getByTestId("lobby-file-panel");
          await expect(panel.getByTestId("file-transfer")).toContainText(
            MIXTAPE,
            { timeout: 15_000 },
          );
          for (const tab of [session.pixel, session.lumen]) {
            await focus(
              tab
                .getByTestId("lobby-file-panel")
                .getByTestId("file-transfer")
                .first(),
            );
          }
          const download = session.pixel.waitForEvent("download", {
            timeout: 60_000,
          });
          const accept = panel.getByTestId("file-transfer-accept");
          await pointAt(session.pixel, accept);
          await accept.click();
          await restCursor(session.pixel);
          expect((await download).suggestedFilename()).toBe(MIXTAPE);

          await cue("Calls, files and games");
          await focus(null);
          await Promise.all(
            [session.pixel, session.lumen].map((tab) =>
              consoleSection(tab, "call"),
            ),
          );

          await cue("Try it free");
        },
        { kind: "split", cameras: [PIXEL, LUMEN] },
      );
    } finally {
      await endSession();
    }
  });

  // Filmed last: its session would otherwise be history in scene 1's
  // private chat.
  test("00 cold open", async () => {
    const shot = shotFor(0);
    const session = await liveSession("call");
    try {
      await filmCrew(
        { [PIXEL]: session.pixel, [LUMEN]: session.lumen },
        shot,
        async ({ cue, focus, pace, wave }) => {
          await wave(PIXEL, 2.4);
          await pace(500);
          await wave(LUMEN, 2.4);

          await cue("None of it goes through our server");
          await statsOpen(session.pixel);
          await restCursor(session.pixel);
          await focus(session.pixel.getByTestId("p2p-stats-summary"));

          await cue("Here is how that works");
        },
        { kind: "split", cameras: [PIXEL, LUMEN] },
      );
    } finally {
      await endSession();
    }
  });
});
