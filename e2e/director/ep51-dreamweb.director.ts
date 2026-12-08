/**
 * EP51 — Dreamweb. Script: ../retro_hex_chat_videos/episodes/51-dreamweb/script.md.
 * The shape is EP38's (`arcade-episode.ts`); this is the game and its words.
 */
import { DREAMWEB } from "./arcade";
import { arcadeEpisode } from "./arcade-episode";

arcadeEpisode({
  name: "EP51 Dreamweb",
  game: DREAMWEB,
  room: "#scummvm-dreamweb",
  roomTopic:
    "Dreamweb: Creative Reality's 1994 adventure, free, in your browser",
  roomTalk: [
    { by: "lumen", says: "that keepers intro still gives me chills" },
    { by: "bytebard", says: "what was the network password again? 😅" },
    {
      by: "m0dem",
      says: "on my phone, Keys opens the keyboard for the computers",
    },
    { by: "nova", says: "the soundtrack is so good 🎧" },
  ],
  feedTalk: [{ by: "lumen", says: "who's up for some Dreamweb?" }],
  cues: {
    coldOpen: ["inside a chat app", "A top-down story by Creative Reality"],
    sheet: {
      card: "card opens its sheet",
      about: "Creative Reality made it",
      keys: "You are Ryan",
      end: "rated fifteen",
    },
    desktop: {
      menu: "Escape skips it",
      walk: "A left click walks",
      end: "the box in the corner",
    },
    phone: {
      menu: "A tap on the picture is a click",
      play: "Tap something in the room",
    },
    talk: "where its players hang out",
  },
});
