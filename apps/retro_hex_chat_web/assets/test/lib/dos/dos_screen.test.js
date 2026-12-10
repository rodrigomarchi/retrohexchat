import { describe, it, expect, beforeEach, afterEach, vi } from "vitest";
import { createDosScreen } from "../../../js/lib/dos/dos_screen.js";
import { createDosHook } from "../../../js/hooks/dos/dos_hook.js";

function markup({ on = false } = {}) {
  const root = document.createElement("div");
  root.id = "dos-frame";
  root.dataset.screenTitle = "DOS Prompt";
  root.innerHTML = `
    ${on ? '<button data-dos-fullscreen data-testid="dos-fullscreen"></button>' : ""}
    <div id="dos-screen" data-dos-screen data-on="${on}"></div>`;
  document.body.appendChild(root);
  return root;
}

const URL = "https://static.example/arcade/freedos/index.html?embed=1";

describe("the DOS Prompt's screen", () => {
  let root;
  let screen;

  beforeEach(() => {
    root = markup();
    screen = createDosScreen(root);
  });

  afterEach(() => {
    screen.destroy();
    root.remove();
  });

  const frame = () => root.querySelector("[data-dos-screen] iframe");

  it("switching on puts the PC's page in a frame, allowed sound and full screen, and focuses it", () => {
    screen.powerOn(URL);

    expect(frame().src).toBe(URL);
    expect(frame().getAttribute("allow")).toBe("autoplay; fullscreen");
    expect(frame().getAttribute("title")).toBe("DOS Prompt");
    expect(document.activeElement).toBe(frame());
    expect(screen.isOn()).toBe(true);
  });

  it("switching on twice keeps the one PC", () => {
    screen.powerOn(URL);
    const first = frame();
    screen.powerOn(URL);

    expect(root.querySelectorAll("iframe")).toHaveLength(1);
    expect(frame()).toBe(first);
  });

  it("switching off takes the frame away", () => {
    screen.powerOn(URL);
    screen.powerOff();

    expect(frame()).toBeNull();
    expect(screen.isOn()).toBe(false);
  });

  it("restarting loads the PC's page afresh in a new frame, and focuses it", () => {
    screen.powerOn(URL);
    const before = frame();
    screen.restart();

    expect(frame()).not.toBe(before);
    expect(frame().src).toBe(URL);
    expect(document.activeElement).toBe(frame());
  });

  it("full screen shows the screen itself, through the shared fullscreen toggle", () => {
    screen.powerOn(URL);
    const button = document.createElement("button");
    button.setAttribute("data-dos-fullscreen", "");
    root.prepend(button);
    const target = root.querySelector("[data-dos-screen]");
    target.requestFullscreen = vi.fn(() => Promise.resolve());

    screen.sync();
    button.click();

    expect(target.requestFullscreen).toHaveBeenCalledTimes(1);
  });

  it("a button drawn again is bound again, and only once", () => {
    const target = root.querySelector("[data-dos-screen]");
    target.requestFullscreen = vi.fn(() => Promise.resolve());
    const first = document.createElement("button");
    first.setAttribute("data-dos-fullscreen", "");
    root.prepend(first);
    screen.sync();
    screen.sync();
    first.click();
    expect(target.requestFullscreen).toHaveBeenCalledTimes(1);

    first.remove();
    const second = document.createElement("button");
    second.setAttribute("data-dos-fullscreen", "");
    root.prepend(second);
    screen.sync();
    second.click();
    expect(target.requestFullscreen).toHaveBeenCalledTimes(2);
  });
});

