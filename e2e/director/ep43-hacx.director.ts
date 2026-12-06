/**
 * EP43 — HacX. Script: ../retro_hex_chat_videos/episodes/43-hacx/script.md.
 * The shape is EP38's (`arcade-episode.ts`); this is the game and its words.
 */
import { HACX } from "./arcade";
import { arcadeEpisode } from "./arcade-episode";

arcadeEpisode({
  name: "EP43 HacX",
  game: HACX,
  room: "#hacx",
  roomTopic: "HacX: Twitch 'n Kill, 1997: cyberpunk on DOOM's engine",
  roomTalk: [
    { by: "lumen", says: "the Photon 'Zooka is still my favourite" },
    { by: "bytebard", says: "found the secret room behind the server racks!" },
    { by: "m0dem", says: "hacking on my phone at lunch, the pad works" },
    { by: "nova", says: "can you handle it, hacker? 😎" },
  ],
  feedTalk: [{ by: "lumen", says: "who's up for some HacX?" }],
  cues: {
    coldOpen: ["inside a chat app", "now its makers give it away"],
    sheet: {
      card: "card opens its sheet",
      about: "Banjo Software made HacX",
      keys: "set in the near future",
      end: "Twenty-one levels",
    },
    desktop: {
      menu: "Escape opens the menu",
      walk: "W walks forward",
      end: "It plays like DOOM",
    },
    phone: { menu: "Enter on the pad" },
    talk: "where its players hang out",
  },
});
