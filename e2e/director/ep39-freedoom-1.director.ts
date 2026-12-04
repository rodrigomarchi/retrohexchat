/**
 * EP39 — Freedoom: Phase 1. Script: ../retro_hex_chat_videos/episodes/39-freedoom-1/script.md.
 * The shape is EP38's (`arcade-episode.ts`); this is the game and its words.
 */
import { FREEDOOM_1 } from "./arcade";
import { arcadeEpisode } from "./arcade-episode";

arcadeEpisode({
  name: "EP39 Freedoom: Phase 1",
  game: FREEDOOM_1,
  room: "#freedoom1",
  roomTopic: "Freedoom: Phase 1, four free episodes — BSD all the way down",
  roomTalk: [
    { by: "lumen", says: "the new monster designs grow on you fast" },
    {
      by: "bytebard",
      says: "every texture in here was drawn from scratch, wild",
    },
    { by: "m0dem", says: "playing it on my phone at lunch, the pad works" },
    { by: "nova", says: "ultra-violence or it doesn't count 😄" },
  ],
  feedTalk: [{ by: "lumen", says: "Freedoom tonight, anyone?" }],
  cues: {
    coldOpen: ["inside a chat app", "free to share"],
    sheet: {
      card: "card opens its sheet",
      about: "When id Software freed",
      keys: "the Freedoom project has been making",
      end: "four episodes and thirty-six levels",
    },
    desktop: {
      menu: "Escape opens the menu",
      walk: "W walks forward",
      end: "Thirty-six levels wait",
    },
    phone: { menu: "Enter on the pad" },
    talk: "where its players hang out",
  },
});
