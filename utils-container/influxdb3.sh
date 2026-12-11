#!/bin/sh
set -eu

case "${1:-}" in
  -h|--help|-V|--version) exec /usr/bin/influxdb3 "$@" ;;
esac

if [ -z "${INFLUXDB3_AUTH_TOKEN:-}" ]; then
  if [ ! -r "$INFLUXDB3_AUTH_TOKEN_FILE" ]; then
    echo "Cannot read InfluxDB token: $INFLUXDB3_AUTH_TOKEN_FILE. Check Core startup and token permissions." >&2
    exit 1
  fi
  INFLUXDB3_AUTH_TOKEN=$(cat "$INFLUXDB3_AUTH_TOKEN_FILE")
  if [ -z "$INFLUXDB3_AUTH_TOKEN" ]; then
    echo "InfluxDB token file is empty: $INFLUXDB3_AUTH_TOKEN_FILE" >&2
    exit 1
  fi
  export INFLUXDB3_AUTH_TOKEN
fi

exec /usr/bin/influxdb3 "$@"
