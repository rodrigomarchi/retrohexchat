/**
 * Hex Mines' points: only a win scores, more the faster it was.
 *
 * @module games/hex_mines/scoring
 */

import { POINTS } from "./protocol.js";

/**
 * A win's points after `ticks` of play: `NUMERATOR` / ticks, a second at
 * least, times the level's weight.
 * @param {number} ticks
 * @param {number} [weight]
 */
export const winPoints = (ticks, weight = 1) =>
  Math.floor((POINTS.NUMERATOR * weight) / Math.max(ticks, POINTS.MIN_TICKS));
