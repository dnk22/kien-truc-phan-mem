FROM postgres:17.7-bookworm
COPY infrastructure/postgres/init-databases.sh /docker-entrypoint-initdb.d/01-databases.sh
COPY infrastructure/postgres/healthcheck.sh /healthcheck.sh
# The upstream Bash entrypoint sources non-executable .sh files. Avoid relying
# on executable bits / shebang permissions inherited from Windows ZIP extraction.
RUN chmod 0644 /docker-entrypoint-initdb.d/01-databases.sh /healthcheck.sh
