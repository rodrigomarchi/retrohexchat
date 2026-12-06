/**
 * EP43 Short — HacX. Script: ../retro_hex_chat_videos/episodes/43-hacx-short/script.md.
 * The shape is EP38's Short (`arcade-short.ts`); this is the game and #lobby's talk.
 */
import { HACX } from "./arcade";
import { arcadeShort } from "./arcade-short";

arcadeShort({
  name: "EP43 Short HacX on a phone",
  game: HACX,
  earlier: [
    { by: "bytebard", says: "anyone else still have a 56k modem somewhere?" },
    { by: "dialup_dan", says: "mine is next to the zip drive 😄" },
    { by: "lumen", says: "the arcade has HacX now, the cyberpunk one" },
    { by: "bytebard", says: "I had that on a store shelf in 97!" },
  ],
  lively: {
    by: "lumen",
    says: "hacking the mainframe on the train again? 💾",
    then: 0,
  },
  steps: 3,
});
