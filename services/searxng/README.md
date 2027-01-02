# SearXNG Service

Privacy-respecting metasearch engine at `https://search.<domain>`.

## Architecture

The service consists of two containers:
- **searxng-app**: SearXNG metasearch engine (web UI on port 8080)
- **searxng-redis**: Valkey instance backing the rate limiter and caches

## Configuration

- `config/settings.yml`: instance settings, built on SearXNG's packaged
  defaults (`use_default_settings: true`). `SEARXNG_BASE_URL` and
  `SEARXNG_SECRET` are injected via the container environment and the sops
  env file respectively.
