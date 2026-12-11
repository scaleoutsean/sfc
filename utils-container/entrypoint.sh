#!/bin/bash
set -euo pipefail

if [ "${S3_SETUP_ENABLED:-false}" = "true" ]; then
  : "${AWS_ACCESS_KEY_ID:?S3 access key is required}"
  : "${AWS_SECRET_ACCESS_KEY:?S3 secret key is required}"
  : "${S3_ENDPOINT:?S3 endpoint is required}"
  : "${BUCKET:?S3 bucket is required}"
  export AWS_CA_BUNDLE="${AWS_CA_BUNDLE:-$INFLUXDB3_TLS_CA}"
  export AWS_DEFAULT_REGION="${AWS_DEFAULT_REGION:-us-east-1}"

  s3_api() {
    aws --endpoint-url "$S3_ENDPOINT" s3api "$@"
  }

  log_file=$(mktemp)
  trap 'rm -f "$log_file"' EXIT
  for attempt in $(seq 1 12); do
    if s3_api list-buckets >"$log_file" 2>&1; then
      break
    fi
    if [ "$attempt" -eq 12 ]; then
      echo "S3 endpoint $S3_ENDPOINT is unavailable:" >&2
      cat "$log_file" >&2
      exit 1
    fi
    echo "Waiting for S3 endpoint $S3_ENDPOINT ($attempt/12)..."
    sleep 5
  done
  rm -f "$log_file"
  trap - EXIT

  if ! s3_api head-bucket --bucket "$BUCKET"; then
    s3_api create-bucket --bucket "$BUCKET"
  fi

  mkdir -p "$HOME/.mc/certs/CAs"
  cp "$AWS_CA_BUNDLE" "$HOME/.mc/certs/CAs/sfc.crt"
  mc alias set s3 "$S3_ENDPOINT" "$AWS_ACCESS_KEY_ID" "$AWS_SECRET_ACCESS_KEY" --api S3v4
  echo "Bucket $BUCKET ready at $S3_ENDPOINT"
else
  echo "S3 setup disabled; starting InfluxDB utilities only."
fi

exec "$@"
