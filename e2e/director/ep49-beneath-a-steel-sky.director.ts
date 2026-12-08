/**
 * EP49 — Beneath a Steel Sky. Script: ../retro_hex_chat_videos/episodes/49-beneath-a-steel-sky/script.md.
 * The shape is EP38's (`arcade-episode.ts`); this is the game and its words.
 */
import { STEEL_SKY } from "./arcade";
import { arcadeEpisode } from "./arcade-episode";

arcadeEpisode({
  name: "EP49 Beneath a Steel Sky",
  game: STEEL_SKY,
  room: "#scummvm-bass",
  roomTopic:
    "Beneath a Steel Sky: Revolution's 1994 adventure, free, in your browser",
  roomTalk: [
    { by: "lumen", says: "Joey's jokes still get me every time" },
    { by: "bytebard", says: "stuck on the walkway again, anyone? 😅" },
    { by: "m0dem", says: "playing it on my phone, the Action button helps" },
    { by: "nova", says: "that comic-book intro is still gorgeous 🎮" },
  ],
  feedTalk: [{ by: "lumen", says: "who's up for some Beneath a Steel Sky?" }],
  cues: {
    coldOpen: ["inside a chat app", "drawn with Dave Gibbons"],
    sheet: {
      card: "card opens its sheet",
      about: "Revolution Software made it",
      keys: "You are Robert Foster",
      end: "Dave Gibbons, who co-created",
    },
    desktop: {
      menu: "Escape skips it",
      walk: "A left click walks",
      end: "A right click uses",
    },
    phone: {
      menu: "A tap on the picture is a click",
      play: "Tap, then Action",
    },
    talk: "where its players hang out",
  },
});
