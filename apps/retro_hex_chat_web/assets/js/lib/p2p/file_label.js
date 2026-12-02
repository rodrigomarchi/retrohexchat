/**
 * The name and size of the file on stage, written by the browser into the
 * card's slots.
 *
 * In a P2P session a file's name and size travel only between the two
 * browsers, on the data channel: the server is told an offer exists and draws
 * a card with empty slots (`[data-ft-file-name]`, `[data-ft-file-size]`, which
 * LiveView never patches). The slots appear with the server's next render, so
 * they are filled whenever they appear, not once.
 *
 * @module p2p/file_label
 */

/**
 * @typedef {object} FileLabel
 * @property {string} name  the file's name
 * @property {string} size  its size, formatted for reading
 */

/**
 * Writes `label` into every slot under `root`; nothing (null) empties them.
 * @param {ParentNode} root
 * @param {FileLabel | null} label
 */
export function showFileLabel(root, label) {
  root.querySelectorAll("[data-ft-file-name]").forEach((slot) => {
    const text = label ? label.name : "";
    if (slot.textContent !== text) slot.textContent = text;
  });
  root.querySelectorAll("[data-ft-file-size]").forEach((slot) => {
    const text = label ? label.size : "";
    if (slot.textContent !== text) slot.textContent = text;
  });
}

/**
 * Keeps the slots under `root` filled with `current()` as the server's renders
 * add them. Returns the function that stops watching.
 * @param {HTMLElement} root
 * @param {() => FileLabel | null} current
 * @returns {() => void}
 */
export function watchFileLabel(root, current) {
  if (typeof MutationObserver !== "function") return () => {};
  const observer = new MutationObserver(() => showFileLabel(root, current()));
  observer.observe(root, { childList: true, subtree: true });
  return () => observer.disconnect();
}
