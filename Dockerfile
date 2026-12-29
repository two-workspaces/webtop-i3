FROM linuxserver/webtop:ubuntu-i3-58d4dddb-ls306

# Fail the build if a security update has not reached the mirror.
# Chromium comes from the base. The base moves the package's /usr/bin/chromium to chromium-browser
# and puts its own launcher in its place, so an apt upgrade of Chromium here has to repeat that move
# (and must not make it when apt had nothing to upgrade: it would overwrite the browser).
ARG PASSWD_MIN=1:4.17.4-2ubuntu3.2
ARG SUDO_MIN=1.9.17p2-1ubuntu3.4
ARG CHROMIUM_MIN=156.0.8078.159-1xtradeb1.2604.1
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --only-upgrade passwd login.defs sudo \
 && rm -rf /var/lib/apt/lists/* \
 && dpkg --compare-versions "$(dpkg-query -W -f='${Version}' passwd)" ge "$PASSWD_MIN" \
 && dpkg --compare-versions "$(dpkg-query -W -f='${Version}' sudo)" ge "$SUDO_MIN" \
 && dpkg --compare-versions "$(dpkg-query -W -f='${Version}' chromium)" ge "$CHROMIUM_MIN"

# MAX_RES capped the old base's Xvfb (15360x8640 pinned ~600 MB). Selkies 2.3 starts its own
# Xvfb and sizes the screen to the viewer's window; a 4K window peaked at 331-487 MB under a
# 512 MB limit in testing, with no OOM kill, so nothing is locked. Kept for older bases.
ENV MAX_RES=3840x2160

# The Selkies 2.3 base has no nginx: Selkies serves the desktop itself, asking for
# CUSTOM_USER / PASSWORD (basic auth) on everything but its own GET /api/health, the template's
# healthcheck path. It listens on loopback :3002 here, behind railway-proxy on Railway's port, which
# relays it untouched and keeps answering the old /healthcheck path that services deployed from
# this repo still probe after an update.
ENV CUSTOM_PORT=3002 SELKIES_ADDR=127.0.0.1
COPY root/ /
RUN chmod +x /custom-services.d/drop-file-cache /custom-services.d/railway-proxy /usr/local/bin/drop-file-cache /usr/local/bin/railway-proxy
