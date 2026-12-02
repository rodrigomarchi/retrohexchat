/**
 * LiveView hook binding the desktop notifier to the server's decisions.
 *
 * The server says *whether* a message is worth a notification; the notifier
 * says whether the browser is in a state to raise one. This is only the wire
 * between them, plus the one thing that must come from a real click: asking
 * for permission.
 */
import { createDesktopNotifier } from "../../lib/notifications/desktop_notifier.js";
import { showActionToast } from "../../lib/notifications/feedback_toast.js";

// Long enough to read a name and decide; an invite is not a passing remark.
const CONVERSATION_TOAST_MS = 15000;

export function createDesktopNotifyHook(deps = {}) {
  const build = deps.createNotifier ?? createDesktopNotifier;

  return {
    mounted() {
      this.notifier = build();

      this.handleEvent("desktop_notify", (message) => {
        this.notifier.notify(message, (conversation) =>
          this.pushEvent("desktop_notify_click", { conversation }),
        );
      });

      // Where the page cannot show the conversation the server wants noticed
      // (a phone, whose sidebar is not on screen), it asks for a toast instead.
      // Its button is the notification's click: the same door, in the page.
      this.handleEvent("conversation_toast", ({ conversation, ...message }) => {
        showActionToast(
          message,
          () => this.pushEvent("desktop_notify_click", { conversation }),
          CONVERSATION_TOAST_MS,
        );
      });

      // Only ever in response to the person ticking the box: browsers require
      // a gesture, and a prompt on page load is how a site gets blocked.
      this.handleEvent("desktop_notify_request_permission", async () => {
        const permission = await this.notifier.request();
        this.pushEvent("desktop_notify_permission", { permission });
      });

      this.pushEvent("desktop_notify_permission", {
        permission: this.notifier.permission(),
      });
    },

    destroyed() {
      this.notifier?.destroy();
    },
  };
}

export default createDesktopNotifyHook();
