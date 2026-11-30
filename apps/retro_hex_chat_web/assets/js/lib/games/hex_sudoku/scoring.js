/**
 * Hex Sudoku's points: only a win scores, more the faster it was — the clock
 * with what the mistakes and the hints added to it.
 *
 * @module games/hex_sudoku/scoring
 */

import { POINTS } from "./protocol.js";

/**
 * A win's points after `ticks` on the clock: `NUMERATOR` / ticks, a minute at
 * least, times the level's weight — a harder grid takes longer, and its points
 * must not fall below an easy one's.
 * @param {number} ticks
 * @param {number} [weight]
 */
export const winPoints = (ticks, weight = 1) =>
  Math.floor((POINTS.NUMERATOR * weight) / Math.max(ticks, POINTS.MIN_TICKS));
