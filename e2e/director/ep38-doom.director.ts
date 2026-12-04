/**
 * EP38 — DOOM, the 1993 original, free in your browser: why it's legal, and
 * how it runs. Script: ../retro_hex_chat_videos/episodes/38-doom/script.md.
 *
 * kestrel plays, on the desktop (scenes 0, 1, 4, 6) and on a phone (scene 5).
 * Scenes 2 and 3 are diagrams compose draws, with no take. The phone scene
 * launches a browser of its own for `PHONE_CAMERA`; the edit stands its takes
 * in the desktop frame.
 *
 * Every scene is filmable alone: each sets up off camera what it needs —
 * DOOM's data cached, the Arcade closed with no session in progress, the game
 * channel's card of kestrel's start.
 */
import {
  Browser,
  BrowserContext,
  chromium,
  expect,
  Page,
  test,
} from "@playwright/test";
import { ChatPage } from "../pages/ChatPage";
import { ConnectPage } from "../pages/ConnectPage";
import {
  closeDoom,
  doomRoute,
  DOOM_TITLE,
  newGameOnPad,
  newGameFromTitle,
  openArcade,
  doomRouteOnPad,
  previewDoom,
  readyDoom,
  readyDoomOnPhone,
  resetArcade,
  shootersFolder,
  startDoom,
  mainMenuOnPad,
  warmDoom,
} from "./arcade";
import { cameraLaunchArgs, PHONE_CAMERA } from "./camera";
import { Cast, Line } from "./cast";
import { cameraContext, film, restCursor, shotFor, turnTipsOff } from "./shots";

const NICK = "kestrel";
const PASSWORD = "retro1998";
const GAME = "doom_shareware";
const ROOM = "#doom-shareware";
const FEED = "#arcade";

// In DOOM's room before the camera arrives. nova provisions the rooms, so she
// founds them; the rest drop in to talk about the game.
const CAST = ["nova", "lumen", "bytebard", "m0dem"];
const ROOM_TALK: Line[] = [
  { by: "lumen", says: "E1M1 still has the best opening music ever written" },
  { by: "bytebard", says: "the secret exit on E1M3 took me a week in 1994" },
  {
    by: "m0dem",
    says: "playing it on my phone on the train now, the pad works",
  },
  { by: "nova", says: "nightmare difficulty or it doesn't count 😄" },
];
const ROOM_TOPIC =
  "Knee-Deep in the Dead, the 1993 shareware — no saves on E1M1";
const FEED_TOPIC = "Every arcade game started here, as it happens";
const FEED_TALK: Line[] = [
  { by: "lumen", says: "anyone up for some Quake after this?" },
];

test.describe.configure({ mode: "serial" });

