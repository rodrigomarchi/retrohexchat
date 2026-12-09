/**
 * EP53 Short — Lure of the Temptress. Script: ../retro_hex_chat_videos/episodes/53-lure-of-the-temptress-short/script.md.
 * The shape is EP38's Short (`arcade-short.ts`); this is the game and #lobby's talk.
 */
import { LURE } from "./arcade";
import { arcadeShort } from "./arcade-short";

arcadeShort({
  name: "EP53 Short Lure of the Temptress on a phone",
  game: LURE,
  earlier: [
    { by: "bytebard", says: "anyone else still have a 56k modem somewhere?" },
    { by: "dialup_dan", says: "mine is next to the zip drive 😄" },
    { by: "lumen", says: "the arcade has Lure of the Temptress" },
    { by: "bytebard", says: "Revolution's first game? no way" },
  ],
  lively: {
    by: "lumen",
    says: "back in Turnvale with Diermot? 🏰",
    then: 0,
  },
  steps: 3,
  padCue: "A few buttons appear",
  playCue: "Action, then a tap on the floor",
  noFire: true,
});
