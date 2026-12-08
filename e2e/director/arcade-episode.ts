/**
 * An arcade episode, as EP38 (DOOM) set its shape: the game in play (scene 0),
 * its sheet in the Arcade (1), played on a desktop (4) and on a phone (5), and
 * its room and #arcade in the chat (6). Scenes 2 and 3 are diagrams compose
 * draws, with no take. An episode is this shape with its game, its room's talk
 * and the words of its own narration to act on (`ArcadeEpisode`).
 *
 * kestrel plays. The phone scene launches a browser of its own for
 * `PHONE_CAMERA`; the edit stands its takes in the desktop frame. Every scene
 * is filmable alone: each sets up off camera what it needs — the game's data
 * cached, the Arcade closed with no session in progress, the room's card of
 * kestrel's start.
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
  DOWNLOAD_MS,
  DoomEngineGame,
  mainMenuOnPad,
  levelStarts,
  newGameFromTitle,
  newGameOnPad,
  openArcade,
  previewGame,
  readyDoom,
  readyDoomOnPhone,
  resetArcade,
  routeOnPad,
  shootersFolder,
  startGame,
  titleUrl,
  walkRoute,
  warmDoom,
} from "./arcade";
import { cameraLaunchArgs, PHONE_CAMERA } from "./camera";
import { Cast, Line } from "./cast";
import { cameraContext, film, restCursor, shotFor, turnTipsOff } from "./shots";

export type ArcadeEpisode = {
  /** The describe's name: "EP39 Freedoom: Phase 1". */
  name: string;
  game: DoomEngineGame;
  /** The game's room: "#freedoom1". */
  room: string;
  roomTopic: string;
  /** What the cast says in the room before the camera arrives; line 2 is shown on film. */
  roomTalk: Line[];
  /** A line in #arcade before the camera arrives. */
  feedTalk: Line[];
  /** Words of the narration each action waits for, scene by scene. */
  cues: {
    /** Scene 0: two sentences between three stretches of the walk. */
    coldOpen: [string, string];
    /** Scene 1: the card picked, then About, then the keys, then the last sentence. */
    sheet: { card: string; about: string; keys: string; end: string };
    /** Scene 4: into the game (the menus, or none), the walk, the last sentence. */
    desktop: { menu: string; walk: string; end: string };
    /** Scene 5: into the game on the pad. */
    phone: {
      menu: string;
      /** The sentence the play starts on (default: the d-pad's). */
      play?: string;
    };
    /** Scene 6: the sentence about the room's talk. */
    talk: string;
  };
};

const NICK = "kestrel";
const PASSWORD = "retro1998";
const FEED = "#arcade";
const FEED_TOPIC = "Every arcade game started here, as it happens";
// nova provisions the rooms, so she founds them; the rest drop in to talk.
const CAST = ["nova", "lumen", "bytebard", "m0dem"];

