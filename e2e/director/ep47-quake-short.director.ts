/**
 * EP47 Short — Quake. Script: ../retro_hex_chat_videos/episodes/47-quake-short/script.md.
 * The shape is EP38's Short (`arcade-short.ts`); this is the game and #lobby's talk.
 */
import { QUAKE } from "./arcade";
import { arcadeShort } from "./arcade-short";

arcadeShort({
  name: "EP47 Short Quake on a phone",
  game: QUAKE,
  earlier: [
    { by: "bytebard", says: "anyone else still have a 56k modem somewhere?" },
    { by: "dialup_dan", says: "mine is next to the zip drive 😄" },
    { by: "lumen", says: "the arcade has Quake's shareware episode" },
    { by: "bytebard", says: "the 1996 one? the Slipgate Complex?" },
  ],
  lively: {
    by: "lumen",
    says: "fragging on the train again? 🎮",
    then: 0,
  },
  steps: 3,
});
