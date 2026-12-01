/**
 * Hex Radio's test streams. `Radio.Fixture`'s stations live on
 * radio.e2e.test, a name that resolves nowhere: a page answers them itself
 * (`answerStreams`), with a sound made here — a tone for the specs, a short
 * loop of synthesised music for a film, whose spectrum moves like music.
 * Nothing is recorded or downloaded: no station's music is ever played.
 */
import { Page } from "@playwright/test";

const RATE = 22050;

/** Samples between -1 and 1 as a mono 16-bit WAV file. */
function wav(samples: Float32Array, rate = RATE): Buffer {
  const data = Buffer.alloc(44 + samples.length * 2);
  data.write("RIFF", 0);
  data.writeUInt32LE(36 + samples.length * 2, 4);
  data.write("WAVEfmt ", 8);
  data.writeUInt32LE(16, 16);
  data.writeUInt16LE(1, 20);
  data.writeUInt16LE(1, 22);
  data.writeUInt32LE(rate, 24);
  data.writeUInt32LE(rate * 2, 28);
  data.writeUInt16LE(2, 32);
  data.writeUInt16LE(16, 34);
  data.write("data", 36);
  data.writeUInt32LE(samples.length * 2, 40);
  samples.forEach((value, i) => {
    const clipped = Math.max(-1, Math.min(1, value));
    data.writeInt16LE(Math.round(clipped * 32767), 44 + i * 2);
  });
  return data;
}

/** Four seconds of a 440 Hz tone. */
export function tone(): Buffer {
  const rate = 8000;
  const samples = new Float32Array(rate * 4);
  for (let i = 0; i < samples.length; i++) {
    samples[i] = Math.sin((2 * Math.PI * 440 * i) / rate) * 0.5;
  }
  return wav(samples, rate);
}

/**
 * Eight seconds of a looping tune at 120 beats a minute: a bass on each
 * chord's root, an arpeggio over it, a kick on the beat and a hat between —
 * low, middle and high bands all moving, as a station's music does.
 */
export function music(): Buffer {
  const seconds = 8;
  const samples = new Float32Array(RATE * seconds);
  const beat = RATE / 2;
  // Am, F, C, G: a bar of four beats each.
  const chords = [
    [220, 261.63, 329.63],
    [174.61, 220, 261.63],
    [261.63, 329.63, 392],
    [196, 246.94, 293.66],
  ];
  let noise = 12345;
  const random = () => {
    noise = (noise * 1103515245 + 12345) & 0x7fffffff;
    return noise / 0x7fffffff - 0.5;
  };
  for (let i = 0; i < samples.length; i++) {
    const t = i / RATE;
    const b = Math.floor(i / beat);
    const inBeat = (i % beat) / RATE;
    const chord = chords[Math.floor(b / 4) % chords.length];
    const bass = Math.sin(2 * Math.PI * (chord[0] / 2) * t) * 0.35;
    // The arpeggio: a square wave stepping through the chord every eighth note.
    const note = chord[Math.floor((i / (beat / 2)) % 3)] * 2;
    const square = Math.sign(Math.sin(2 * Math.PI * note * t)) * 0.12;
    const pluck = Math.exp(-((i % (beat / 2)) / RATE) * 8);
    const kick =
      Math.sin(2 * Math.PI * (60 + 90 * Math.exp(-inBeat * 30)) * inBeat) *
      Math.exp(-inBeat * 12) *
      0.6;
    const offBeat = ((i + beat / 2) % beat) / RATE;
    const hat = random() * Math.exp(-offBeat * 60) * 0.25;
    samples[i] = bass + square * pluck + kick + hat;
  }
  return wav(samples);
}

/**
 * Answers the stations' streams on `page` with `body`. Neon Highway keeps its
 * sound to itself: a request that asks to read it (the shared element's, sent
 * with an Origin) is refused, as the browser refuses a stream without the
 * header; the plain one is answered.
 */
export async function answerStreams(page: Page, body: Buffer = tone()) {
  await page.route("https://radio.e2e.test/**", (route) => {
    const asksToRead = !!route.request().headers()["origin"];
    if (route.request().url().includes("e2e-neon") && asksToRead) {
      return route.abort("accessdenied");
    }
    return route.fulfill({
      status: 200,
      headers: {
        "content-type": "audio/wav",
        "access-control-allow-origin": "*",
      },
      body,
    });
  });
}

/**
 * Remembers every audio element the page starts, wherever it lives: the
 * radio's players are never put in the document, so a query for `audio`
 * finds none of them. Called before the first Play.
 */
export async function watchMedia(page: Page) {
  await page.evaluate(() => {
    const seen = new Set<HTMLMediaElement>();
    (window as unknown as { __mediaSeen: Set<HTMLMediaElement> }).__mediaSeen =
      seen;
    const play = HTMLMediaElement.prototype.play;
    HTMLMediaElement.prototype.play = function (this: HTMLMediaElement) {
      seen.add(this);
      return play.call(this);
    };
  });
}

/** Whether any audio element the page started is playing now. */
export async function mediaPlaying(page: Page): Promise<boolean> {
  return page.evaluate(() =>
    [
      ...((window as unknown as { __mediaSeen?: Set<HTMLMediaElement> })
        .__mediaSeen ?? []),
    ].some((media) => !media.paused),
  );
}
