/**
 * EP50 — Drascula: The Vampire Strikes Back. Script: ../retro_hex_chat_videos/episodes/50-drascula/script.md.
 * The shape is EP38's (`arcade-episode.ts`); this is the game and its words.
 */
import { DRASCULA } from "./arcade";
import { arcadeEpisode } from "./arcade-episode";

arcadeEpisode({
  name: "EP50 Drascula",
  game: DRASCULA,
  room: "#scummvm-drascula",
  roomTopic:
    "Drascula: Alcachofa Soft's 1996 comic adventure, free, in your browser",
  roomTalk: [
    { by: "lumen", says: "the tavern piano player never stops 😄" },
    { by: "bytebard", says: "how do I get past the bartender? anyone?" },
    { by: "m0dem", says: "on my phone, Action then a tap opens the verbs" },
    { by: "nova", says: "Igor and the Count crack me up 🎮" },
  ],
  feedTalk: [{ by: "lumen", says: "who's up for some Drascula?" }],
  cues: {
    coldOpen: ["inside a chat app", "A Spanish adventure by Alcachofa"],
    sheet: {
      card: "card opens its sheet",
      about: "Alcachofa Soft made it",
      keys: "You are John Hacker",
      end: "He doesn't know",
    },
    desktop: {
      menu: "Escape skips it",
      walk: "A right click opens the verbs",
      end: "A left click walks him",
    },
    phone: {
      menu: "A tap on the picture is a click",
      play: "Action and a tap open",
    },
    talk: "where its players hang out",
  },
});
