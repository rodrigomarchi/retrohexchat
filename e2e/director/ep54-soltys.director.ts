/**
 * EP54 — Soltys. Script: ../retro_hex_chat_videos/episodes/54-soltys/script.md.
 * The shape is EP38's (`arcade-episode.ts`); this is the game and its words.
 */
import { SOLTYS } from "./arcade";
import { arcadeEpisode } from "./arcade-episode";

arcadeEpisode({
  name: "EP54 Soltys",
  game: SOLTYS,
  room: "#scummvm-soltys",
  roomTopic: "Sołtys: LK Avalon's 1995 village comedy, free, in your browser",
  roomTalk: [
    { by: "lumen", says: "the chief's wife has the best lines 😄" },
    { by: "bytebard", says: "where did Leon run off to? anyone?" },
    { by: "m0dem", says: "on my phone, Action and a tap opens the shed" },
    { by: "nova", says: "those painted backgrounds are lovely" },
  ],
  feedTalk: [{ by: "lumen", says: "who's up for some Sołtys?" }],
  cues: {
    coldOpen: ["inside a chat app", "A comedy from Poland"],
    sheet: {
      card: "card opens its sheet",
      about: "LK Avalon made it",
      keys: "You are the sołtys",
      end: "bring him back",
    },
    desktop: {
      menu: "It loads its data first",
      walk: "A left click on the shed's door",
      end: "A right click on it",
    },
    phone: {
      menu: "A tap on the picture is a click",
      play: "Tap the shed's door",
    },
    talk: "where its players hang out",
  },
});
