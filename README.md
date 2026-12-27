# 120 Customs landing page

The page at **120customs.com**. It advertises the [tracker](https://tracker.120customs.com) and the upcoming forums. Plain static files, no build step.

```
public/      What visitors get: index.html, robots.txt, logo and icons
deploy.sh    Copies public/ to the server
```

## Run it locally

Start the tracker's stack (`docker compose up -d` in `../120-customs-tracker`) and open http://landing.localhost:8080. Or just open `public/index.html` through any static web server.

## Deploy

Copy `.env.example` to `.env` and fill in the server details (once), then:

```bash
./deploy.sh
```

The files go to `/opt/120customs/landing` on the droplet. The tracker's Caddy serves them, because it holds ports 80 and 443 (see `docker/caddy/Caddyfile` in the tracker). Any address that isn't a file here redirects to the tracker, so older links keep working.

**First time:** run `./deploy.sh` before releasing the tracker version that adds the landing page, so the folder exists when Caddy starts. After that, the two deploy separately.

Files removed from `public/` stay on the server until deleted there.
