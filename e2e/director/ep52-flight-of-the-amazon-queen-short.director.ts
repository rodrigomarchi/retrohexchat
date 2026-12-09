/**
 * EP52 Short — Flight of the Amazon Queen. Script: ../retro_hex_chat_videos/episodes/52-flight-of-the-amazon-queen-short/script.md.
 * The shape is EP38's Short (`arcade-short.ts`); this is the game and #lobby's talk.
 */
import { FOTAQ } from "./arcade";
import { arcadeShort } from "./arcade-short";

arcadeShort({
  name: "EP52 Short Flight of the Amazon Queen on a phone",
  game: FOTAQ,
  earlier: [
    { by: "bytebard", says: "anyone else still have a 56k modem somewhere?" },
    { by: "dialup_dan", says: "mine is next to the zip drive 😄" },
    { by: "lumen", says: "the arcade has Flight of the Amazon Queen" },
    { by: "bytebard", says: "Joe King and the dinosaurs? no way" },
  ],
  lively: {
    by: "lumen",
    says: "back in the jungle with Joe? 🌴",
    then: 0,
  },
  steps: 3,
  padCue: "A few buttons appear",
  playCue: "Tap the picture",
  noFire: true,
});
