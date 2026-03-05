#!/bin/sh
set -eu

# ---------- helpers ----------
get_env() {
  var="$1"
  file_var="${var}_FILE"
  file_path="$(eval echo \$$file_var)"

  if [ -n "${file_path:-}" ] && [ -f "$file_path" ]; then
    export "$var"="$(cat "$file_path")"
  fi
}

# ---------- secrets ----------
get_env WP_DB_PASSWORD
get_env WP_ADMIN_PASSWORD
get_env WP_USER_PASSWORD

# ---------- sanity checks ----------
: "${WP_DB_HOST:?Missing WP_DB_HOST}"
: "${WP_DB_PORT:?Missing WP_DB_PORT}"
: "${WP_DB_NAME:?Missing WP_DB_NAME}"
: "${WP_DB_USER:?Missing WP_DB_USER}"
: "${WP_DB_PASSWORD:?Missing WP_DB_PASSWORD or WP_DB_PASSWORD_FILE}"

: "${WP_URL:?Missing WP_URL}"
: "${WP_ADMIN_USER:?Missing WP_ADMIN_USER}"
: "${WP_ADMIN_EMAIL:?Missing WP_ADMIN_EMAIL}"
: "${WP_ADMIN_PASSWORD:?Missing WP_ADMIN_PASSWORD or WP_ADMIN_PASSWORD_FILE}"

# ---------- wait for MariaDB (REAL check, with auth) ----------
i=0
while :; do
  if mysql \
    -h"$WP_DB_HOST" \
    -P"$WP_DB_PORT" \
    -u"$WP_DB_USER" \
    -p"$WP_DB_PASSWORD" \
    -e "SELECT 1;" >/dev/null 2>&1; then
    break
  fi

  i=$((i + 1))
  if [ "$i" -ge 30 ]; then
    echo "[wordpress] ERROR: MariaDB not reachable/auth failed at ${WP_DB_HOST}:${WP_DB_PORT}" >&2
    exit 1
  fi

  sleep 1
done

# ---------- setup WordPress (idempotent) ----------
/usr/local/bin/wp_setup.sh

# ---------- start php-fpm ----------
exec php-fpm8.2 -F
