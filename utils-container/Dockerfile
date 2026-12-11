ARG INFLUXDB3_VERSION=3.12.3
FROM influxdb:${INFLUXDB3_VERSION}-core AS core

FROM debian:trixie-slim
ENV HOME=/home/influx
ENV INFLUXDB3_HOST_URL=https://influxdb:8181 \
    INFLUXDB3_TLS_CA=/etc/influxdb3/certs/ca.crt \
    INFLUXDB3_AUTH_TOKEN_FILE=/influxdb_tokens/sfc.token \
    INFLUX_DB=sfc
LABEL maintainer="@scaleoutSean"

RUN apt-get update && \
    apt-get install -y --no-install-recommends curl awscli ca-certificates && \
    curl -fsSL https://github.com/scaleoutsean/minio-client/releases/download/v1.0.6/minio-client-x64 -o /usr/local/bin/mc && \
    echo "e6461570edd08a8ebbad41183863c65d2aedd0ca12e69326dcc684a5122363c6  /usr/local/bin/mc" | sha256sum -c - && \
    chmod +x /usr/local/bin/mc && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Preserve the binary's relative lookup of its bundled Python runtime.
COPY --from=core /usr/bin/influxdb3 /usr/bin/influxdb3
COPY --from=core /usr/lib/influxdb3/ /usr/lib/influxdb3/

RUN groupadd --system influx && \
    useradd --system --home-dir /home/influx --shell /bin/bash --create-home --gid influx influx

COPY --chmod=755 entrypoint.sh /entrypoint.sh
COPY --chmod=755 influxdb3.sh /usr/local/bin/influxdb3

RUN printf "\\nalias influx='influxdb3'\\nalias influx-cli='influxdb3'\\n" >> /etc/bash.bashrc

USER influx
WORKDIR /home/influx
ENTRYPOINT ["/entrypoint.sh"]
CMD ["tail", "-f", "/dev/null"]
