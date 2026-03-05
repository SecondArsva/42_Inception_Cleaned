#!/bin/sh
set -eu

SSL_DIR="/etc/nginx/ssl"
CERT="${SSL_DIR}/cert.pem"
KEY="${SSL_DIR}/key.pem"

mkdir -p "$SSL_DIR"

# No regenerar si ya existen
if [ -f "$CERT" ] && [ -f "$KEY" ]; then
  echo "[nginx] Certificate already exists"
  exit 0
fi

# CN típico: tu dominio del subject (debe venir por env_file)
: "${DOMAIN_NAME:?Missing DOMAIN_NAME}"

openssl req -x509 -nodes -newkey rsa:2048 \
  -keyout "$KEY" \
  -out "$CERT" \
  -days 365 \
  -subj "/C=ES/ST=Madrid/L=Madrid/O=42/OU=Inception/CN=${DOMAIN_NAME}"

echo "[nginx] Self-signed certificate generated for CN=${DOMAIN_NAME}"
