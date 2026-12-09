/**
 * EP53 — Lure of the Temptress. Script: ../retro_hex_chat_videos/episodes/53-lure-of-the-temptress/script.md.
 * The shape is EP38's (`arcade-episode.ts`); this is the game and its words.
 */
import { LURE } from "./arcade";
import { arcadeEpisode } from "./arcade-episode";

arcadeEpisode({
  name: "EP53 Lure of the Temptress",
  game: LURE,
  room: "#scummvm-lure",
  roomTopic:
    "Lure of the Temptress: Revolution's 1992 adventure, free, in your browser",
  roomTalk: [
    { by: "lumen", says: "Ratpouch is the best sidekick ever 😄" },
    { by: "bytebard", says: "how do I get out of the cell? anyone?" },
    { by: "m0dem", says: "on my phone, the two arrows move the menus" },
    { by: "nova", says: "the people walk around town on their own, love it" },
  ],
  feedTalk: [{ by: "lumen", says: "who's up for some Lure of the Temptress?" }],
  cues: {
    coldOpen: ["inside a chat app", "The very first game"],
    sheet: {
      card: "card opens its sheet",
      about: "Revolution Software made it in Hull",
      keys: "You are Diermot",
      end: "monsters for hire",
    },
    desktop: {
      menu: "It loads its data first",
      walk: "A left click on a thing",
      end: "A right click opens a menu",
    },
    phone: {
      menu: "In the cell, a tap on the picture",
      play: "Action, then a tap on the floor",
    },
    talk: "where its players hang out",
  },
});
