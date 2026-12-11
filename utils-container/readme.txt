InfluxDB utilities (Core 3.12)
============================

Start or rebuild from the repository root:

  docker compose build utils
  docker compose up -d --no-deps utils
  docker compose exec utils bash

Canonical paths inside utils (independent of host directory names):
  CLI:       /usr/local/bin/influxdb3 (wrapper for /usr/bin/influxdb3)
  Runtime:   /usr/lib/influxdb3/python (private bundled Python, not system Python)
  CA:        /etc/influxdb3/certs/ca.crt
  Token:     /influxdb_tokens/sfc.token (read-only mount)
  Home:      /home/influx

The CLI and bundled Python come from the versioned official Core image,
selected by INFLUXDB3_VERSION in .env. The quick installer is interactive
and installs under ~/.influxdb, so it is not used in this Docker build.
There is no setup.sh to source and no Python path override to configure.

The wrapper reads the token on each invocation, unless INFLUXDB3_AUTH_TOKEN
is already set. Missing, unreadable, or empty token files are errors.
Core must have bootstrapped its token before authenticated commands work.
The host token directory needs group read/execute access for INFLUXDB_GID;
Compose adds that group to utils. Never print the token or commit it.

CLI examples (run from the host):

  docker compose exec utils influxdb3 --version
  docker compose exec utils influxdb3 query --database sfc "SHOW TABLES"
  docker compose exec utils influxdb3 query --database sfc "SHOW COLUMNS IN schedules"
  docker compose exec utils influxdb3 query --database sfc "SELECT * FROM accounts LIMIT 1"
  docker compose exec utils influxdb3 query --database sfc "SELECT cluster, name, latency_usec, time FROM volume_performance LIMIT 3"

Use your configured database name instead of sfc if different.
Interactive Bash also provides influx and influx-cli aliases.

SQL API example (inside utils):

  curl --fail-with-body --cacert "$INFLUXDB3_TLS_CA" \
    --header "Authorization: Bearer $(cat "$INFLUXDB3_AUTH_TOKEN_FILE")" \
    --get "$INFLUXDB3_HOST_URL/api/v3/query_sql" \
    --data-urlencode "db=$INFLUX_DB" \
    --data-urlencode "q=SELECT * FROM accounts LIMIT 2"

S3 is optional. Start with docker-compose.s3.yaml to enable bucket setup
and the mc alias s3. AWS CLI uses the overlay's environment credentials;
mc stores its alias privately under /home/influx/.mc. No credentials are
written into the host S3 data directory.
