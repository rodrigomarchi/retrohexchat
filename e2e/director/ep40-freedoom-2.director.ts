/**
 * EP40 — Freedoom: Phase 2. Script: ../retro_hex_chat_videos/episodes/40-freedoom-2/script.md.
 * The shape is EP38's (`arcade-episode.ts`); this is the game and its words.
 */
import { FREEDOOM_2 } from "./arcade";
import { arcadeEpisode } from "./arcade-episode";

arcadeEpisode({
  name: "EP40 Freedoom: Phase 2",
  game: FREEDOOM_2,
  room: "#freedoom2",
  roomTopic:
    "Freedoom: Phase 2, thirty-two free levels — bring the double-barrel",
  roomTalk: [
    { by: "lumen", says: "that double-barrelled shotgun feels so good" },
    { by: "bytebard", says: "thirty-two levels and every one is new art" },
    { by: "m0dem", says: "playing it on the bus, the pad works" },
    { by: "nova", says: "ultra-violence or it doesn't count 😄" },
  ],
  feedTalk: [{ by: "lumen", says: "Phase 2 after dinner?" }],
  cues: {
    coldOpen: ["inside a chat app", "free to share"],
    sheet: {
      card: "card opens its sheet",
      about: "When id Software freed",
      keys: "the Freedoom project has been making",
      end: "thirty-two levels, and a double-barrelled",
    },
    desktop: {
      menu: "Escape opens the menu",
      walk: "W walks forward",
      end: "Thirty-two levels in all",
    },
    phone: { menu: "Enter on the pad" },
    talk: "where its players hang out",
  },
});
