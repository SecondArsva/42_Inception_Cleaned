FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    mariadb-server mariadb-client \
    ca-certificates \
 && rm -rf /var/lib/apt/lists/*

# Config
COPY conf/my.cnf /etc/mysql/mariadb.conf.d/99-inception.cnf

# Tools
COPY tools/entrypoint.sh /usr/local/bin/entrypoint.sh
COPY tools/init_db.sh /usr/local/bin/init_db.sh
RUN chmod +x /usr/local/bin/entrypoint.sh /usr/local/bin/init_db.sh

# Runtime dirs
RUN mkdir -p /run/mysqld \
 && chown -R mysql:mysql /run/mysqld /var/lib/mysql

EXPOSE 3306

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["mysqld"]
