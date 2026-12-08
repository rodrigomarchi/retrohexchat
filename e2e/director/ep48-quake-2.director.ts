/**
 * EP48 — the Quake II demo. Script: ../retro_hex_chat_videos/episodes/48-quake-2/script.md.
 * The shape is EP38's (`arcade-episode.ts`); this is the game and its words.
 */
import { QUAKE2 } from "./arcade";
import { arcadeEpisode } from "./arcade-episode";

arcadeEpisode({
  name: "EP48 Quake II",
  game: QUAKE2,
  room: "#quake2-shareware",
  roomTopic: "Quake II Demo: three levels against the Strogg, in your browser",
  roomTalk: [
    { by: "lumen", says: "Outer Base sounds exactly like I remember" },
    { by: "bytebard", says: "found the secret in Installation today" },
    { by: "m0dem", says: "Quake II on my phone, with the pad 😅" },
    { by: "nova", says: "who's up for a run to Comm Center? 🎮" },
  ],
  feedTalk: [{ by: "lumen", says: "who's up for some Quake II?" }],
  cues: {
    coldOpen: ["inside a chat app", "its first three levels"],
    sheet: {
      card: "card opens its sheet",
      about: "id Software made",
      keys: "Outer Base",
      end: "last of your squad",
    },
    desktop: {
      menu: "Escape opens the menu",
      walk: "You land in Outer Base",
      end: "W walks forward",
    },
    phone: { menu: "Escape and Enter on the pad" },
    talk: "where its players hang out",
  },
});
