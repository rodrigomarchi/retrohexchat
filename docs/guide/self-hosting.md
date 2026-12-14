# Self-hosting RetroHexChat

Run your own RetroHexChat with Docker: the same program that serves
[retrohexchat.app](https://retrohexchat.app), on a server you control, under
your own domain. The same walkthrough, for readers, is on the site at
[retrohexchat.app/install](https://retrohexchat.app/install).

**Docker Compose is the easiest way, not the only one.** This guide walks
through it because it starts everything with one command and is the setup the
project tests. RetroHexChat is an ordinary web application, though:
Kubernetes, Fly.io, AWS ECS, Ansible, Terraform, DeployEx or a plain server
with systemd work as well — [section 7](#7-other-ways-to-run-it) lists what
any of them has to provide.

One Compose file (`docker-compose.prod.yml`) runs everything:

| Service | What it is |
|---|---|
| `app` | RetroHexChat itself (Elixir release, built from this repository by `Dockerfile`) |
| `db` | PostgreSQL 16 — accounts, channels, messages |
| `storage` | [Garage](https://garagehq.deuxfleurs.fr/), an S3 bucket for files sent in the chat and cached link pictures |
| `caddy` | HTTPS with a certificate it gets and renews by itself, in front of the app and the bucket |

Only Caddy listens on TCP (80, 443). The app's UDP ports for calls are
published directly.

## 1. Requirements

- **A Linux server** with 2 CPU cores, 2 GB of memory and 20 GB of disk for a
  small community. Building the image needs about 4 GB of memory: add a swap
  file on a smaller machine.
- **Docker** with the Compose plugin (`docker compose version`), and **Git**.
- **A domain** (or subdomain) with a DNS `A`/`AAAA` record pointing at the
  server.
- **A public IP** and these ports open, in the server's firewall and in the
  provider's:

| Port | Protocol | Purpose |
|---|---|---|
| 80, 443 | TCP | The site and the chat over HTTPS (80 for the certificate and the redirect) |
| 3478 | UDP | TURN/STUN: connecting P2P calls |
| 49152–49651 | UDP | TURN relays: P2P calls between networks that block each other |
| 50000–50100 | UDP | Channel conference media (the built-in SFU) |

## 2. Install

```bash
git clone https://github.com/rodrigomarchi/retrohexchat.git
cd retrohexchat

# Writes .env: your domain, the server's public IP, the nickname that will be
# administrator, and every password and key, generated.
deploy/selfhost/generate-env.sh chat.example.com 203.0.113.10 yournick

docker compose -f docker-compose.prod.yml up -d --build
```

The first build takes several minutes. When `docker compose -f
docker-compose.prod.yml ps` shows `app` as `healthy`, open
`https://chat.example.com`, choose **Create an account** and register the
nickname you passed as administrator: it is in `ROOT_ADMINS`, so it has every
server command (`/admin …`) from the start.

`generate-env.sh` never overwrites an existing `.env`. Without the IP argument
it looks the public IP up; without the nickname it uses `admin`.

## 3. Settings

Everything is in `.env` at the repository root; `deploy/selfhost/env.example`
documents each line. After changing it, run the `up -d --build` command again.

| Setting | What it does |
|---|---|
| `PHX_HOST` | The domain people open. Links, the sitemap and share cards are built on `https://PHX_HOST` (override with `PUBLIC_ORIGIN`). |
| `TURN_RELAY_IP`, `SFU_PUBLIC_IP` | The server's public IP, which calls and conferences announce to browsers. |
| `ROOT_ADMINS` | Nicknames that are server administrators, comma-separated. |
| `DEFAULT_CHANNEL` | The channel everyone lands in (`#lobby`). |
| `SECRET_KEY_BASE` | Signs cookies and sessions. Changing it signs everyone out. |
| `TURN_SECRET`, `TURN_NONCE_SECRET` | Credentials of the built-in TURN server. |
| `DASHBOARD_USER`, `DASHBOARD_PASSWORD` | The server dashboard at `https://PHX_HOST/dev/dashboard` (metrics, processes, database). |
| `POSTGRES_PASSWORD` | The database password; the Compose file builds `DATABASE_URL` from it. |
| `GARAGE_RPC_SECRET`, `GARAGE_ADMIN_TOKEN` | Garage's own secrets. |
| `CHAT_UPLOAD_S3_ACCESS_KEY_ID`, `CHAT_UPLOAD_S3_SECRET_ACCESS_KEY`, `CHAT_UPLOAD_S3_BUCKET` | The bucket and the key the app uses for it. |
| `ARCADE_BASE_URL` | Where the Arcade's games (DOOM, Quake…) load from. They come from retrohexchat.app's static host unless you publish your own copy with [retro-wasm-builder](https://github.com/rodrigomarchi/retro-wasm-builder). |
| `RHC_VAPID_PUBLIC_KEY`, `RHC_VAPID_PRIVATE_KEY`, `RHC_VAPID_SUBJECT` | Notifications with the tab closed. All three or none; how to generate the pair is in `env.example`. |
| `RHC_NICK_EXPIRY_DAYS`, `RHC_CHANNEL_EXPIRY_DAYS` | How long an unused nickname (180) or a quiet channel (90) is kept. |
| `GA_MEASUREMENT_ID` | Google Analytics; nothing is measured without it. |

The Compose file sets the rest: the database address, the bucket's internal
(`http://storage:3900`) and public (`https://PHX_HOST`) addresses, and turns
off the monitoring that only exists on retrohexchat.app's own servers
(`OTEL_TRACES_EXPORTER=none`, `FARO_ENABLED=false`).

### How files reach the browser

The browser uploads and downloads files straight from the bucket, with
addresses the app signs. The app reaches Garage inside the Compose network
(`CHAT_UPLOAD_S3_ENDPOINT`), but signs the browser's addresses for
`CHAT_UPLOAD_S3_PUBLIC_ENDPOINT` — your own domain — where Caddy sends
`/<bucket>/…` to Garage with the `Host` header untouched, as the signature
needs. One domain, one certificate, no CORS.

## 4. Updates

```bash
git pull
docker compose -f docker-compose.prod.yml up -d --build
```

The database migrates by itself when the app starts (`bin/server` runs the
migrations first; `RUN_MIGRATIONS=false` skips them).

## 5. Backups

The accounts, channels and messages are in PostgreSQL. Dump it regularly and
keep the copy off the server:

```bash
docker compose -f docker-compose.prod.yml exec -T db \
  pg_dump -U retrohexchat retrohexchat | gzip > retrohexchat-$(date +%F).sql.gz
```

Restore into an empty database:

```bash
gunzip -c retrohexchat-2026-01-31.sql.gz | \
  docker compose -f docker-compose.prod.yml exec -T db psql -U retrohexchat retrohexchat
```

Files sent in the chat live in the `storage_data` and `storage_meta` volumes
(`docker volume ls`); copy them too to keep the files. Keep `.env` as well:
without its secrets a restored server signs everyone out and the bucket's key
changes.

## 6. Troubleshooting

| Symptom | What to check |
|---|---|
| The site does not open, or HTTPS fails | The domain's DNS points at the server and ports 80/443 are open. `docker compose -f docker-compose.prod.yml logs caddy` says what the certificate authority answered. |
| `app` restarts in a loop | `docker compose -f docker-compose.prod.yml logs app`. A missing setting is named at boot (`DASHBOARD_USER env var is required`, …). |
| Calls or conferences do not connect | `TURN_RELAY_IP` and `SFU_PUBLIC_IP` are the public IP, and the UDP ports are open in every firewall, the provider's included. |
| Files do not upload | `docker compose -f docker-compose.prod.yml ps` shows `storage` healthy; `logs storage`; `CHAT_UPLOAD_S3_PUBLIC_ENDPOINT` is `https://` + your domain. |
| The first build stops with no message | The machine ran out of memory: add swap. |

Anything else: [open an issue](https://github.com/rodrigomarchi/retrohexchat/issues)
with the log attached.

## 7. Other ways to run it

Any platform works when it provides these pieces; the Compose file is one way
of wiring them.

| Piece | What it needs |
|---|---|
| **The program** | The image the `Dockerfile` builds (`docker build -t retrohexchat .`), or an Elixir release built from source (`MIX_ENV=prod mix release retro_hex_chat`, after `npm ci --prefix apps/retro_hex_chat_web/assets` and `mix assets.deploy`; Elixir/OTP versions in `.tool-versions`). Start it with `bin/server`, which runs the database migrations first. It listens on `PORT` (4000). |
| **PostgreSQL 16** | Self-run or managed, given in `DATABASE_URL` (`ecto://user:password@host/database`). The `pg_trgm` extension must be available (migrations create it). |
| **S3-compatible storage** | AWS S3, Cloudflare R2, MinIO, Garage… `CHAT_UPLOAD_S3_ENDPOINT`, `CHAT_UPLOAD_S3_REGION`, `CHAT_UPLOAD_S3_BUCKET` and the key pair. The browser uploads and downloads with signed addresses, so the bucket must be reachable from the browser over HTTPS — if the app reaches it at another address, set `CHAT_UPLOAD_S3_PUBLIC_ENDPOINT`. Allow `PUT` and `GET` from your domain in the bucket's CORS when it lives on another host. |
| **HTTPS in front** | A reverse proxy or load balancer that ends TLS, passes WebSockets (`/live`, `/socket`) through and sets `X-Forwarded-Proto: https`: the app redirects plain HTTP and only accepts its own `https://PHX_HOST` origin. Health check: `GET /api/healthz`. |
| **UDP for calls** | 3478, 49152–49651 (TURN) and the SFU range (50000–50100, `SFU_ICE_PORT_RANGE`) reaching the program, with `TURN_RELAY_IP`/`SFU_PUBLIC_IP` set to the public IP. Platforms without UDP (most serverless and HTTP-only PaaS) run the chat, but calls and conferences cannot connect. |
| **Settings** | The variables of [section 3](#3-settings), through whatever the platform uses for secrets. |

**Run exactly one instance.** Channels, group calls and spaces live in the
program's memory (local process registries), so two replicas behind a load
balancer would split the chat in two. On Kubernetes or ECS that means one
replica and a `Recreate`-style update; scale the machine up, not out.

## For contributors

- The image is built from `Dockerfile` at the versions of `.tool-versions`; Node
  only builds the assets and does not ship.
- `deploy/selfhost/` holds the Caddyfile, Garage's config, `env.example` and
  `generate-env.sh`. A setting added to `config/runtime.exs` that a server of
  one's own needs goes into `env.example`, this guide and the Settings tab of
  `/install` (`Site.Pages.Install`).
- retrohexchat.app itself does not deploy this way: `make deploy` builds a
  release on its server for DeployEx (see the README).
