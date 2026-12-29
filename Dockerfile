# syntax=docker/dockerfile:1
FROM dunglas/frankenphp:1-php8.5

# zip powers "download all as zip"; curl, fileinfo, mbstring and sessions ship with the image.
# Runs as www-data on :8080, so the low-port capability on the binary isn't needed:
# dropping it lets the container run with no capabilities at all (cap_drop: ALL).
RUN install-php-extensions zip \
 && cp "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini" \
 && setcap -r /usr/local/bin/frankenphp \
 && rm -rf /app/public \
 && mkdir -p /app/data /var/lib/php/sessions \
 && chown www-data:www-data /app/data /var/lib/php/sessions \
 && chown -R www-data:www-data /data/caddy /config/caddy

COPY docker/php.ini "$PHP_INI_DIR/conf.d/zz-app.ini"
COPY docker/Caddyfile /etc/frankenphp/Caddyfile
# Code stays owned by root: the app can read it but never modify it.
COPY public /app/public

# Uploads, login.json and config.php: mounted from the host (see compose.yaml).
ENV APP_DATA_DIR=/app/data

USER www-data
EXPOSE 8080

# robots.txt is answered by rewrite.php, so this exercises PHP, not just Caddy.
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/robots.txt || exit 1
