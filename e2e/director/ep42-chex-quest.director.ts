/**
 * EP42 — Chex Quest. Script: ../retro_hex_chat_videos/episodes/42-chex-quest/script.md.
 * The shape is EP38's (`arcade-episode.ts`); this is the game and its words.
 */
import { CHEX_QUEST } from "./arcade";
import { arcadeEpisode } from "./arcade-episode";

arcadeEpisode({
  name: "EP42 Chex Quest",
  game: CHEX_QUEST,
  room: "#chex-quest",
  roomTopic: "Chex Quest, 1996: the game that came in the cereal box",
  roomTalk: [
    { by: "lumen", says: "I still have the CD from the cereal box somewhere" },
    { by: "bytebard", says: "the Flemoids are way scarier than I remembered" },
    { by: "m0dem", says: "zorching on my phone at lunch, the pad works" },
    { by: "nova", says: "five levels, no excuses 😄" },
  ],
  feedTalk: [{ by: "lumen", says: "who's up for some Chex Quest?" }],
  cues: {
    coldOpen: ["inside a chat app", "always meant to be free"],
    sheet: {
      card: "card opens its sheet",
      about: "Ralston put Chex Quest on a CD",
      keys: "you zap slimy Flemoids",
      end: "Five levels, made for kids",
    },
    desktop: {
      menu: "Escape opens the menu",
      walk: "W walks forward",
      end: "every Flemoid sent home",
    },
    phone: { menu: "Enter on the pad" },
    talk: "where its players hang out",
  },
});
