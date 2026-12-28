# Set default Python version (can be overridden at build time)
ARG PYTHON_VERSION=3.15.3-alpine3.25
ARG PYTHON_DIGEST=sha256:26d2dffd352142540cf826ffdaa865d49c5288052372d2893b2d33cc34fd8d19
ARG APSCHEDULER_VERSION=3.11.4
ARG AIOHTTP_VERSION=3.14.5

FROM docker.io/python:${PYTHON_VERSION}@${PYTHON_DIGEST} AS builder
# https://hub.docker.com/layers/library/python/3.15.3-alpine3.25/images/sha256-26d2dffd352142540cf826ffdaa865d49c5288052372d2893b2d33cc34fd8d19
# Previous
# https://hub.docker.com/layers/library/python/3.15-alpine3.24/images/sha256-a84283f1b91fb0cd42f88558f221bac04a09bf03648b6c7be41c47e076a15d12

# Re-declare args after FROM so they are available during this stage.
ARG APSCHEDULER_VERSION
ARG AIOHTTP_VERSION

# Create a non-root user and group
RUN addgroup -S sfcgroup && adduser -S sfcuser -G sfcgroup

# Builder-only toolchain for native wheel compilation.
RUN apk add --no-cache build-base libffi-dev python3-dev cmake c-ares-dev

USER sfcuser
WORKDIR /home/sfcuser

# Install Python packages to user site for sfcuser
COPY requirements.txt /tmp/sfc-requirements.txt
RUN pip install --user --no-cache-dir --upgrade --require-hashes \
    -r /tmp/sfc-requirements.txt

FROM docker.io/python:${PYTHON_VERSION}@${PYTHON_DIGEST}

LABEL maintainer="@scaleoutSean"
# For GHCR (GitHub Container Registry) metadata compliance
LABEL org.opencontainers.image.description="SFC - Performance metrics collector for NetApp SolidFire"

# Runtime-only packages (no compiler toolchain)
RUN apk add --no-cache ca-certificates libffi

# Copy CA certificates and install them to Alpine certificate store
# The certificates will be copied from the build context (not top level ./certs!)
COPY certs/ /usr/local/share/ca-certificates/
RUN update-ca-certificates

# Create a non-root user and group
RUN addgroup -S sfcgroup && adduser -S sfcuser -G sfcgroup

# Copy only installed Python packages from builder stage
COPY --from=builder --chown=sfcuser:sfcgroup /home/sfcuser/.local /home/sfcuser/.local

USER sfcuser
WORKDIR /home/sfcuser

# Copy sfc.py to the non-root user's home directory
COPY --chown=sfcuser:sfcgroup sfc.py /home/sfcuser/sfc.py

# Set PATH to include sfcuser's local bin
ENV PATH=/home/sfcuser/.local/bin:$PATH

ENTRYPOINT [ "python" , "/home/sfcuser/sfc.py" ]

# Alternative Alpine approaches: https://stackoverflow.com/questions/67231714/how-to-add-trusted-root-ca-to-docker-alpine
# ADD my-cert.pem /usr/local/share/ca-certificates/my-cert.crt
# RUN cat /usr/local/share/ca-certificates/my-cert.crt >> /etc/ssl/certs/ca-certificates.crt 

# How to run SFC from your Docker container:
# docker run --name=sfcdfasdfadfas ghcr.io/scaleoutsean/sfc/sfc:v2.3.4 -h
