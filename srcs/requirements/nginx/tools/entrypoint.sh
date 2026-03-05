#!/bin/sh
set -eu

# Genera cert si falta (idempotente)
if [ ! -f /etc/nginx/ssl/cert.pem ] || [ ! -f /etc/nginx/ssl/key.pem ]; then
  echo "[nginx] Generating certificate"
  /usr/local/bin/gen_cert.sh
else
  echo "[nginx] Certificate already exists"
fi

exec "$@"
