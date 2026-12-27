#!/usr/bin/env bash
# Put the landing page live: copies public/ to the droplet, where the tracker's
# Caddy serves it at https://120customs.com. Nothing restarts. Run in Git Bash.
set -euo pipefail
cd "$(dirname "$0")"
# Server details stay out of git: copy .env.example to .env and fill it in.
if [ -f .env ]; then . ./.env; fi
HOST="${DEPLOY_HOST:?Set DEPLOY_HOST in .env (see .env.example)}"
KEY="${DEPLOY_KEY:?Set DEPLOY_KEY in .env (see .env.example)}"
DIR=/opt/120customs/landing

tar -c -C public . | ssh -i "$KEY" -o IdentitiesOnly=yes -o BatchMode=yes "$HOST" \
  "mkdir -p $DIR && tar -x --no-same-owner --no-overwrite-dir -C $DIR && chmod -R a+rX $DIR"
echo "Copied to $DIR"
