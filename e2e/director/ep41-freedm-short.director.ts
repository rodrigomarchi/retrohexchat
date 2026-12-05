/**
 * EP41 Short — FreeDM. Script: ../retro_hex_chat_videos/episodes/41-freedm-short/script.md.
 * The shape is EP38's Short (`arcade-short.ts`); this is the game and #lobby's talk.
 */
import { FREEDM } from "./arcade";
import { arcadeShort } from "./arcade-short";

arcadeShort({
  name: "EP41 Short FreeDM on a phone",
  game: FREEDM,
  earlier: [
    { by: "bytebard", says: "anyone else still have a 56k modem somewhere?" },
    { by: "dialup_dan", says: "mine is next to the zip drive 😄" },
    { by: "lumen", says: "the arcade has the whole Freedoom project now" },
    { by: "bytebard", says: "all of it free? nice" },
  ],
  lively: { by: "lumen", says: "practising in FreeDM again? 🔫", then: 0 },
  steps: 3,
});
