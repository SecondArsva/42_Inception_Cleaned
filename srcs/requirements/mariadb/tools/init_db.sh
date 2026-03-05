#!/bin/sh
set -eu

: "${MARIADB_ROOT_PASSWORD:?Missing MARIADB_ROOT_PASSWORD}"
: "${MARIADB_DATABASE:?Missing MARIADB_DATABASE}"
: "${MARIADB_USER:?Missing MARIADB_USER}"
: "${MARIADB_PASSWORD:?Missing MARIADB_PASSWORD}"

tmp_sql="$(mktemp)"
trap 'rm -f "$tmp_sql"' EXIT

cat > "$tmp_sql" <<-EOSQL
  ALTER USER 'root'@'localhost' IDENTIFIED BY '${MARIADB_ROOT_PASSWORD}';
  CREATE DATABASE IF NOT EXISTS \`${MARIADB_DATABASE}\`;
  CREATE USER IF NOT EXISTS '${MARIADB_USER}'@'%' IDENTIFIED BY '${MARIADB_PASSWORD}';
  GRANT ALL PRIVILEGES ON \`${MARIADB_DATABASE}\`.* TO '${MARIADB_USER}'@'%';
  FLUSH PRIVILEGES;
EOSQL

# --bootstrap: ejecuta SQL y sale (sin daemonizar, sin background)
mysqld --user=mysql --datadir=/var/lib/mysql --bootstrap --skip-networking < "$tmp_sql"
