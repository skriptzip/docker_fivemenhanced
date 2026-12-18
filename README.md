<h1><img src="assets/logo.png" height="40" align="absmiddle" alt=""> FiveM Enhanced Server Docker</h1>

[![Docker Image](https://img.shields.io/badge/docker-fivem--enhanced-blue.svg)](https://github.com/skriptzip/docker_fivemenhanced/pkgs/container/fivem-enhanced)
[![Build](https://github.com/skriptzip/docker_fivemenhanced/actions/workflows/build.yml/badge.svg)](https://github.com/skriptzip/docker_fivemenhanced/actions/workflows/build.yml)

A containerized FiveM server for **GTA Enhanced**, configured entirely through environment variables.

> Looking for the legacy GTA V server image? See [docker_fivem](https://github.com/skriptzip/docker_fivem).

## Features

- **Automatic updates:** a scheduled workflow checks for new FiveM artifacts every 6 hours, bumps the Dockerfile and publishes a new image
- **Env-based config:** `server.cfg` is rendered from a template inside the container, the mount is never written to
- **Single data mount:** everything lives in `/fivem-data`
- **Lean by default:** bundled `txadmin` and `chat` resources are removed unless enabled
- **Hardened:** runs as non-root, all capabilities dropped, `no-new-privileges`, resource limits and log rotation
- **Healthcheck:** probes `/info.json` on port 30120
- **Alpine Linux:** minimal base image

## Quick Start

```bash
git clone https://github.com/skriptzip/docker_fivemenhanced.git
cd docker_fivemenhanced
cp .env.example .env   # set LICENSE_KEY, RCON_PASSWORD, ...
docker compose up -d
```

Get a license key at [keymaster.fivem.net](https://keymaster.fivem.net).

Minimal `docker-compose.yml`:

```yaml
services:
  fivem:
    image: ghcr.io/skriptzip/fivem-enhanced:latest
    container_name: fivem-server
    restart: unless-stopped
    stop_grace_period: 46s
    ports:
      - "30120:30120/tcp"
      - "30120:30120/udp"
    volumes:
      - ./fivem-data:/fivem-data
    environment:
      - LICENSE_KEY=${LICENSE_KEY}
      - RCON_PASSWORD=${RCON_PASSWORD}
```

> **Note:** the bundled `docker-compose.yml` binds port 30120 to `127.0.0.1` (for use behind a firewall or proxy). Change it to `30120:30120` to make the server reachable from the internet.

To build the image locally instead of pulling it, use `docker compose -f docker-compose.build.yml up -d --build`.

## Configuration

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `LICENSE_KEY` | FiveM key from [keymaster.fivem.net](https://keymaster.fivem.net). **Required** | none |
| `SERVER_NAME` | Server name and project name | `FiveM Enhanced Server` |
| `SERVER_DESC` | Project description | `A FiveM Enhanced Server running in Docker` |
| `SERVER_TAGS` | Server list tags | `default` |
| `MAX_CLIENTS` | Max player slots | `32` |
| `LOCALE` | Server locale | `en-US` |
| `RCON_PASSWORD` | RCON password, change it | `changeme` |
| `STEAM_API_KEY` | Steam web API key | `none` |
| `WHITELIST` | `sv_whitelist` (0 or 1) | `0` |
| `PURE_LEVEL` | `sv_pureLevel` | `0` |
| `LOG_PATH` | `sv_logpath` | empty |
| `LOG_BANS` | `sv_logbans` | `1` |
| `LOG_HEARTBEATS` | `sv_logheartbeats` | `1` |
| `ENABLE_TXADMIN` | Keep the bundled txAdmin resource | `0` |
| `ENABLE_CHAT` | Keep the bundled chat resource | `0` |
| `NO_DEFAULT_CONFIG` | Skip the generated `server.cfg` (txAdmin mode) | unset |
| `GAME_BUILD`, `MYSQL_CONNECTION` | Used by the commented lines in the template, uncomment them there | unset |
| `DEBUG` | Print every shell command of the entrypoint | unset |

### Custom `server.cfg`

On first start `server.cfg.template` is copied to `fivem-data/`. Edit it freely: every `${VARIABLE}` in it is replaced with the matching environment variable at container start, so you can add your own variables and pass them in `environment:`. Add your resources at the bottom (`ensure myresource`).

### Volumes

| Path | Content |
|------|---------|
| `/fivem-data/server.cfg.template` | Config template |
| `/fivem-data/resources` | Your resources |
| `/fivem-data/data` | Server data |

## Versions

Images are rebuilt automatically for each new FiveM artifact.

- `ghcr.io/skriptzip/fivem-enhanced:latest` latest build
- `ghcr.io/skriptzip/fivem-enhanced:<build>` specific build number (pin this for production)
