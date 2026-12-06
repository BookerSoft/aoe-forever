#!/usr/bin/env bash
# Run on a Proxmox VE host (as root). Creates an Ubuntu 24.04 LXC, installs the AoE Forever
# lobby server in it, and optionally turns it into a reusable template.
#
#   bash create-lxc.sh [--ctid 950] [--storage local-lvm] [--bridge vmbr0] [--ip dhcp|10.0.0.50/24,gw=10.0.0.1]
#                      [--hostname aoe-forever] [--ref main] [--template]
#
# --template: after install, clean the container (machine-id, SSH host keys, logs), convert it to
#   a Proxmox template (clone it with `pct clone`), and also write a vzdump archive to the `local`
#   storage's dump folder that you can restore or copy to other hosts.
set -euo pipefail

CTID=950; STORAGE=local-lvm; BRIDGE=vmbr0; IP=dhcp; HOSTNAME=aoe-forever; REF=main; TEMPLATE=0
CORES=2; MEMORY=2048; DISK=8
REPO_RAW="https://raw.githubusercontent.com/BookerSoft/aoe-forever"
while [ $# -gt 0 ]; do
  case "$1" in
    --ctid) CTID=$2; shift 2 ;;
    --storage) STORAGE=$2; shift 2 ;;
    --bridge) BRIDGE=$2; shift 2 ;;
    --ip) IP=$2; shift 2 ;;
    --hostname) HOSTNAME=$2; shift 2 ;;
    --ref) REF=$2; shift 2 ;;
    --template) TEMPLATE=1; shift ;;
    *) echo "unknown option $1" >&2; exit 1 ;;
  esac
done
command -v pct >/dev/null || { echo "run this on the Proxmox host" >&2; exit 1; }
pct status "$CTID" >/dev/null 2>&1 && { echo "CT $CTID already exists; pick another --ctid" >&2; exit 1; }

echo "== OS template"
pveam update >/dev/null
OSTMPL=$(pveam available --section system | awk '/ubuntu-24.04-standard/ {print $2}' | sort -V | tail -1)
[ -n "$OSTMPL" ] || { echo "ubuntu-24.04-standard not found in pveam" >&2; exit 1; }
pveam list local | grep -q "$OSTMPL" || pveam download local "$OSTMPL"

NET="name=eth0,bridge=$BRIDGE,ip=$IP"
[ "$IP" = dhcp ] || NET="name=eth0,bridge=$BRIDGE,ip=${IP%%,gw=*}$( [[ $IP == *,gw=* ]] && echo ",gw=${IP##*,gw=}" )"

echo "== creating CT $CTID"
pct create "$CTID" "local:vztmpl/$OSTMPL" \
  --hostname "$HOSTNAME" --cores "$CORES" --memory "$MEMORY" --swap 512 \
  --rootfs "$STORAGE:$DISK" --net0 "$NET" \
  --unprivileged 1 --features nesting=1 --onboot 1 \
  --description "AoE Forever lobby server (ports 8001, 8002)"
pct start "$CTID"
for i in $(seq 30); do pct exec "$CTID" -- getent hosts github.com >/dev/null 2>&1 && break; sleep 2; done

echo "== installing (ref $REF)"
pct exec "$CTID" -- bash -c "apt-get update -qq && apt-get install -y -qq curl ca-certificates >/dev/null && \
  curl -fsSL '$REPO_RAW/$REF/deploy/proxmox/install.sh' -o /root/install.sh && AOEF_REF='$REF' bash /root/install.sh"

if [ "$TEMPLATE" = 1 ]; then
  echo "== cleaning for template"
  pct exec "$CTID" -- bash -c 'systemctl stop aoe-forever-server mysql rabbitmq-server 2>/dev/null || true
    rm -f /etc/ssh/ssh_host_* /root/install.sh; truncate -s 0 /etc/machine-id; rm -f /var/lib/dbus/machine-id
    rm -rf /var/lib/rabbitmq/mnesia/*; apt-get clean; journalctl --rotate --vacuum-time=1s >/dev/null 2>&1 || true
    rm -f /root/.bash_history'
  pct stop "$CTID"
  vzdump "$CTID" --mode stop --compress zstd --storage local
  pct template "$CTID"
  echo "== CT $CTID is now a template. New server:  pct clone $CTID <newid> --hostname <name> --full && pct start <newid>"
  echo "   The vzdump archive is in the 'local' storage's dump folder (restore with: pct restore <newid> <archive>)."
else
  pct exec "$CTID" -- systemctl start aoe-forever-firstboot aoe-forever-server
  ADDR=$(pct exec "$CTID" -- hostname -I | awk '{print $1}')
  echo "== running: lobby at $ADDR:8001 (client) / $ADDR:8002 (JSON). Logs: pct exec $CTID -- journalctl -u aoe-forever-server -f"
fi
