#!/bin/sh
# Writes .env for docker-compose.prod.yml with every secret generated.
#
#   deploy/selfhost/generate-env.sh chat.example.com [public-ip] [admin-nick]
#
# The public IP is looked up when not given. An existing .env is never
# overwritten.
set -eu

cd "$(dirname "$0")/../.."

domain="${1:?usage: generate-env.sh <domain> [public-ip] [admin-nick]}"
ip="${2:-$(curl -fsS https://api.ipify.org 2>/dev/null || echo "")}"
nick="${3:-admin}"

if [ -e .env ]; then
  echo ".env already exists; move it away first." >&2
  exit 1
fi

if [ -z "$ip" ]; then
  echo "Could not find this server's public IP; pass it as the second argument." >&2
  exit 1
fi

hex() { openssl rand -hex "$1"; }

sed \
  -e "s|^PHX_HOST=.*|PHX_HOST=${domain}|" \
  -e "s|^TURN_RELAY_IP=.*|TURN_RELAY_IP=${ip}|" \
  -e "s|^SFU_PUBLIC_IP=.*|SFU_PUBLIC_IP=${ip}|" \
  -e "s|^ROOT_ADMINS=.*|ROOT_ADMINS=${nick}|" \
  -e "s|^SECRET_KEY_BASE=.*|SECRET_KEY_BASE=$(openssl rand -base64 48 | tr -d '\n')|" \
  -e "s|^POSTGRES_PASSWORD=.*|POSTGRES_PASSWORD=$(hex 24)|" \
  -e "s|^TURN_SECRET=.*|TURN_SECRET=$(hex 32)|" \
  -e "s|^TURN_NONCE_SECRET=.*|TURN_NONCE_SECRET=$(hex 32)|" \
  -e "s|^DASHBOARD_PASSWORD=.*|DASHBOARD_PASSWORD=$(hex 16)|" \
  -e "s|^GARAGE_RPC_SECRET=.*|GARAGE_RPC_SECRET=$(hex 32)|" \
  -e "s|^GARAGE_ADMIN_TOKEN=.*|GARAGE_ADMIN_TOKEN=$(hex 32)|" \
  -e "s|^CHAT_UPLOAD_S3_ACCESS_KEY_ID=.*|CHAT_UPLOAD_S3_ACCESS_KEY_ID=GK$(hex 12)|" \
  -e "s|^CHAT_UPLOAD_S3_SECRET_ACCESS_KEY=.*|CHAT_UPLOAD_S3_SECRET_ACCESS_KEY=$(hex 32)|" \
  deploy/selfhost/env.example > .env

chmod 600 .env
echo "Wrote .env for ${domain} (public IP ${ip}, admin ${nick})."
echo "Next: docker compose -f docker-compose.prod.yml up -d --build"
