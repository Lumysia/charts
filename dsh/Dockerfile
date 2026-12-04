ARG BASE_IMAGE=ghcr.io/trycua/linux:24.04

FROM ${BASE_IMAGE}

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
