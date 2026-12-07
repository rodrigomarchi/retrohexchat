/**
 * EP45 — LibreQuake. Script: ../retro_hex_chat_videos/episodes/45-librequake/script.md.
 * The shape is EP38's (`arcade-episode.ts`); this is the game and its words.
 */
import { LIBREQUAKE } from "./arcade";
import { arcadeEpisode } from "./arcade-episode";

arcadeEpisode({
  name: "EP45 LibreQuake",
  game: LIBREQUAKE,
  room: "#librequake",
  roomTopic:
    "LibreQuake: a whole Quake-style game, free to share, in your browser",
  roomTalk: [
    { by: "lumen", says: "the hall of portals still gets me every time" },
    { by: "bytebard", says: "found a secret in Dirge of the Depths!" },
    { by: "m0dem", says: "playing episode 2 on my phone, the pad works" },
    { by: "nova", says: "can't wait for the next release 🎮" },
  ],
  feedTalk: [{ by: "lumen", says: "who's up for some LibreQuake?" }],
  cues: {
    coldOpen: ["inside a chat app", "Every level, monster"],
    sheet: {
      card: "card opens its sheet",
      about: "When id Software freed",
      keys: "a community of volunteers",
      end: "still in beta",
    },
    desktop: {
      menu: "Its menu is already open",
      walk: "hall of portals",
      end: "W walks forward",
    },
    phone: { menu: "Enter on the pad" },
    talk: "where its players hang out",
  },
});
