#!/bin/sh
set -eu

WP_PATH="/var/www/html"

: "${WP_DB_HOST:?Missing WP_DB_HOST}"
: "${WP_DB_PORT:?Missing WP_DB_PORT}"
: "${WP_DB_NAME:?Missing WP_DB_NAME}"
: "${WP_DB_USER:?Missing WP_DB_USER}"
: "${WP_DB_PASSWORD:?Missing WP_DB_PASSWORD}"

: "${WP_URL:?Missing WP_URL}"
: "${WP_TITLE:=Inception}"
: "${WP_ADMIN_USER:?Missing WP_ADMIN_USER}"
: "${WP_ADMIN_EMAIL:?Missing WP_ADMIN_EMAIL}"
: "${WP_ADMIN_PASSWORD:?Missing WP_ADMIN_PASSWORD}"

: "${WP_USER_USER:=}"
: "${WP_USER_EMAIL:=}"
: "${WP_USER_PASSWORD:=}"

# Siempre trabaja desde el directorio WP
mkdir -p "$WP_PATH"
cd "$WP_PATH"

if [ -f "$WP_PATH/wp-config.php" ]; then
  echo "[wordpress] Already configured, skipping setup"
  exit 0
fi

echo "[wordpress] Downloading and configuring WordPress"

wp core download --allow-root --path="$WP_PATH"

wp config create \
  --allow-root \
  --path="$WP_PATH" \
  --dbname="$WP_DB_NAME" \
  --dbuser="$WP_DB_USER" \
  --dbpass="$WP_DB_PASSWORD" \
  --dbhost="${WP_DB_HOST}:${WP_DB_PORT}"

wp core install \
  --allow-root \
  --path="$WP_PATH" \
  --url="$WP_URL" \
  --title="$WP_TITLE" \
  --admin_user="$WP_ADMIN_USER" \
  --admin_password="$WP_ADMIN_PASSWORD" \
  --admin_email="$WP_ADMIN_EMAIL"

if [ -n "$WP_USER_USER" ] && [ -n "$WP_USER_EMAIL" ] && [ -n "$WP_USER_PASSWORD" ]; then
  wp user create \
    --allow-root \
    --path="$WP_PATH" \
    "$WP_USER_USER" "$WP_USER_EMAIL" \
    --user_pass="$WP_USER_PASSWORD"
fi

chown -R www-data:www-data "$WP_PATH"
echo "[wordpress] Setup completed"
