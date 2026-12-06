#!/usr/bin/env bash
# AoE Forever lobby server: install inside a Proxmox LXC (Ubuntu 24.04 or Debian 12).
# Installs packages, the server code and a one-shot first-boot setup. It does NOT create
# passwords or the database: aoe-forever-firstboot.service does that on the container's
# first start, so a template made from this container has no shared secrets.
#
#   AOEF_REPO=https://github.com/BookerSoft/aoe-forever AOEF_REF=main bash install.sh
set -euo pipefail

AOEF_REPO="${AOEF_REPO:-https://github.com/BookerSoft/aoe-forever}"
AOEF_REF="${AOEF_REF:-main}"
APP=/opt/aoe-forever
ETC=/etc/aoe-forever

[ "$(id -u)" = 0 ] || { echo "run as root" >&2; exit 1; }
export DEBIAN_FRONTEND=noninteractive

. /etc/os-release
case "$ID" in
  ubuntu) DB_PKG=mysql-server ;;
  debian) DB_PKG=mariadb-server ;;
  *) echo "unsupported OS: $ID (use Ubuntu 24.04 or Debian 12)" >&2; exit 1 ;;
esac

echo "== packages"
apt-get update
apt-get install -y --no-install-recommends \
  ca-certificates git curl openssl "$DB_PKG" rabbitmq-server \
  python3 python3-venv python3-dev build-essential libxml2-dev libxslt1-dev

echo "== code ($AOEF_REPO @ $AOEF_REF)"
id aoef >/dev/null 2>&1 || useradd --system --home "$APP" --shell /usr/sbin/nologin aoef
if [ -d "$APP/src/.git" ]; then
  git -C "$APP/src" fetch -q origin "$AOEF_REF" && git -C "$APP/src" checkout -q FETCH_HEAD
else
  mkdir -p "$APP"
  git clone -q --depth 1 --branch "$AOEF_REF" "$AOEF_REPO" "$APP/src"
fi

echo "== python venv"
python3 -m venv "$APP/venv"
"$APP/venv/bin/pip" install -q --upgrade pip wheel
"$APP/venv/bin/pip" install -q -r "$APP/src/server/requirements.txt"
"$APP/venv/bin/pip" install -q cryptography   # MySQL 8 caching_sha2_password auth
"$APP/venv/bin/pip" install -q -e "$APP/src/server"
chown -R aoef:aoef "$APP"

echo "== config, scripts, services"
install -d -m 750 -o root -g aoef "$ETC"
install -d -o aoef -g aoef /content /content/replays   # the server writes replay metadata here (hardcoded path)
install -m 755 "$APP/src/deploy/proxmox/firstboot.sh" /usr/local/sbin/aoe-forever-firstboot
install -m 755 "$APP/src/deploy/proxmox/migrate.sh" /usr/local/sbin/aoe-forever-migrate
install -m 644 "$APP/src/deploy/proxmox/aoe-forever-server.service" /etc/systemd/system/
install -m 644 "$APP/src/deploy/proxmox/aoe-forever-firstboot.service" /etc/systemd/system/
systemctl daemon-reload
systemctl enable aoe-forever-firstboot.service aoe-forever-server.service
systemctl enable mysql 2>/dev/null || systemctl enable mariadb
systemctl enable rabbitmq-server

echo "== done. Start (or reboot) the container: first boot creates the database and passwords."
echo "   Run 'systemctl start aoe-forever-firstboot' now to set up without rebooting."