test.describe("EP38 DOOM", () => {
  let cast: Cast;
  let viewerCtx: BrowserContext;
  let viewer: Page;

  test.beforeAll(async ({ browser }) => {
    test.setTimeout(4 * 60_000);
    cast = await Cast.assemble(browser, CAST, PASSWORD);
    const response = await cast
      .member("nova")
      .page.request.post("/api/e2e/arcade-rooms", {
        data: { game_id: GAME, founder: "nova" },
      });
    expect(response.ok(), await response.text()).toBeTruthy();
    for (const nick of CAST) {
      // Each join opens its tab and redraws the input: wait for it before
      // the next command, or the next line is typed into a box being replaced.
      for (const channel of [FEED, ROOM]) {
        await cast.command(nick, `/join ${channel}`);
        await cast.member(nick).chat.expectTabVisible(channel);
        await cast.member(nick).chat.switchToTab(channel);
      }
    }
    // nova founded the room: she gives it a topic, as an owner does.
    await cast.member("nova").chat.switchToTab(ROOM);
    await cast.command("nova", `/topic ${ROOM_TOPIC}`);
    await cast.play(ROOM_TALK);
    await cast.member("nova").chat.switchToTab(FEED);
    await cast.command("nova", `/topic ${FEED_TOPIC}`);

    viewerCtx = await cameraContext(browser, NICK);
    viewer = await viewerCtx.newPage();
    const chat = await viewerChat();
    // DOOM's 7.5 MB in the cache, so Play opens the game quickly on camera.
    await warmDoom(viewerCtx, DOOM_TITLE);
    for (const channel of [ROOM, FEED]) {
      await chat.sendMessage(`/join ${channel}`);
      await chat.expectTabVisible(channel);
    }
    await chat.switchToTab(FEED);
    await cast.play(FEED_TALK);
  });

  test.afterAll(async () => {
    await viewerCtx?.close();
    await cast?.dismiss();
  });

  /** kestrel's chat, signed in off camera when the page is not signed in yet. */
  async function viewerChat(): Promise<ChatPage> {
    const chat = new ChatPage(viewer);
    const member = await viewer
      .evaluate(() => document.documentElement.dataset.member)
      .catch(() => undefined);
    if (member !== "true") {
      const connect = new ConnectPage(viewer);
      await connect.open();
      await connect.signIn(NICK, PASSWORD);
    }
    await chat.waitUntilConnected();
    return chat;
  }

  /**
   * Off camera, on a phone: the channel's lines in view. The conversations and
   * the people are drawers over the chat, and one opens on its own after a join.
   */
  async function drawersShut(page: Page) {
    for (const drawer of ["conversations", "nicklist"]) {
      const toggle = page.getByTestId(`conversation-toolbar-${drawer}`);
      // A drawer can reopen under the tap while the tab switch it follows
      // is still being drawn: tap again until it stays shut.
      await expect(async () => {
        if ((await toggle.getAttribute("aria-pressed")) === "true") {
          await toggle.tap();
        }
        await expect(toggle).toHaveAttribute("aria-pressed", "false", {
          timeout: 1500,
        });
      }).toPass({ timeout: 15_000 });
    }
  }

  /** Off camera: in `channel`, with nothing open over the chat. */
  async function inChannel(chat: ChatPage, channel: string) {
    await resetArcade(viewer, chat);
    await chat.switchToTab(channel);
    await restCursor(viewer);
  }

  test("00 cold open", async () => {
    const shot = shotFor(0);
    const chat = await viewerChat();
    // Off camera: DOOM already in its first level, from the Arcade's Play.
    await resetArcade(viewer, chat);
    await openArcade(viewer, chat);
    await previewDoom(viewer);
    const doom = await startDoom(viewer, viewerCtx);
    await readyDoom(doom);
    try {
      await film(doom, shot, async ({ cue }) => {
        await doomRoute(doom, 0, 4);
        await cue("inside a chat app");
        await doomRoute(doom, 4, 8);
        await cue("free to play");
        await doomRoute(doom, 8);
      });
    } finally {
      await viewer.bringToFront();
      await closeDoom(viewer, doom);
      await resetArcade(viewer, chat);
    }
  });

  test("01 the game", async () => {
    const shot = shotFor(1);
    const chat = await viewerChat();
    await inChannel(chat, FEED);
    try {
      await film(viewer, shot, async ({ cue, pace, focus }) => {
        await openArcade(viewer, chat);
        await focus(shootersFolder(viewer));
        await restCursor(viewer);

        await cue("DOOM's card opens its sheet");
        await previewDoom(viewer);
        await restCursor(viewer);
        const preview = viewer.getByTestId("arcade-game-preview");
        await focus(preview);

        await cue("released DOOM in December");
        await focus(
          preview
            .locator("fieldset")
            .filter({ has: viewer.locator("legend", { hasText: /^About$/ }) }),
        );

        await cue("Knee-Deep in the Dead");
        await pace(2500);
        await preview.getByTestId("game-controls").scrollIntoViewIfNeeded();
        await focus(preview.getByTestId("game-controls"));

        await cue("a genre of its own");
        await focus(null);
      });
    } finally {
      await resetArcade(viewer, chat);
    }
  });

  test("04 on a desktop", async () => {
    const shot = shotFor(4);
    const chat = await viewerChat();
    await inChannel(chat, FEED);
    // Off camera: the Arcade open on DOOM's sheet, where scene 1 left it.
    await openArcade(viewer, chat);
    await previewDoom(viewer);
    await restCursor(viewer);
    let doom: Page | undefined;
    try {
      await film(viewer, shot, async ({ cue, follow, pace }) => {
        // DOOM's sheet first, as the sentence says; then Play now.
        await pace(1100);
        const play = viewer.getByTestId(`solo-game-start-${GAME}`);
        await play.click();
        const confirm = viewer.getByTestId("open-tab-confirm-open");
        await expect(confirm).toBeVisible();
        await pace(900);
        // The game loads slowly: it starts on the sentence before its own.
        const opened = viewerCtx.waitForEvent("page");
        await confirm.click();
        doom = await opened;

        await cue("a tab of its own");
        await follow(doom);
        await readyDoom(doom);

        await cue("Escape opens the menu");
        await newGameFromTitle(doom);

        await cue("W walks forward");
        await doomRoute(doom, 0, 4);

        await cue("It plays like it did");
        await doomRoute(doom, 4);
      });
    } finally {
      await viewer.bringToFront();
      if (doom) await closeDoom(viewer, doom);
      await resetArcade(viewer, chat);
    }
  });

  test("05 on a phone", async () => {
    const shot = shotFor(5);
    // A phone held upright: a browser of its own, launched for the phone's
    // frames, with kestrel signed in on it and the chat's lines in view.
    const phone: Browser = await chromium.launch({
      args: cameraLaunchArgs(PHONE_CAMERA),
    });
    try {
      const ctx = await cameraContext(phone, NICK, { phone: true });
      const page = await ctx.newPage();
      const connect = new ConnectPage(page);
      const chat = new ChatPage(page);
      await connect.open();
      await connect.signIn(NICK, PASSWORD);
      await chat.waitUntilConnected();
      await turnTipsOff(page, NICK);
      await chat.waitUntilConnected();
      await chat.switchToTab(ROOM);
      await drawersShut(page);
      await warmDoom(ctx, DOOM_TITLE);
      await page.bringToFront();

      let doom: Page | undefined;
      await film(
        page,
        shot,
        async ({ cue, follow, pace, focus }) => {
          await pace(900);

          await cue("Open the Start menu");
          await chat.startButton.tap();
          await pace(250);
          await chat.startGamesSubmenuTrigger.tap();
          await pace(250);
          await page.getByTestId("start-menu-folder-arcade").tap();
          await pace(250);
          await page.getByTestId("start-menu-folder-arcade-fps").tap();
          await pace(250);
          await page.getByTestId(`start-menu-item-game-${GAME}`).tap();
          await expect(page.getByTestId("arcade-game-preview")).toBeVisible();

          await cue("nothing to install");
          await page.getByTestId(`solo-game-start-${GAME}`).tap();
          const opened = ctx.waitForEvent("page");
          await page.getByTestId("open-tab-confirm-open").tap();
          doom = await opened;
          await follow(doom);
          await readyDoomOnPhone(doom);
          await focus(doom.locator(".rhc-pad"));
          // The title plays a demo; Esc opens the main menu over it.
          await mainMenuOnPad(doom);

          await cue("Enter on the pad");
          await newGameOnPad(doom);
          await focus(null);

          await cue("The disc walks and turns");
          await doomRouteOnPad(doom, 0, 4);
        },
        PHONE_CAMERA,
      );
      if (doom) await doom.close();
      await page.bringToFront();
      await page.getByTestId("solo-session-end").tap();
      await ctx.close();
    } finally {
      await phone.close();
    }
  });

  test("06 back in the chat", async () => {
    const shot = shotFor(6);
    const chat = await viewerChat();
    await inChannel(chat, ROOM);
    const card = viewer.locator('[data-testid^="arcade-play-card-"]').last();
    if (!(await card.isVisible())) {
      // Filmed alone: kestrel starts the game off camera, for Pixel to say so.
      await viewer.getByTestId("game-channel-play").click();
      const doom = await startDoom(viewer, viewerCtx, { at: "title" });
      await closeDoom(viewer, doom);
      await inChannel(chat, ROOM);
    }
    await expect(card).toContainText(`${NICK} started the game`);

    await film(viewer, shot, async ({ cue, focus }) => {
      await focus(viewer.getByTestId("game-channel-bar"));

      await cue("where DOOM players hang out");
      // The room's talk: the cast's lines above Pixel's card.
      const talk = viewer.getByText(ROOM_TALK[1].says).first();
      await talk.scrollIntoViewIfNeeded();
      await focus(talk);

      await cue("tells the room");
      await card.scrollIntoViewIfNeeded();
      await focus(card);

      await cue("Then there's the Arcade channel");
      await chat.switchToTab(FEED);
      const feedCard = viewer
        .locator('[data-testid^="arcade-play-card-"]')
        .last();
      await expect(feedCard.getByTestId("arcade-play-channel")).toHaveText(
        ROOM,
      );
      await focus(feedCard);

      await cue("a link into that game's own room");
      await focus(feedCard.getByTestId("arcade-play-channel"));

      await cue("Play it free");
      await focus(null);
    });
  });
});
