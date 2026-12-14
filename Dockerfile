# syntax=docker/dockerfile:1
#
# The RetroHexChat release in a container, for a server of your own.
# `docker compose -f docker-compose.prod.yml up -d` builds and runs it with
# its database, file storage and HTTPS: see docs/guide/self-hosting.md.
#
# The versions match .tool-versions, the ones the project is built and tested
# with.

ARG ELIXIR_VERSION=1.20.4
ARG OTP_VERSION=28.5.0.8
ARG DEBIAN_VERSION=bookworm-20261027
ARG NODE_VERSION=22

ARG BUILDER_IMAGE="hexpm/elixir:${ELIXIR_VERSION}-erlang-${OTP_VERSION}-debian-${DEBIAN_VERSION}"
ARG RUNNER_IMAGE="debian:${DEBIAN_VERSION}-slim"

# Node only builds the assets (Tailwind and the browser packages); it does not
# ship in the image.
FROM node:${NODE_VERSION}-bookworm-slim AS node

# ---- Build ----
FROM ${BUILDER_IMAGE} AS builder

# pkg-config and the OpenSSL headers build the WebRTC natives (ex_dtls).
RUN apt-get update -y && \
    apt-get install -y build-essential git pkg-config libssl-dev && \
    apt-get clean && rm -f /var/lib/apt/lists/*_*

COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm

ENV MIX_ENV=prod

WORKDIR /app

RUN mix local.hex --force && mix local.rebar --force

# Dependencies first, so a change to the code does not refetch them.
COPY mix.exs mix.lock ./
COPY config/config.exs config/prod.exs config/runtime.exs config/
COPY apps/retro_hex_chat/mix.exs apps/retro_hex_chat/
COPY apps/retro_hex_chat_web/mix.exs apps/retro_hex_chat_web/
RUN --mount=type=cache,target=/root/.hex \
    mix deps.get --only prod && mix deps.compile

COPY apps/retro_hex_chat_web/assets/package.json apps/retro_hex_chat_web/assets/package-lock.json \
     apps/retro_hex_chat_web/assets/
RUN --mount=type=cache,target=/root/.npm \
    npm ci --prefix apps/retro_hex_chat_web/assets

COPY config config
COPY apps apps
COPY rel rel

RUN mix compile && \
    mix assets.deploy && \
    mix release retro_hex_chat

# ---- Run ----
FROM ${RUNNER_IMAGE}

RUN apt-get update -y && \
    apt-get install -y libstdc++6 openssl libncurses6 locales ca-certificates curl && \
    apt-get clean && rm -f /var/lib/apt/lists/*_* && \
    sed -i '/en_US.UTF-8/s/^# //g' /etc/locale.gen && locale-gen

ENV LANG=en_US.UTF-8 \
    LANGUAGE=en_US:en \
    LC_ALL=en_US.UTF-8 \
    MIX_ENV=prod

WORKDIR /app

RUN useradd --create-home app
USER app

COPY --from=builder --chown=app:app /app/_build/prod/rel/retro_hex_chat ./

# HTTP and WebSocket; TURN for P2P calls; TURN relays; channel conference media.
EXPOSE 4000
EXPOSE 3478/udp
EXPOSE 49152-49651/udp
EXPOSE 50000-50100/udp

HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=3 \
  CMD curl -sf "http://localhost:${PORT:-4000}/api/healthz" || exit 1

CMD ["bin/server"]
