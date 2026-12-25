ARG INFLUXDB3_VERSION=3.12.3
# Manifest list for influxdb:3.12.3-core. Hex only; the FROM line adds the sha256: prefix.
# https://hub.docker.com/layers/library/influxdb/3.12.3-core/images/sha256-6fd07d89ea46a63709c16eb79cb7ec264292373c1437bb1432c6a880700a16de
ARG INFLUXDB3_DIGEST=6fd07d89ea46a63709c16eb79cb7ec264292373c1437bb1432c6a880700a16de
FROM influxdb:${INFLUXDB3_VERSION}-core@sha256:${INFLUXDB3_DIGEST} AS core

# debian:trixie-slim manifest list
# https://hub.docker.com/layers/library/debian/trixie-slim/images/sha256-8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0
FROM debian:trixie-slim@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979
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
