#!/bin/sh
set -eu

get_env() {
  var="$1"
  file_var="${var}_FILE"
  file_path="$(eval echo \$$file_var)"

  if [ -n "${file_path:-}" ] && [ -f "$file_path" ]; then
    export "$var"="$(cat "$file_path")"
  fi
}

get_env MARIADB_ROOT_PASSWORD
get_env MARIADB_PASSWORD

: "${MARIADB_ROOT_PASSWORD:?Missing MARIADB_ROOT_PASSWORD or MARIADB_ROOT_PASSWORD_FILE}"
: "${MARIADB_DATABASE:?Missing MARIADB_DATABASE}"
: "${MARIADB_USER:?Missing MARIADB_USER}"
: "${MARIADB_PASSWORD:?Missing MARIADB_PASSWORD or MARIADB_PASSWORD_FILE}"

# Runtime dirs
mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld /var/lib/mysql

# Fix: log dir expected by mysqld (avoid "Can't create file .../var/log/mysql/error.log")
mkdir -p /var/log/mysql
chown -R mysql:mysql /var/log/mysql

if [ ! -d "/var/lib/mysql/${MARIADB_DATABASE}" ]; then
  echo "[mariadb] Initializing database (first run)"
  mysql_install_db --user=mysql --datadir=/var/lib/mysql

  /usr/local/bin/init_db.sh

  echo "[mariadb] Initialization complete"
else
  echo "[mariadb] Database already exists, skipping init"
fi

# If CMD is mysqld, enforce mysql user
if [ "${1:-}" = "mysqld" ]; then
  shift
  exec mysqld --user=mysql --datadir=/var/lib/mysql "$@"
fi

exec "$@"
