# syntax=docker/dockerfile:1
FROM dunglas/frankenphp:1-php8.5

# zip powers "download all as zip"; curl, fileinfo, mbstring and sessions ship with the image.
RUN install-php-extensions zip \
 && cp "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini" \
 # Remove unnecessary capabilities from FrankenPHP as it runs on :8080
 && setcap -r /usr/local/bin/frankenphp \
 # Remove default files from web root
 && rm -rf /app/public \
 # Set up mount points, sessions, and file ownership
 && mkdir -p /app/data /var/lib/php/sessions \
 && chown www-data:www-data /app/data /var/lib/php/sessions \
 && chown -R www-data:www-data /data/caddy /config/caddy

# Copy in the app and its config files
COPY docker/php.ini "$PHP_INI_DIR/conf.d/zz-app.ini"
COPY docker/Caddyfile /etc/frankenphp/Caddyfile
COPY public /app/public

# When running inside Docker with a bind mount, the app should always point to /app/data, where the local folder is mounted
ENV APP_DATA_DIR=/app/data

USER www-data
EXPOSE 8080

# robots.txt is answered by rewrite.php; this ensures both Caddy and the PHP engine are OK
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/robots.txt || exit 1
