/**
 * EP44 — REKKR. Script: ../retro_hex_chat_videos/episodes/44-rekkr/script.md.
 * The shape is EP38's (`arcade-episode.ts`); this is the game and its words.
 */
import { REKKR } from "./arcade";
import { arcadeEpisode } from "./arcade-episode";

arcadeEpisode({
  name: "EP44 REKKR",
  game: REKKR,
  room: "#rekkr",
  roomTopic: "REKKR, 2018: a Viking world drawn by hand on DOOM's engine",
  roomTalk: [
    { by: "lumen", says: "the axe is still my favourite, no ammo needed" },
    { by: "bytebard", says: "found a secret behind the ship's mast!" },
    { by: "m0dem", says: "sailing on my phone at lunch, the pad works" },
    { by: "nova", says: "every pixel drawn by hand, unreal ⚔️" },
  ],
  feedTalk: [{ by: "lumen", says: "who's up for some REKKR?" }],
  cues: {
    coldOpen: ["inside a chat app", "Its maker gave it away"],
    sheet: {
      card: "card opens its sheet",
      about: "known as Revae",
      keys: "Every picture, sound and level is new",
      end: "Thirty-six levels in four episodes",
    },
    desktop: {
      menu: "Escape opens the menu",
      walk: "W walks forward",
      end: "Every wall, beast and weapon",
    },
    phone: { menu: "Enter on the pad" },
    talk: "where its players hang out",
  },
});
