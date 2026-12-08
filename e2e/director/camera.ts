// No Playwright import here: playwright.config.ts reads these too.

/**
 * 1280x720 CSS pixels at 1.5x: the interface reads at YouTube size, frames are
 * 1920x1080. The scale must come from the browser's launch flags
 * (`CAMERA_LAUNCH_ARGS`, set on the director project): the screencast paints at
 * the window's native scale and ignores a context's emulated deviceScaleFactor,
 * which would leave every frame at 1280x720.
 */
export type Camera = {
  css: { width: number; height: number };
  scale: number;
  frame: { width: number; height: number };
};

const DESKTOP: Camera = {
  css: { width: 1280, height: 720 },
  scale: 1.5,
  frame: { width: 1920, height: 1080 },
};

/**
 * A phone held upright, for a YouTube Short: 360x640 CSS pixels at 3x →
 * 1080x1920 frames. The page is touched, not pointed at (`hasTouch`), so the
 * app lays itself out for a finger — the games' pad over the stage.
 */
const PHONE: Camera = {
  css: { width: 360, height: 640 },
  scale: 3,
  frame: { width: 1080, height: 1920 },
};

/**
 * The screen this run films, from the shot list's `frame` (`make e2e.director`
 * reads it into DIRECTOR_FRAME): one browser films one frame size. A
 * `handheld` episode is filmed on a phone too; the edit stands the phone in
 * a frame lying down.
 */
export const DIRECTOR_FRAME: "desktop" | "phone" | "handheld" =
  process.env.DIRECTOR_FRAME === "phone" ||
  process.env.DIRECTOR_FRAME === "handheld"
    ? process.env.DIRECTOR_FRAME
    : "desktop";

/** Whether this run films a phone, for a Short or a handheld episode. */
export const ON_PHONE = DIRECTOR_FRAME !== "desktop";

export const CAMERA = ON_PHONE ? PHONE : DESKTOP;

/**
 * A phone held upright, for one scene of a desktop episode: that scene opens a
 * browser of its own with `cameraLaunchArgs(PHONE_CAMERA)`, and the edit
 * stands its takes in the frame lying down.
 */
export const PHONE_CAMERA = PHONE;

/** The launch flags that make a browser film `camera`'s frames. */
export function cameraLaunchArgs(camera: Camera): string[] {
  return [
    `--force-device-scale-factor=${camera.scale}`,
    `--window-size=${camera.css.width},${camera.css.height}`,
    ...SHARED_LAUNCH_ARGS,
  ];
}

/** The arcade's static host, and the port of this machine's mirror of it (arcade-mirror.ts). */
export const ARCADE_HOST = "static.retrohexchat.app";
export const ARCADE_MIRROR_PORT = Number(
  process.env.ARCADE_MIRROR_PORT || 4443,
);

const SHARED_LAUNCH_ARGS = [
  // The arcade's static host, from this machine's mirror: the camera's
  // browser keeps no game data between pages (arcade-mirror.ts).
  `--host-resolver-rules=MAP ${ARCADE_HOST}:443 127.0.0.1:${ARCADE_MIRROR_PORT}`,
  "--ignore-certificate-errors",
  // A character's voice is an AudioContext started with no click: without
  // this it stays suspended, the call hears silence and nobody lights up.
  "--autoplay-policy=no-user-gesture-required",
  // Draw on the machine's GPU. Headless otherwise rasterises every canvas in
  // software (SwiftShader), and a scene with several Spaces open starves the
  // camera's page: keystrokes took a third of a second each.
  "--enable-gpu",
  "--ignore-gpu-blocklist",
  "--use-angle=metal",
];

export const CAMERA_LAUNCH_ARGS = cameraLaunchArgs(CAMERA);
