# 120 Customs landing page

The page at **120customs.com**. It advertises the [tracker](https://tracker.120customs.com) and the upcoming forums. Plain static files, no build step.

```
public/      What visitors get: index.html, robots.txt, logo and icons
deploy.sh    Copies public/ to the server
```

## Run it locally

Start the tracker's stack (`docker compose up -d` in `../120-customs-tracker`) and open http://landing.localhost:8080. Or just open `public/index.html` through any static web server.

## Deploy

Copy `.env.example` to `.env` and fill in the server details (once), then for each release:

1. Work on `dev`, and merge it into `main`.
2. Tag and deploy:

```bash
git tag v1.0.0 main
git push origin main v1.0.0
./deploy.sh v1.0.0
```

The tag shows in the footer (locally it says `dev`). To roll back, deploy an earlier tag.

The files go to `/opt/120customs/landing` on the droplet. The tracker's Caddy serves them, because it holds ports 80 and 443 (see `docker/caddy/Caddyfile` in the tracker). Any address that isn't a file here redirects to the tracker, so older links keep working.

**First time:** deploy a tag before releasing the tracker version that adds the landing page, so the folder exists when Caddy starts. After that, the two deploy separately.

Files removed from `public/` stay on the server until deleted there.
