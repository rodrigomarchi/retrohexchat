/**
 * EP46 — Wolfenstein 3D. Script: ../retro_hex_chat_videos/episodes/46-wolfenstein-3d/script.md.
 * The shape is EP38's (`arcade-episode.ts`); this is the game and its words.
 */
import { WOLFENSTEIN_3D } from "./arcade";
import { arcadeEpisode } from "./arcade-episode";

arcadeEpisode({
  name: "EP46 Wolfenstein 3D",
  game: WOLFENSTEIN_3D,
  room: "#wolfenstein-3d",
  roomTopic: "Wolfenstein 3D: the 1992 shareware episode, in your browser",
  roomTalk: [
    { by: "lumen", says: "found the push wall on floor 1 at last" },
    { by: "bytebard", says: "who else hears that door sound in their sleep" },
    { by: "m0dem", says: "Hans Grösse on my phone, with the pad 😅" },
    { by: "nova", says: "best score so far? 🎮" },
  ],
  feedTalk: [{ by: "lumen", says: "who's up for some Wolfenstein?" }],
  cues: {
    coldOpen: ["inside a chat app", "put first-person shooters on the map"],
    sheet: {
      card: "card opens its sheet",
      about: "id Software made it",
      keys: "breaking out of Castle Wolfenstein",
      end: "ten floors",
    },
    desktop: {
      menu: "Escape opens the menu",
      walk: "in your cell",
      end: "The up arrow walks",
    },
    phone: { menu: "Escape and Enter on the pad" },
    talk: "where its players hang out",
  },
});
