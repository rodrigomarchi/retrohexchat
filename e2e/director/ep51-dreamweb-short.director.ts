/**
 * EP51 Short — Dreamweb. Script: ../retro_hex_chat_videos/episodes/51-dreamweb-short/script.md.
 * The shape is EP38's Short (`arcade-short.ts`); this is the game and #lobby's talk.
 */
import { DREAMWEB } from "./arcade";
import { arcadeShort } from "./arcade-short";

arcadeShort({
  name: "EP51 Short Dreamweb on a phone",
  game: DREAMWEB,
  earlier: [
    { by: "bytebard", says: "anyone else still have a 56k modem somewhere?" },
    { by: "dialup_dan", says: "mine is next to the zip drive 😄" },
    { by: "lumen", says: "the arcade has Dreamweb now" },
    { by: "bytebard", says: "the top-down cyberpunk one? no way" },
  ],
  lively: {
    by: "lumen",
    says: "back in Ryan's nightmare? 🌃",
    then: 0,
  },
  steps: 3,
  padCue: "A few buttons appear",
  playCue: "Tap the picture",
  noFire: true,
});
