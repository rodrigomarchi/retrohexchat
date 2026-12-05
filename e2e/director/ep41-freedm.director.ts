/**
 * EP41 — FreeDM. Script: ../retro_hex_chat_videos/episodes/41-freedm/script.md.
 * The shape is EP38's (`arcade-episode.ts`); this is the game and its words.
 */
import { FREEDM } from "./arcade";
import { arcadeEpisode } from "./arcade-episode";

arcadeEpisode({
  name: "EP41 FreeDM",
  game: FREEDM,
  room: "#freedm",
  roomTopic:
    "FreeDM: thirty-two free arenas — no monsters, just you and the weapons",
  roomTalk: [
    { by: "lumen", says: "no monsters, just me and the rocket launcher" },
    { by: "bytebard", says: "MAP01 is perfect for learning to strafe-run" },
    {
      by: "m0dem",
      says: "practising circle-strafes on my phone, the pad works",
    },
    { by: "nova", says: "the arenas look great for a free project 😄" },
  ],
  feedTalk: [{ by: "lumen", says: "who's practising in FreeDM tonight?" }],
  cues: {
    coldOpen: ["inside a chat app", "free to share"],
    sheet: {
      card: "card opens its sheet",
      about: "FreeDM comes from the Freedoom project",
      keys: "made for deathmatch",
      end: "That makes them arenas to explore",
    },
    desktop: {
      menu: "There's no menu",
      walk: "W walks forward",
      end: "a good place to learn",
    },
    phone: { menu: "already in the first arena" },
    talk: "where its players hang out",
  },
});
