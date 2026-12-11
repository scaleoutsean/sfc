#!/bin/sh
set -eu
umask 027

token_dir=/influxdb_tokens
admin_file="$token_dir/admin.json"
token_file="$token_dir/sfc.token"
data_dir=/var/lib/influxdb3

if [ ! -f "$admin_file" ]; then
  if [ -e "$token_file" ] || [ -n "$(find "$data_dir" -mindepth 1 -maxdepth 1 -print -quit)" ]; then
    echo "Existing InfluxDB data or token found without an offline admin token." >&2
    echo "Use fresh data and token directories, or migrate credentials explicitly." >&2
    exit 1
  fi
  temp_file=$(mktemp "$token_dir/.admin.XXXXXX")
  trap 'rm -f "$temp_file"' EXIT
  influxdb3 create token --admin --offline --output-file "$temp_file" >/dev/null
  if ! grep -q '"token"[[:space:]]*:[[:space:]]*"apiv3_' "$temp_file"; then
    echo "Offline admin token generation failed" >&2
    exit 1
  fi
  mv "$temp_file" "$admin_file"
  trap - EXIT
fi

token=$(sed -n 's/^[[:space:]]*"token":[[:space:]]*"\([^"]*\)".*/\1/p' "$admin_file")
case "$token" in
  apiv3_*) ;;
  *) echo "Invalid offline admin token file: $admin_file" >&2; exit 1 ;;
esac

if [ -e "$token_file" ]; then
  if [ "$(cat "$token_file")" != "$token" ]; then
    echo "SFC token does not match the offline admin token." >&2
    exit 1
  fi
else
  temp_file=$(mktemp "$token_dir/.sfc.XXXXXX")
  trap 'rm -f "$temp_file"' EXIT
  printf '%s' "$token" > "$temp_file"
  chmod 640 "$temp_file"
  mv "$temp_file" "$token_file"
  trap - EXIT
fi
unset token

mkdir -p "$data_dir/plugins"
exec influxdb3 serve \
  --node-id="${NODE_ID:-node0}" \
  --object-store=file \
  --data-dir="$data_dir" \
  --plugin-dir="$data_dir/plugins" \
  --admin-token-file="$admin_file" \
  --tls-key="$TLS_KEY" \
  --tls-cert="$TLS_CERT" \
  --tls-minimum-version="${TLS_MIN_VERSION:-tls-1.3}" \
  --http-bind="${HTTP_BIND:-0.0.0.0:8181}" \
  --wal-flush-interval="${WAL_FLUSH_INTERVAL:-30s}"