// The PC's frame inside a desktop: another window's title bar and resize
// handle, and the DOS window around the screen.
describe("the DOS Prompt's screen on the desktop", () => {
  let desk;
  let root;
  let screen;

  beforeEach(() => {
    desk = document.createElement("div");
    desk.innerHTML = `
      <div data-window-id="paint">
        <div data-window-titlebar data-testid="paint-title"></div>
        <span data-window-resize="se" data-testid="paint-resize"></span>
      </div>
      <div data-window-id="dos" data-testid="dos-window"></div>`;
    document.body.appendChild(desk);
    root = markup();
    desk.querySelector('[data-window-id="dos"]').appendChild(root);
    screen = createDosScreen(root);
    screen.powerOn(URL);
  });

  afterEach(() => {
    screen.destroy();
    desk.remove();
  });

  const frame = () => root.querySelector("iframe");
  const press = (testid) =>
    desk
      .querySelector(`[data-testid="${testid}"]`)
      .dispatchEvent(new Event("pointerdown", { bubbles: true }));

  it("lets the pointer through the PC while a window is dragged or resized", () => {
    press("paint-title");
    expect(frame().classList.contains("dos-screen__frame--passing")).toBe(true);
    document.dispatchEvent(new Event("pointerup"));
    expect(frame().classList.contains("dos-screen__frame--passing")).toBe(false);

    press("paint-resize");
    expect(frame().classList.contains("dos-screen__frame--passing")).toBe(true);
    document.dispatchEvent(new Event("pointerup"));
    expect(frame().classList.contains("dos-screen__frame--passing")).toBe(false);
  });

  it("a touch drag the browser cancels lets the PC have the pointer back", () => {
    press("paint-title");
    document.dispatchEvent(new Event("pointercancel"));
    expect(frame().classList.contains("dos-screen__frame--passing")).toBe(false);
  });

  it("a click inside the PC reaches its window as a press, which brings it forward", () => {
    const pressed = vi.fn();
    desk.querySelector('[data-window-id="dos"]').addEventListener("pointerdown", pressed);

    frame().focus();
    window.dispatchEvent(new Event("blur"));

    expect(pressed).toHaveBeenCalledTimes(1);
    // The window manager only answers the primary button.
    expect(pressed.mock.calls[0][0].button).toBe(0);
  });

  it("the page losing focus elsewhere presses nothing", () => {
    const pressed = vi.fn();
    desk.querySelector('[data-window-id="dos"]').addEventListener("pointerdown", pressed);

    frame().focus();
    frame().blur();
    window.dispatchEvent(new Event("blur"));

    expect(pressed).not.toHaveBeenCalled();
  });

  it("stops listening once destroyed", () => {
    screen.destroy();
    press("paint-title");
    expect(frame().classList.contains("dos-screen__frame--passing")).toBe(false);
  });
});

describe("DosHook", () => {
  let root;
  let hook;
  let handlers;
  let pushed;

  beforeEach(() => {
    root = markup();
    handlers = {};
    pushed = [];
    hook = Object.assign(createDosHook(), {
      el: root,
      handleEvent: (name, fn) => (handlers[name] = fn),
      pushEventTo: (_target, name, payload) => pushed.push([name, payload]),
    });
    hook.mounted();
    pushed = [];
  });

  afterEach(() => {
    hook.destroyed();
    root.remove();
  });

  it("tells the server it listens, so the window's switch can be used", () => {
    const fresh = Object.assign(createDosHook(), {
      el: root,
      handleEvent: () => {},
      pushEventTo: (_target, name, payload) => pushed.push([name, payload]),
    });
    fresh.mounted();
    expect(pushed).toEqual([["dos_ready", {}]]);
    fresh.destroyed();
  });

  it("switches the PC on, restarts and switches it off as the server says", () => {
    handlers["dos:power_on"]({ url: URL });
    expect(root.querySelector("iframe")).not.toBeNull();

    handlers["dos:restart"]({});
    expect(root.querySelector("iframe").src).toBe(URL);

    handlers["dos:power_off"]({});
    expect(root.querySelector("iframe")).toBeNull();
  });

  it("after a reconnect, tells the server the PC is still on", () => {
    handlers["dos:power_on"]({ url: URL });
    hook.reconnected();

    expect(pushed).toEqual([
      ["dos_ready", {}],
      ["dos_restore", {}],
    ]);
  });

  it("after a reconnect with the PC off, only says it listens", () => {
    hook.reconnected();

    expect(pushed).toEqual([["dos_ready", {}]]);
  });
});
