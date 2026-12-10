/**
 * The DOS Prompt's screen: the PC — FreeDOS on v86, a page of the static
 * host — in a frame inside `[data-dos-screen]`, a part LiveView never patches,
 * so the PC survives every patch and a reconnect.
 *
 * Switching on makes the frame and hands it the keyboard; restarting makes a
 * new one (a cross-origin page cannot be told to reload); switching off takes
 * it away. Full screen is the shared `FullscreenToggleController` on the
 * screen; the button is only drawn while the PC is on, so `sync()` binds
 * whichever button the page has now.
 *
 * A frame swallows the pointer. While any window is dragged or resized (a
 * press on a title bar or a resize handle, until the pointer is released or
 * the browser cancels it) the
 * frame lets it through. And a click inside the frame reaches this page only
 * as the page losing focus: when the focus went to the PC, its window gets a
 * primary-button press, which the window manager answers by bringing it
 * forward.
 * @module dos/dos_screen
 */
import { FullscreenToggleController } from "../fullscreen.js";

export function createDosScreen(root, { doc = root.ownerDocument } = {}) {
  const screen = root.querySelector("[data-dos-screen]");
  let frame = null;
  let url = null;
  let fullscreen = null;
  let button = null;
  const win = doc.defaultView;

  const passing = (on) => frame?.classList.toggle("dos-screen__frame--passing", on);
  const onPress = (event) => {
    if (event.target.closest?.("[data-window-titlebar], [data-window-resize]")) passing(true);
  };
  const onRelease = () => passing(false);
  const onBlur = () => {
    if (!frame || doc.activeElement !== frame) return;
    root
      .closest("[data-window-id]")
      ?.dispatchEvent(new win.MouseEvent("pointerdown", { bubbles: true, button: 0 }));
  };
  doc.addEventListener("pointerdown", onPress, true);
  doc.addEventListener("pointerup", onRelease, true);
  doc.addEventListener("pointercancel", onRelease, true);
  win.addEventListener("blur", onBlur);

  const show = () => {
    frame = doc.createElement("iframe");
    frame.src = url;
    frame.title = root.dataset.screenTitle ?? "";
    frame.setAttribute("allow", "autoplay; fullscreen");
    screen.appendChild(frame);
    frame.focus();
  };

  const unbind = () => {
    fullscreen?.detach();
    fullscreen = null;
    button = null;
  };

  return {
    isOn: () => frame !== null,

    powerOn(pageUrl) {
      if (frame) return;
      url = pageUrl;
      show();
    },

    powerOff() {
      frame?.remove();
      frame = null;
    },

    restart() {
      if (!frame) return;
      frame.remove();
      show();
    },

    sync() {
      const current = root.querySelector("[data-dos-fullscreen]");
      if (current === button) return;
      unbind();
      if (!current) return;
      button = current;
      fullscreen = new FullscreenToggleController({ button, target: screen, doc });
      fullscreen.attach();
    },

    destroy() {
      unbind();
      doc.removeEventListener("pointerdown", onPress, true);
      doc.removeEventListener("pointerup", onRelease, true);
      doc.removeEventListener("pointercancel", onRelease, true);
      win.removeEventListener("blur", onBlur);
    },
  };
}
