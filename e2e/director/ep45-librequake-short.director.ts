/**
 * EP45 Short — LibreQuake. Script: ../retro_hex_chat_videos/episodes/45-librequake-short/script.md.
 * The shape is EP38's Short (`arcade-short.ts`); this is the game and #lobby's talk.
 */
import { LIBREQUAKE } from "./arcade";
import { arcadeShort } from "./arcade-short";

arcadeShort({
  name: "EP45 Short LibreQuake on a phone",
  game: LIBREQUAKE,
  earlier: [
    { by: "bytebard", says: "anyone else still have a 56k modem somewhere?" },
    { by: "dialup_dan", says: "mine is next to the zip drive 😄" },
    { by: "lumen", says: "the arcade has LibreQuake now" },
    { by: "bytebard", says: "the free one, made from scratch?" },
  ],
  lively: {
    by: "lumen",
    says: "through the portals on the train again? 🎮",
    then: 0,
  },
  steps: 3,
});
