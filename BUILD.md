# Docker versions and builds

Copy `.env.example` to `.env` and set your credentials and SolidFire MVIP. Docker Compose reads these version variables from `.env`; shell environment variables override them. The defaults below apply when the variables are unset.

| Variable | Default | Used by |
| --- | --- | --- |
| `INFLUXDB3_VERSION` | `3.12.3` | Official InfluxDB Core image and utils CLI binary |
| `INFLUXDB3_DIGEST` | `6fd07d89ea46…` | Manifest-list digest for that Core image. Hex only; the utils Dockerfile adds the `sha256:` prefix. Override it when you change `INFLUXDB3_VERSION`. |
| `INFLUXDB3_EXPLORER_VERSION` | `1.12.0` | Official Explorer image |
| `VERSITY_S3GW_IMAGE` | `docker.io/versity/versitygw:v1.12.0` | Optional S3 overlay |

`INFLUXDB3_BUILD_VERSION` and `VERSITY_S3GW_VERSION` no longer select versions. Remove them from older `.env` files. `PYTHON_VERSION`, `PYTHON_DIGEST`, `APSCHEDULER_VERSION`, and `AIOHTTP_VERSION` configure the SFC build; `GRAFANA_VERSION` selects the Grafana image. The default Python digest is for `linux/amd64`; other architectures require an appropriate `PYTHON_DIGEST` override.

In `.env`, use separate new directories for data and tokens. If you're a new user starting from v2.2.7 or later you may **omit** `312` (it's an example for those upgrading from before v2.2.7 who want to keep their old InfluxDB data in the paths without `312`) or use these paths if you wish.

```sh
INFLUXDB_DATA_DIR=./data/influxdb312
INFLUXDB_TOKEN_DIR=./data/influxdb_tokens312
```

For the default `INFLUXDB_UID=1000` and `INFLUXDB_GID=1000`, prepare them with:

```sh
mkdir -p data/influxdb312 data/influxdb_tokens312
sudo chown 1000:1000 data/influxdb312 data/influxdb_tokens312
chmod 750 data/influxdb312 data/influxdb_tokens312
```

Both directories require owner write and execute permissions. The TLS key must also be readable by the configured UID. Certificates are mounted under `/etc/influxdb3/certs` because the official image's private home directory is not traversable by an overridden UID. The `utils` image's ownership of `/home/influx` does not affect these bind mounts.

Generate a session key once with `openssl rand -hex 32` and save its output as `SESSION_SECRET_KEY` in `.env`. Compose passes this to Explorer; adding it only to `.env` without the Compose environment entry is not enough. Keep the key private and unchanged across restarts and upgrades. An empty value uses ephemeral sessions; changing the key invalidates existing sessions.

```sh
docker compose build sfc utils
docker compose pull influxdb explorer
docker compose up -d
```

You may need to run `sudo chown 1000:1000 data/explorer/db/sqlite.db` if InfluxDB Explorer can't get access to it.

Changing the InfluxDB version requires a matching `INFLUXDB3_DIGEST` and a rebuild of `utils`; Core and Explorer use upstream images directly. To run Versity as a separate, optional service:

```sh
docker compose -f docker-compose.yaml -f docker-compose.s3.yaml up -d
```

The overlay does not change InfluxDB's local file storage to S3.

## InfluxDB upgrades

InfluxDB 3.10 migrates the catalog in one direction; 3.9 cannot read it afterward. Version 3.12 also prevents rollback to 3.11 without a catalog backup. Use a fresh data directory for a disposable trial or follow the
[upstream upgrade instructions](https://docs.influxdata.com/influxdb3/core/admin/upgrade/) before starting on existing data.

The Compose stack uses a preconfigured offline admin token. Before starting, create the configured data and token directories and ensure they and the InfluxDB TLS key are accessible to `INFLUXDB_UID` and `INFLUXDB_GID`
(default `1000:1000`). For the default paths:

```sh
mkdir -p data/influxdb data/influxdb_tokens
```

Set the UID and GID in `.env` to match their owner where necessary. The bootstrap creates `admin.json` and `sfc.token` in the token directory before starting the server. They contain the same admin credential; keep both
private and retain them across restarts. The recovery endpoint is not enabled. Older container logs may contain credentials and should also be protected.

An existing database from the previous bootstrap has no `admin.json`. The new bootstrap refuses to start against existing data or an old token in that case; it does not delete or migrate them. To start fresh, set
`INFLUXDB_DATA_DIR` and `INFLUXDB_TOKEN_DIR` to new empty directories in `.env` and create those directories before starting. Migrate credentials explicitly if existing data must be retained.

An old `sfc.token` in the previous directory is harmless once Compose points to a new token directory; its timestamp alone does not indicate whether a credential is valid. To check the old default path, run:

```sh
python3 scripts/archive-legacy-influxdb-token.py
```

To archive the unused file, first run `docker compose down` **without `-v`**, then repeat the command with `--archive` and bring the stack back up. The script moves only a standalone legacy `data/influxdb_tokens/sfc.token` into a private archive under `data/`; it leaves database files and the active token directory alone.

## Grafana HTTPS startup

Grafana needs both `certs/grafana/grafana.crt` and `certs/grafana/grafana.key` to start its HTTPS listener, independently of InfluxDB. If the key is missing, restore the matching key from backup or, with the existing CA key and certificate in `certs/_master`, regenerate only Grafana's pair:

```sh
python3 certs/_master/gen_ca_tls_certs.py --service grafana
sudo chown 472 certs/grafana/grafana.key
sudo chmod 600 certs/grafana/grafana.key
docker compose up -d grafana
```

## Downsampling

Automatic downsampling is now disabled. The former custom plugin used `INSERT INTO`, which Core 3.12.3 rejects. `influxdb/downsampling-config.yaml` records the former schedules for a future replacement; it is not loaded by Core. Open an Issue if you need it.

## Additional collectors

Additional collectors can connect to an existing InfluxDB deployment using their own databases and tokens. Configure the database, TLS CA, and token for each collector; database creation requires appropriate admin permissions.
