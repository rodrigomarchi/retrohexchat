/**
 * EP47 — Quake. Script: ../retro_hex_chat_videos/episodes/47-quake/script.md.
 * The shape is EP38's (`arcade-episode.ts`); this is the game and its words.
 */
import { QUAKE } from "./arcade";
import { arcadeEpisode } from "./arcade-episode";

arcadeEpisode({
  name: "EP47 Quake",
  game: QUAKE,
  room: "#quake-shareware",
  roomTopic: "Quake: the 1996 shareware episode, in your browser",
  roomTalk: [
    { by: "lumen", says: "that first slipgate still gives me chills" },
    { by: "bytebard", says: "found the secret level in episode 1 at last" },
    { by: "m0dem", says: "Quake on my phone, with the pad 😅" },
    { by: "nova", says: "who's up for a run through the Slipgate Complex? 🎮" },
  ],
  feedTalk: [{ by: "lumen", says: "who's up for some Quake?" }],
  cues: {
    coldOpen: ["inside a chat app", "made by id Software"],
    sheet: {
      card: "card opens its sheet",
      about: "id Software released",
      keys: "seven levels and a secret one",
      end: "Chthon",
    },
    desktop: {
      menu: "Escape opens the menu",
      walk: "a hall",
      end: "W walks forward",
    },
    phone: { menu: "Escape and Enter on the pad" },
    talk: "where its players hang out",
  },
});
