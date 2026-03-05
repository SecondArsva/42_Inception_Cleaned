FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    php-fpm php-mysql php-cli php-curl php-gd php-mbstring php-xml php-zip \
    mariadb-client \
    curl ca-certificates unzip \
 && rm -rf /var/lib/apt/lists/*

# Verificación dura: si no existe, el build falla (mejor aquí que en runtime)
RUN command -v php-fpm8.2 >/dev/null

# wp-cli
RUN curl -fsSL -o /usr/local/bin/wp https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
 && chmod +x /usr/local/bin/wp \
 && /usr/local/bin/wp --info >/dev/null

# PHP-FPM config
COPY conf/php.ini /etc/php/8.2/fpm/conf.d/99-inception.ini
COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf

# Tools
COPY tools/entrypoint.sh /usr/local/bin/entrypoint.sh
COPY tools/wp_setup.sh /usr/local/bin/wp_setup.sh
RUN chmod +x /usr/local/bin/entrypoint.sh /usr/local/bin/wp_setup.sh

# WordPress dir + PHP runtime
RUN mkdir -p /var/www/html /run/php \
 && chown -R www-data:www-data /var/www/html

EXPOSE 9000

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["php-fpm8.2", "-F"]
