/**
 * The taskbar's strip of window buttons, when it holds more than it can show.
 *
 * On a phone the strip is narrower than the buttons of a busy desktop, so it
 * scrolls sideways. A strip that scrolls without saying so hides windows: the
 * arrow at an edge says more buttons lie that way, and the button of the
 * window in front is always scrolled into view. The arithmetic is here, over
 * plain numbers; the window manager reads the measurements and applies the
 * result.
 */

/** Pixels of slack below which an edge counts as reached (sub-pixel layout). */
const EDGE_SLACK = 1;

/**
 * Which edges of a scrolled strip have buttons beyond them.
 *
 * @param {{scrollLeft: number, scrollWidth: number, clientWidth: number}} strip
 * @returns {{start: boolean, end: boolean}}
 */
export function overflowEdges({ scrollLeft, scrollWidth, clientWidth }) {
  const hidden = scrollWidth - clientWidth;
  if (hidden <= EDGE_SLACK) return { start: false, end: false };

  return {
    start: scrollLeft > EDGE_SLACK,
    end: scrollLeft < hidden - EDGE_SLACK,
  };
}

/**
 * Where to scroll the strip so a button is wholly inside it, or null when it
 * already is. `inset` keeps the button clear of the arrow drawn over an edge.
 *
 * @param {{left: number, right: number}} button - the button's box, in viewport pixels
 * @param {{left: number, right: number}} strip - the strip's box, in viewport pixels
 * @param {number} scrollLeft - the strip's scroll offset now
 * @param {number} [inset=0]
 * @returns {number|null}
 */
export function revealScrollLeft(button, strip, scrollLeft, inset = 0) {
  const viewLeft = strip.left + inset;
  const viewRight = strip.right - inset;

  if (button.left < viewLeft) return Math.max(0, scrollLeft - (viewLeft - button.left));
  if (button.right > viewRight) return scrollLeft + (button.right - viewRight);
  return null;
}
