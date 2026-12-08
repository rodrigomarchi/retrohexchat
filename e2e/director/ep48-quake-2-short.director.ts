/**
 * EP48 Short — the Quake II demo. Script: ../retro_hex_chat_videos/episodes/48-quake-2-short/script.md.
 * The shape is EP38's Short (`arcade-short.ts`); this is the game and #lobby's talk.
 */
import { QUAKE2 } from "./arcade";
import { arcadeShort } from "./arcade-short";

arcadeShort({
  name: "EP48 Short Quake II on a phone",
  game: QUAKE2,
  earlier: [
    { by: "bytebard", says: "anyone else still have a 56k modem somewhere?" },
    { by: "dialup_dan", says: "mine is next to the zip drive 😄" },
    { by: "lumen", says: "the arcade has the Quake II demo" },
    { by: "bytebard", says: "the one from the magazine discs?" },
  ],
  lively: {
    by: "lumen",
    says: "landing on Stroggos on the train again? 🎮",
    then: 0,
  },
  steps: 3,
});
