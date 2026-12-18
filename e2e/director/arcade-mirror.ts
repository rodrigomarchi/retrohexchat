/**
 * The arcade's static host, mirrored on this machine for the camera's browser.
 *
 * A film opens the same game several times — off camera to warm it, then on
 * camera — and a test browser keeps no game data between pages: its contexts
 * have no disk cache. Serving the files from memory through Playwright's
 * `route.fulfill` worked for DOOM's 10 MB, but a body that size travels to the
 * browser as base64 over the DevTools protocol, and LibreQuake's ~100 MB paks
 * closed the browser.
 *
 * So the camera's browser resolves `static.retrohexchat.app` to this server
 * (`cameraLaunchArgs`), which fetches each file from the real host once per
 * run, keeps it on disk, and serves it at the address the page asked for. The
 * pages, the game data and their paths are production's own; only the copy is
 * local. The certificate is made here, for this run, and the camera's browser
 * is told to accept it.
 */
import { execFileSync } from "node:child_process";
import {
  createReadStream,
  existsSync,
  mkdtempSync,
  mkdirSync,
  readFileSync,
  statSync,
  writeFileSync,
} from "node:fs";
import { createServer } from "node:https";
import { tmpdir } from "node:os";
import { dirname, join, normalize } from "node:path";
import { ARCADE_HOST, ARCADE_MIRROR_PORT } from "./camera";

const HOST = ARCADE_HOST;
const PORT = ARCADE_MIRROR_PORT;

/** One try at a file; a stalled connection is tried again. */
const FILE_MS = 5 * 60_000;
const FILE_TRIES = 3;

type Kept = { path: string; type: string };

let root = "";
const fetching = new Map<string, Promise<Kept>>();

/** The file at `url` on the real host, fetched once and kept under `root`. */
function keep(pathname: string): Promise<Kept> {
  let kept = fetching.get(pathname);
  if (!kept) {
    kept = download(pathname);
    fetching.set(pathname, kept);
    // A failed download is not kept: the next request tries again.
    kept.catch(() => fetching.delete(pathname));
  }
  return kept;
}

async function download(pathname: string): Promise<Kept> {
  const file = join(
    root,
    "files",
    normalize(pathname).replace(/^(\.\.[/\\])+/, ""),
  );
  for (let attempt = 1; ; attempt++) {
    try {
      const response = await fetch(`https://${HOST}${pathname}`, {
        signal: AbortSignal.timeout(FILE_MS),
      });
      if (!response.ok)
        throw new Error(`HTTP ${response.status} for ${pathname}`);
      const body = Buffer.from(await response.arrayBuffer());
      mkdirSync(dirname(file), { recursive: true });
      writeFileSync(file, body);
      return {
        path: file,
        type:
          response.headers.get("content-type") ?? "application/octet-stream",
      };
    } catch (error) {
      if (attempt >= FILE_TRIES) throw error;
    }
  }
}

/** A certificate for the static host, made for this run. */
function certificate(): { key: Buffer; cert: Buffer } {
  const key = join(root, "key.pem");
  const cert = join(root, "cert.pem");
  if (!existsSync(cert)) {
    execFileSync(
      "openssl",
      [
        "req",
        "-x509",
        "-newkey",
        "rsa:2048",
        "-nodes",
        "-days",
        "2",
        "-subj",
        `/CN=${HOST}`,
        "-addext",
        `subjectAltName=DNS:${HOST}`,
        "-keyout",
        key,
        "-out",
        cert,
      ],
      { stdio: "ignore" },
    );
  }
  return { key: readFileSync(key), cert: readFileSync(cert) };
}

let started: Promise<void> | undefined;

/** Starts the mirror once per worker; the camera's browser finds it by its flags. */
export function startArcadeMirror(): Promise<void> {
  root ||= mkdtempSync(join(tmpdir(), "rhc-arcade-mirror-"));
  started ??= new Promise((resolve, reject) => {
    const server = createServer(certificate(), (req, res) => {
      const pathname = new URL(req.url ?? "/", `https://${HOST}`).pathname;
      keep(pathname).then(
        (kept) => {
          const size = statSync(kept.path).size;
          // v86 reads a CD (the DSL PC's) in byte ranges, as the real host serves them.
          const range = /^bytes=(\d*)-(\d*)$/.exec(req.headers.range ?? "");
          if (range) {
            const start = range[1] ? Number(range[1]) : size - Number(range[2]);
            const end =
              range[1] && range[2]
                ? Math.min(Number(range[2]), size - 1)
                : size - 1;
            res.writeHead(206, {
              "content-type": kept.type,
              "content-length": end - start + 1,
              "content-range": `bytes ${start}-${end}/${size}`,
              "accept-ranges": "bytes",
              "cache-control": "no-store",
            });
            if (req.method === "HEAD") return res.end();
            createReadStream(kept.path, { start, end }).pipe(res);
            return;
          }
          res.writeHead(200, {
            "content-type": kept.type,
            "content-length": size,
            "accept-ranges": "bytes",
            "cache-control": "no-store",
          });
          if (req.method === "HEAD") return res.end();
          createReadStream(kept.path).pipe(res);
        },
        (error: Error) => {
          res.writeHead(502, { "content-type": "text/plain" });
          res.end(`arcade mirror: ${error.message}`);
        },
      );
    });
    server.on("error", (error: NodeJS.ErrnoException) =>
      // Another worker of this run already serves it.
      error.code === "EADDRINUSE" ? resolve() : reject(error),
    );
    server.listen(PORT, "127.0.0.1", () => {
      server.unref();
      resolve();
    });
  });
  return started;
}
