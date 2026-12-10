/**
 * LiveView binding for the DOS Prompt's window: the server switches the PC
 * on (`dos:power_on`, with the page to load), restarts it and switches it
 * off; `lib/dos/dos_screen.js` does it. The window's switch waits for the
 * hook (`dos_ready`), so no command comes before it listens. After a reconnect
 * the new island does not know the PC is on, so the hook says so
 * (`dos_restore`).
 */
import { createDosScreen } from "../../lib/dos/dos_screen.js";

export function createDosHook({ factory = createDosScreen } = {}) {
  return {
    mounted() {
      this.screen = factory(this.el);
      this.screen.sync();
      this.handleEvent("dos:power_on", ({ url }) => {
        this.screen.powerOn(url);
        this.screen.sync();
      });
      this.handleEvent("dos:restart", () => this.screen.restart());
      this.handleEvent("dos:power_off", () => this.screen.powerOff());
      this.pushEventTo(this.el, "dos_ready", {});
    },

    updated() {
      this.screen.sync();
    },

    reconnected() {
      this.pushEventTo(this.el, "dos_ready", {});
      if (this.screen.isOn()) this.pushEventTo(this.el, "dos_restore", {});
    },

    destroyed() {
      this.screen?.destroy();
    },
  };
}

export default createDosHook();
