# Disperse

Personal file server built for ShareX.

A fork of [JoeGandy/ShareX-Custom-Upload](https://github.com/JoeGandy/ShareX-Custom-Upload), updated for FrankenPHP (Caddy + PHP 8.5).

## Layout
```
public/          The app (PHP, JS, CSS)
docker/          Caddyfile and php.ini for the image
Dockerfile       Simple Dockerfile 
compose.yaml     Sample Docker Compose configuration
```

## Data Storage

When using Docker, all file data is stored using a bind mount, mounted at `/app/data` (the default `APP_DATA_DIR`) inside the image.

| Host path (`$DATA_DIR`)  | What                                    |
|--------------------------|-----------------------------------------|
| `u/`                     | uploads       |
| `login.json`             | account data (usernames, password hashes, remember-me tokens) |
| `config.php`             | settings, including the ShareX upload keys |
| `backups/`               | ZIPs for the "download all" feature, if `enable_zip_dump` is on |

The container runs as `www-data` (uid 33), so the data folder must be writable by uid 33.

## Run

```sh
docker network create edge        # or use any network with a reverse proxy/ingress
docker compose up -d --build
docker compose logs -f
```

The example `compose.yaml` assumes Traefik is in use and sets rules and entrypoints accordingly.
The example sets Traefik up for a publicly accessible instance on `i.override.online` with entrypoints via Tailscale and a Cloudflare Tunnel.

## License

MIT, as upstream. See [LICENSE](LICENSE).
