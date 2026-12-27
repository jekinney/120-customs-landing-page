#!/usr/bin/env bash
# Put a release live: copies public/ from a tag to the droplet, where the tracker's
# Caddy serves it at https://120customs.com. Nothing restarts. Run in Git Bash:
#
#   ./deploy.sh v1.0.0
#
# The tag is shown in the footer. To roll back, deploy an earlier tag.
set -euo pipefail
cd "$(dirname "$0")"
# Server details stay out of git: copy .env.example to .env and fill it in.
if [ -f .env ]; then . ./.env; fi
HOST="${DEPLOY_HOST:?Set DEPLOY_HOST in .env (see .env.example)}"
KEY="${DEPLOY_KEY:?Set DEPLOY_KEY in .env (see .env.example)}"
DIR=/opt/120customs/landing

VERSION="${1:?Usage: ./deploy.sh v1.0.0}"
[[ "$VERSION" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "'$VERSION' is not a version like v1.0.0"; exit 1; }
git fetch -q origin main --tags
git merge-base --is-ancestor "refs/tags/$VERSION^{commit}" origin/main || { echo "$VERSION doesn't exist or isn't on main"; exit 1; }

src=$(mktemp -d)
trap 'rm -rf "$src"' EXIT
git archive "$VERSION" public | tar -x -C "$src"
sed -i "s#<span id=\"version\">dev</span>#<span id=\"version\">$VERSION</span>#" "$src/public/index.html"
grep -q "id=\"version\">$VERSION<" "$src/public/index.html" || { echo "Couldn't put the version in the footer"; exit 1; }

tar -c -C "$src/public" . | ssh -i "$KEY" -o IdentitiesOnly=yes -o BatchMode=yes "$HOST" \
  "mkdir -p $DIR && tar -x --no-same-owner --no-overwrite-dir -C $DIR && chmod -R a+rX $DIR"
echo "Copied $VERSION to $DIR"
