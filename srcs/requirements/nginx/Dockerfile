FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    nginx openssl ca-certificates \
 && rm -rf /var/lib/apt/lists/*

# Nginx config
COPY conf/nginx.conf /etc/nginx/nginx.conf
COPY conf/site.conf /etc/nginx/conf.d/default.conf
COPY conf/ssl_params.conf /etc/nginx/snippets/ssl_params.conf

# Tools
COPY tools/entrypoint.sh /usr/local/bin/entrypoint.sh
COPY tools/gen_cert.sh /usr/local/bin/gen_cert.sh
RUN chmod +x /usr/local/bin/entrypoint.sh /usr/local/bin/gen_cert.sh \
 && mkdir -p /etc/nginx/ssl

EXPOSE 443

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["nginx", "-g", "daemon off;"]
