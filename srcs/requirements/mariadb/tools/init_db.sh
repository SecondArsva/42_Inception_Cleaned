#!/bin/sh
set -eu

tmp_sql="$(mktemp)"
trap 'rm -f "$tmp_sql"' EXIT

cat > "$tmp_sql" <<-EOSQL
  CREATE DATABASE IF NOT EXISTS \`${MARIADB_DATABASE}\`;
  CREATE USER IF NOT EXISTS '${MARIADB_USER}'@'%' IDENTIFIED BY '${MARIADB_PASSWORD}';
  GRANT ALL PRIVILEGES ON \`${MARIADB_DATABASE}\`.* TO '${MARIADB_USER}'@'%';
  ALTER USER 'root'@'localhost' IDENTIFIED BY '${MARIADB_ROOT_PASSWORD}';
  FLUSH PRIVILEGES;
EOSQL

# mysqld temporal (socket, sin red)
mysqld --user=mysql --datadir=/var/lib/mysql --skip-networking --socket=/run/mysqld/mysqld.sock &
pid="$!"

# espera acotada a socket
i=0
while [ ! -S /run/mysqld/mysqld.sock ]; do
  i=$((i + 1))
  if [ "$i" -ge 15 ]; then
    echo "[mariadb] ERROR: temp mysqld did not create socket" >&2
    kill "$pid" 2>/dev/null || true
    exit 1
  fi
  sleep 1
done

# 1) intenta root sin password (primer arranque)
if mariadb --protocol=socket --socket=/run/mysqld/mysqld.sock -uroot < "$tmp_sql" 2>/dev/null; then
  :
else
  # 2) si root ya tenía password, usa el secret
  mariadb --protocol=socket --socket=/run/mysqld/mysqld.sock -uroot -p"${MARIADB_ROOT_PASSWORD}" < "$tmp_sql"
fi

# apagado limpio (con password; si aún no existía, ahora ya existe)
mariadb-admin --protocol=socket --socket=/run/mysqld/mysqld.sock -uroot -p"${MARIADB_ROOT_PASSWORD}" shutdown

wait "$pid" 2>/dev/null || true
