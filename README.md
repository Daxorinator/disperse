# i.override.online

Personal file and image host for ShareX: uploads, a gallery, a text viewer.
A fork of [JoeGandy/ShareX-Custom-Upload](https://github.com/JoeGandy/ShareX-Custom-Upload) 2.1.1,
run as a FrankenPHP (Caddy + PHP 8.5) container behind Traefik.

## Layout

```
public/          the app (PHP, JS, CSS): baked into the image, read-only at runtime
docker/          Caddyfile and php.ini for the image
Dockerfile
compose.yaml     joins the shared `edge` network; Traefik routes i.override.online here
```

## Code and data are separate

The image holds only code. Everything the app writes lives on the host and is mounted
at `/app/data` (`APP_DATA_DIR`). All data paths go through `data_dir()` in `public/paths.php`.

| Host path (`$DATA_DIR`)  | What                                    |
|--------------------------|-----------------------------------------|
| `u/`                     | uploads (served by `rewrite.php`)       |
| `login.json`             | account: password hash, remember-me tokens |
| `config.php`             | settings, including the ShareX upload key (start from `public/config.example.php`) |
| `backups/`               | "download all" zips, if `enable_zip_dump` is on |

PHP sessions live in the `sessions` Docker volume, so logins survive rebuilds.

`DATA_DIR` defaults to `/var/www/i.override.online`, the folder the old apt FrankenPHP
serves. Both can run against it at the same time. After the cutover, move the data
(`u/`, `login.json`, `config.php`) to a dedicated folder such as `/srv/i.override.online`
and set `DATA_DIR` in `.env`.

The container runs as `www-data` (uid 33), so the data folder must be writable by uid 33.

## Run

```sh
docker network create edge        # once, shared with the edge stack
docker compose up -d --build
docker compose logs -f
```

Routing comes from the labels in `compose.yaml`: the service is called `i`, so Traefik's
`defaultRule` serves it at `i.override.online` on both entry points (tailnet and the
Cloudflare tunnel). There are no host ports.

## Differences from upstream

- Data is read and written through `data_dir()`, outside the code.
- The self-updater and its GitHub version check are removed; changes come through this repo.
- The web app manifest is built on request instead of written to disk.
- No `.htaccess`: Caddy ignores it, and the Caddyfile blocks the private files instead.
- Remember-me cookie is Secure/HttpOnly/SameSite; raw uploads are served with a sandbox CSP.

## License

MIT, as upstream. See [LICENSE](LICENSE).
