/**
 * EP52 — Flight of the Amazon Queen. Script: ../retro_hex_chat_videos/episodes/52-flight-of-the-amazon-queen/script.md.
 * The shape is EP38's (`arcade-episode.ts`); this is the game and its words.
 */
import { FOTAQ } from "./arcade";
import { arcadeEpisode } from "./arcade-episode";

arcadeEpisode({
  name: "EP52 Flight of the Amazon Queen",
  game: FOTAQ,
  room: "#scummvm-fotaq",
  roomTopic:
    "Flight of the Amazon Queen: the 1995 jungle comedy, free, in your browser",
  roomTalk: [
    { by: "lumen", says: "Joe's one-liners never get old 😄" },
    { by: "bytebard", says: "how do I get out of the hotel room? anyone?" },
    { by: "m0dem", says: "on my phone, the verbs are right under the picture" },
    { by: "nova", says: "that soundtrack takes me back 🎵" },
  ],
  feedTalk: [{ by: "lumen", says: "who's up for some Amazon Queen?" }],
  cues: {
    coldOpen: ["inside a chat app", "A jungle comedy"],
    sheet: {
      card: "card opens its sheet",
      about: "John Passfield and Steve Stamatiadis made it",
      keys: "You are Joe King",
      end: "a ray that turns",
    },
    desktop: {
      menu: "It loads its data first",
      walk: "A left click walks",
      end: "Pick Look at",
    },
    phone: {
      menu: "A tap on the picture is a click",
      play: "Tap the floor",
    },
    talk: "where its players hang out",
  },
});
