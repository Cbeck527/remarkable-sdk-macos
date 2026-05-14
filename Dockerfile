FROM ubuntu:24.04

ARG SDK_VERSION=5.6.75
ARG SDK_URL=https://storage.googleapis.com/remarkable-codex-toolchain/3.26.0.68/chiappa/remarkable-production-image-5.6.75-chiappa-public-x86_64-toolchain.sh

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8
ENV REMARKABLE_SDK_DIR=/opt/remarkable-sdk/${SDK_VERSION}
ENV REMARKABLE_SDK_ENV=/opt/remarkable-sdk/${SDK_VERSION}/environment-setup-cortexa55-remarkable-linux

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        bash \
        build-essential \
        ca-certificates \
        cmake \
        curl \
        file \
        git \
        locales \
        ninja-build \
        pkg-config \
        python3 \
        rsync \
        sudo \
        tar \
        xz-utils \
    && sed -i 's/^# *en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen \
    && locale-gen en_US.UTF-8 \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /opt/remarkable-sdk /tmp/remarkable-downloads \
    && curl -L --fail --retry 3 --retry-delay 2 \
        -o /tmp/remarkable-downloads/remarkable-toolchain.sh \
        "${SDK_URL}" \
    && chmod +x /tmp/remarkable-downloads/remarkable-toolchain.sh \
    && sh /tmp/remarkable-downloads/remarkable-toolchain.sh -y -d "${REMARKABLE_SDK_DIR}" \
    && test -f "${REMARKABLE_SDK_ENV}" \
    && rm -rf /tmp/remarkable-downloads

RUN printf '%s\n' \
        '#!/usr/bin/env bash' \
        'set -euo pipefail' \
        '' \
        '. "${REMARKABLE_SDK_ENV}"' \
        '' \
        'if [[ $# -eq 0 ]]; then' \
        '  exec bash --noprofile --norc -i' \
        'fi' \
        '' \
        'exec "$@"' \
        > /usr/local/bin/remarkable-sdk-exec \
    && chmod +x /usr/local/bin/remarkable-sdk-exec

WORKDIR /workspace/remarkable-sdk-macos

ENTRYPOINT ["/usr/local/bin/remarkable-sdk-exec"]
CMD ["bash", "--noprofile", "--norc", "-i"]
