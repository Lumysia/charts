ARG BASE_IMAGE=ghcr.io/trycua/linux:24.04

FROM ${BASE_IMAGE}

ARG NODE_VERSION=24.24.0
ARG NODE_SHA256_AMD64=e18f625c59096773a08eabc889e41a9b44a265478ca3ad36441b66f8216dde17
ARG NODE_SHA256_ARM64=1d72b6c0f94bed300f455af7a57c373b1b899cf6768c51176b336a200db5de31
ARG TARGETARCH
RUN set -eu; \
    case "${TARGETARCH:-$(dpkg --print-architecture)}" in \
      amd64) arch=x64; sha="$NODE_SHA256_AMD64" ;; \
      arm64) arch=arm64; sha="$NODE_SHA256_ARM64" ;; \
      *) echo "unsupported arch" >&2; exit 1 ;; \
    esac; \
    curl -fsSL -o /tmp/node.tar.xz "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-${arch}.tar.xz"; \
    echo "${sha}  /tmp/node.tar.xz" | sha256sum -c -; \
    rm -rf /usr/local/lib/nodejs && mkdir -p /usr/local/lib/nodejs; \
    tar -xJf /tmp/node.tar.xz -C /usr/local/lib/nodejs --strip-components=1; \
    rm -f /tmp/node.tar.xz; \
    test "$(node --version)" = "v${NODE_VERSION}"

ARG DSH_VERSION=latest

RUN npm install --global --no-audit --no-fund "@deepseek-ai/dsh@${DSH_VERSION}" \
 && ln -sf "$(npm prefix --global)/bin/dsh" /usr/local/bin/dsh \
 && npm cache clean --force \
 && dsh --version | tee /etc/cua-image/dsh-version

RUN apt-get update \
 && apt-get install -y --no-install-recommends openssh-client \
 && rm -rf /var/lib/apt/lists/*

COPY files/start-dsh.sh /opt/dsh/start-dsh.sh
COPY files/seed-home.sh /opt/cua/entrypoint.d/50-dsh-home.sh
COPY files/dsh.healthcheck.sh /opt/cua/healthcheck.d/20-dsh.sh
COPY files/supervisor/dsh.conf /etc/supervisor/conf.d/dsh.conf

RUN chmod 0755 /opt/dsh/start-dsh.sh \
 && cp -a /home/cua /opt/dsh/home-skel \
 && printf '\n[include]\nfiles = /etc/supervisor/conf.d/*.conf\n' >>/etc/supervisor/supervisord.conf

ENV DSH_HOME=/home/cua/.dsh DSH_PORT=3080

EXPOSE 3080