export function arcadeEpisode(episode: ArcadeEpisode) {
  const { game, room, cues } = episode;
  // The desktop scene walks from where the menus lead.
  const desktopRoute = game.titleRoute ?? game.route;
  const half = game.desktopSplit ?? Math.ceil(desktopRoute.length / 2);

  test.describe.configure({ mode: "serial" });

  test.describe(episode.name, () => {
    let cast: Cast;
    let viewerCtx: BrowserContext;
    let viewer: Page;

    test.beforeAll(async ({ browser }) => {
      // The set-up loads the game's data once, off camera: up to DOWNLOAD_MS.
      test.setTimeout(DOWNLOAD_MS + 6 * 60_000);
      cast = await Cast.assemble(browser, CAST, PASSWORD);
      const response = await cast
        .member("nova")
        .page.request.post("/api/e2e/arcade-rooms", {
          data: { game_id: game.id, founder: "nova" },
        });
      expect(response.ok(), await response.text()).toBeTruthy();
      for (const nick of CAST) {
        // Each join opens its tab and redraws the input: wait for it before
        // the next command, or the next line is typed into a box being replaced.
        for (const channel of [FEED, room]) {
          await cast.command(nick, `/join ${channel}`);
          await cast.member(nick).chat.expectTabVisible(channel);
          await cast.member(nick).chat.switchToTab(channel);
        }
      }
      // nova founded the room: she gives it a topic, as an owner does.
      await cast.member("nova").chat.switchToTab(room);
      await cast.command("nova", `/topic ${episode.roomTopic}`);
      await cast.play(episode.roomTalk);
      await cast.member("nova").chat.switchToTab(FEED);
      await cast.command("nova", `/topic ${FEED_TOPIC}`);

      viewerCtx = await cameraContext(browser, NICK);
      viewer = await viewerCtx.newPage();
      const chat = await viewerChat();
      // The game's data in the cache, so Play opens it quickly on camera.
      await warmDoom(viewerCtx, titleUrl(game), game);
      for (const channel of [room, FEED]) {
        await chat.sendMessage(`/join ${channel}`);
        await chat.expectTabVisible(channel);
      }
      await chat.switchToTab(FEED);
      await cast.play(episode.feedTalk);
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
     * Off camera, on a phone: the channel's lines in view. The conversations
     * and the people are drawers over the chat, and one opens on its own after
     * a join.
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
      await resetArcade(viewer, chat, game);
      await chat.switchToTab(channel);
      await restCursor(viewer);
    }

    test("00 cold open", async () => {
      const shot = shotFor(0);
      const chat = await viewerChat();
      // Off camera: the game already on its first map, from the Arcade's Play.
      await resetArcade(viewer, chat, game);
      await openArcade(viewer, chat, game);
      await previewGame(viewer, game);
      const tab = await startGame(viewer, viewerCtx, game);
      // A tab behind another gets no animation frames: its game stands still.
      await tab.bringToFront();
      await readyDoom(tab, game);
      // A game no argument sends to a map (Wolfenstein 3D) goes through its
      // menus here, off camera; FreeDM has none and starts on its own.
      if (!game.warp && game.menu.length > 0) {
        const level = levelStarts(tab, game);
        await newGameFromTitle(tab, game);
        await level;
      }
      const walk = game.coldOpenRoute ?? game.route;
      const third = Math.ceil(walk.length / 3);
      const [first, second] = game.coldOpenSplit ?? [third, 2 * third];
      try {
        await film(tab, shot, async ({ cue }) => {
          await walkRoute(tab, game, 0, first, walk);
          await cue(cues.coldOpen[0]);
          await walkRoute(tab, game, first, second, walk);
          await cue(cues.coldOpen[1]);
          await walkRoute(tab, game, second, walk.length, walk);
        });
      } finally {
        await viewer.bringToFront();
        await closeDoom(viewer, tab);
        await resetArcade(viewer, chat, game);
      }
    });

    test("01 the game", async () => {
      const shot = shotFor(1);
      const chat = await viewerChat();
      await inChannel(chat, FEED);
      try {
        await film(viewer, shot, async ({ cue, pace, focus }) => {
          await openArcade(viewer, chat, game);
          await focus(shootersFolder(viewer, game));
          await restCursor(viewer);

          await cue(cues.sheet.card);
          await previewGame(viewer, game);
          await restCursor(viewer);
          const preview = viewer.getByTestId("arcade-game-preview");
          await focus(preview);

          await cue(cues.sheet.about);
          await focus(
            preview.locator("fieldset").filter({
              has: viewer.locator("legend", { hasText: /^About$/ }),
            }),
          );

          await cue(cues.sheet.keys);
          await pace(2500);
          await preview.getByTestId("game-controls").scrollIntoViewIfNeeded();
          await focus(preview.getByTestId("game-controls"));

          await cue(cues.sheet.end);
          await focus(null);
        });
      } finally {
        await resetArcade(viewer, chat, game);
      }
    });

    test("04 on a desktop", async () => {
      const shot = shotFor(4);
      const chat = await viewerChat();
      await inChannel(chat, FEED);
      // Off camera: the Arcade open on the game's sheet, where scene 1 left it.
      await openArcade(viewer, chat, game);
      await previewGame(viewer, game);
      await restCursor(viewer);
      let tab: Page | undefined;
      try {
        await film(viewer, shot, async ({ cue, follow, pace }) => {
          // The sheet first, as the sentence says; then Play now.
          await pace(1100);
          await viewer.getByTestId(`solo-game-start-${game.id}`).click();
          const confirm = viewer.getByTestId("open-tab-confirm-open");
          await expect(confirm).toBeVisible();
          await pace(900);
          // The game loads slowly: it starts on the sentence before its own.
          const opened = viewerCtx.waitForEvent("page");
          await confirm.click();
          tab = await opened;

          await cue("a tab of its own");
          await follow(tab);
          await readyDoom(tab, game);

          await cue(cues.desktop.menu);
          const level = levelStarts(tab, game);
          await newGameFromTitle(tab, game);
          await level;

          await cue(cues.desktop.walk);
          await walkRoute(tab, game, 0, half, desktopRoute);

          await cue(cues.desktop.end);
          await walkRoute(tab, game, half, desktopRoute.length, desktopRoute);
        });
      } finally {
        await viewer.bringToFront();
        if (tab) await closeDoom(viewer, tab);
        await resetArcade(viewer, chat, game);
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
        await chat.switchToTab(room);
        await drawersShut(page);
        await warmDoom(ctx, titleUrl(game), game);
        await page.bringToFront();

        let tab: Page | undefined;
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
            await page
              .getByTestId(`start-menu-folder-arcade-${game.category ?? "fps"}`)
              .tap();
            await pace(250);
            await page.getByTestId(`start-menu-item-game-${game.id}`).tap();
            await expect(page.getByTestId("arcade-game-preview")).toBeVisible();

            await cue("nothing to install");
            await page.getByTestId(`solo-game-start-${game.id}`).tap();
            const opened = ctx.waitForEvent("page");
            await page.getByTestId("open-tab-confirm-open").tap();
            tab = await opened;
            await follow(tab);
            await readyDoomOnPhone(tab, game);
            await focus(tab.locator(".rhc-pad"));
            // A title plays a demo; Esc opens the main menu over it.
            await mainMenuOnPad(tab, game);

            await cue(cues.phone.menu);
            const level = levelStarts(tab, game);
            await newGameOnPad(tab, game);
            await level;
            await focus(null);

            await cue(cues.phone.play ?? "The disc walks and turns");
            // Touches are slower than keys: three steps fill the sentence.
            await routeOnPad(tab, game, 0, 3);
          },
          PHONE_CAMERA,
        );
        if (tab) await tab.close();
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
      await inChannel(chat, room);
      const card = viewer.locator('[data-testid^="arcade-play-card-"]').last();
      if (!(await card.isVisible())) {
        // Filmed alone: kestrel starts the game off camera, for Pixel to say so.
        await viewer.getByTestId("game-channel-play").click();
        const tab = await startGame(viewer, viewerCtx, game, { at: "title" });
        await closeDoom(viewer, tab);
        await inChannel(chat, room);
      }
      await expect(card).toContainText(`${NICK} started the game`);

      await film(viewer, shot, async ({ cue, focus }) => {
        await focus(viewer.getByTestId("game-channel-bar"));

        await cue(cues.talk);
        // The room's talk: the cast's lines above Pixel's card.
        const talk = viewer.getByText(episode.roomTalk[1].says).first();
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
          room,
        );
        await focus(feedCard);

        await cue("a link into that game's own room");
        await focus(feedCard.getByTestId("arcade-play-channel"));

        await cue("Play it free");
        await focus(null);
      });
    });
  });
}
