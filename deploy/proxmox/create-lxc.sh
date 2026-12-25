#!/usr/bin/env bash
# Run on a Proxmox VE host (as root). Creates an Ubuntu 24.04 LXC, installs the AoE Forever
# lobby server in it, and optionally turns it into a reusable template.
#
# Interactive: run with no options (or --menu) for a text UI that asks for the CT ID, disk storage,
# template storage, disk size, CPU/RAM, network and whether to make a template.
#
#   bash create-lxc.sh [--menu] [--ctid 950] [--storage local-lvm] [--tmpl-storage local] [--disk 8]
#                      [--cores 2] [--memory 2048] [--bridge vmbr0] [--ip dhcp|10.0.0.50/24,gw=10.0.0.1]
#                      [--hostname aoe-forever] [--ref main] [--template] [--backup-storage local]
#
# --storage         storage for the container's root disk (content type rootdir)
# --tmpl-storage    storage that holds the Ubuntu OS template (content type vztmpl)
# --disk            root disk size in GB
# --template        after install, clean the container (machine-id, SSH host keys, logs), convert it to a
#                   Proxmox template (clone it with `pct clone`), and write a vzdump archive to --backup-storage.
set -euo pipefail

CTID=""; STORAGE=""; TMPL_STORAGE=""; BACKUP_STORAGE=""; BRIDGE=vmbr0; IP=dhcp; HOSTNAME=aoe-forever
REF=main; TEMPLATE=0; CORES=2; MEMORY=2048; DISK=8; MENU=0
REPO_RAW="https://raw.githubusercontent.com/BookerSoft/aoe-forever"
[ $# -eq 0 ] && MENU=1
while [ $# -gt 0 ]; do
  case "$1" in
    --menu) MENU=1; shift ;;
    --ctid) CTID=$2; shift 2 ;;
    --storage) STORAGE=$2; shift 2 ;;
    --tmpl-storage) TMPL_STORAGE=$2; shift 2 ;;
    --backup-storage) BACKUP_STORAGE=$2; shift 2 ;;
    --disk) DISK=$2; shift 2 ;;
    --cores) CORES=$2; shift 2 ;;
    --memory) MEMORY=$2; shift 2 ;;
    --bridge) BRIDGE=$2; shift 2 ;;
    --ip) IP=$2; shift 2 ;;
    --hostname) HOSTNAME=$2; shift 2 ;;
    --ref) REF=$2; shift 2 ;;
    --template) TEMPLATE=1; shift ;;
    -h|--help) sed -n '2,17p' "$0"; exit 0 ;;
    *) echo "unknown option $1" >&2; exit 1 ;;
  esac
done
command -v pct >/dev/null || { echo "run this on the Proxmox host" >&2; exit 1; }

# Active storages that accept a content type, as "name type free" lines.
storages() { pvesm status -content "$1" 2>/dev/null | awk 'NR>1 && $3=="active" {printf "%s %s %.1fG\n", $1, $2, $6/1048576}'; }
first_storage() { storages "$1" | awk 'NR==1 {print $1}'; }
bridges() { ip -o link show type bridge 2>/dev/null | awk -F': ' '{print $2}' | cut -d@ -f1; }

[ -n "$CTID" ] || CTID=$(pvesh get /cluster/nextid 2>/dev/null || echo 950)

if [ "$MENU" = 1 ]; then
  command -v whiptail >/dev/null || { echo "whiptail not found (apt install whiptail), or pass options" >&2; exit 1; }
  T="AoE Forever lobby server"
  abort() { clear; echo "cancelled"; exit 1; }
  pick_storage() {  # $1 content type, $2 title, $3 current
    local items=() name type free
    while read -r name type free; do items+=("$name" "$type, $free free"); done < <(storages "$1")
    [ ${#items[@]} -gt 0 ] || { whiptail --title "$T" --msgbox "No active storage allows '$1' content." 8 60; abort; }
    whiptail --title "$T" --default-item "${3:-${items[0]}}" --menu "$2" 18 70 8 "${items[@]}" 3>&1 1>&2 2>&3 || abort
  }
  CTID=$(whiptail --title "$T" --inputbox "Container ID" 8 60 "$CTID" 3>&1 1>&2 2>&3) || abort
  HOSTNAME=$(whiptail --title "$T" --inputbox "Hostname" 8 60 "$HOSTNAME" 3>&1 1>&2 2>&3) || abort
  STORAGE=$(pick_storage rootdir "Storage for the container disk" "$STORAGE")
  DISK=$(whiptail --title "$T" --inputbox "Disk size (GB)" 8 60 "$DISK" 3>&1 1>&2 2>&3) || abort
  TMPL_STORAGE=$(pick_storage vztmpl "Storage for the Ubuntu 24.04 OS template" "$TMPL_STORAGE")
  CORES=$(whiptail --title "$T" --inputbox "CPU cores" 8 60 "$CORES" 3>&1 1>&2 2>&3) || abort
  MEMORY=$(whiptail --title "$T" --inputbox "Memory (MB)" 8 60 "$MEMORY" 3>&1 1>&2 2>&3) || abort
  BR_ITEMS=(); while read -r b; do BR_ITEMS+=("$b" ""); done < <(bridges)
  if [ ${#BR_ITEMS[@]} -gt 0 ]; then
    BRIDGE=$(whiptail --title "$T" --default-item "$BRIDGE" --menu "Network bridge" 15 60 6 "${BR_ITEMS[@]}" 3>&1 1>&2 2>&3) || abort
  fi
  IP=$(whiptail --title "$T" --inputbox "IP: 'dhcp' or CIDR with gateway, e.g. 192.168.1.50/24,gw=192.168.1.1" 9 70 "$IP" 3>&1 1>&2 2>&3) || abort
  if whiptail --title "$T" --defaultno --yesno "Turn it into a reusable template after install?\n\nYes: template + vzdump backup (clone it with pct clone).\nNo: a running server." 11 66; then
    TEMPLATE=1
    BACKUP_STORAGE=$(pick_storage backup "Storage for the vzdump archive of the template" "$BACKUP_STORAGE")
  fi
  SUMMARY="CT ID:          $CTID
Hostname:       $HOSTNAME
Disk:           $STORAGE, ${DISK} GB
OS template on: $TMPL_STORAGE
CPU / RAM:      $CORES cores, $MEMORY MB
Network:        $BRIDGE, $IP
Template:       $( [ "$TEMPLATE" = 1 ] && echo "yes (backup to $BACKUP_STORAGE)" || echo no )"
  whiptail --title "$T" --yesno "Create this container?\n\n$SUMMARY" 18 70 || abort
  clear
fi

[ -n "$STORAGE" ] || STORAGE=$(first_storage rootdir)
[ -n "$TMPL_STORAGE" ] || TMPL_STORAGE=$(first_storage vztmpl)
[ -n "$BACKUP_STORAGE" ] || BACKUP_STORAGE=$(first_storage backup)
[ -n "$STORAGE" ] && [ -n "$TMPL_STORAGE" ] || { echo "no usable storage found; pass --storage and --tmpl-storage" >&2; exit 1; }
[[ "$DISK" =~ ^[0-9]+$ ]] || { echo "disk size must be a whole number of GB" >&2; exit 1; }
pct status "$CTID" >/dev/null 2>&1 && { echo "CT $CTID already exists; pick another --ctid" >&2; exit 1; }

echo "== OS template (on $TMPL_STORAGE)"
pveam update >/dev/null
OSTMPL=$(pveam available --section system | awk '/ubuntu-24.04-standard/ {print $2}' | sort -V | tail -1)
[ -n "$OSTMPL" ] || { echo "ubuntu-24.04-standard not found in pveam" >&2; exit 1; }
if ! pveam list "$TMPL_STORAGE" | grep -q "$OSTMPL"; then
  pveam download "$TMPL_STORAGE" "$OSTMPL" || true
  # pveam can exit 0 even when the download fails, so check the template is really there.
  if ! pveam list "$TMPL_STORAGE" | grep -q "$OSTMPL"; then
    echo "!! Could not download $OSTMPL to storage '$TMPL_STORAGE'." >&2
    echo "   Check that storage (free space, mount, disk errors), or pick another one with --tmpl-storage (e.g. local)." >&2
    exit 1
  fi
fi

NET="name=eth0,bridge=$BRIDGE,ip=$IP"
[ "$IP" = dhcp ] || NET="name=eth0,bridge=$BRIDGE,ip=${IP%%,gw=*}$( [[ $IP == *,gw=* ]] && echo ",gw=${IP##*,gw=}" )"

echo "== creating CT $CTID"
pct create "$CTID" "$TMPL_STORAGE:vztmpl/$OSTMPL" \
  --hostname "$HOSTNAME" --cores "$CORES" --memory "$MEMORY" --swap 512 \
  --rootfs "$STORAGE:$DISK" --net0 "$NET" \
  --unprivileged 1 --features nesting=1 --onboot 1 \
  --description "AoE Forever lobby server (ports 8001, 8002, 8003/udp)"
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
  vzdump "$CTID" --mode stop --compress zstd --storage "$BACKUP_STORAGE"
  pct template "$CTID"
  echo "== CT $CTID is now a template. New server:  pct clone $CTID <newid> --hostname <name> --full && pct start <newid>"
  echo "   The vzdump archive is on storage '$BACKUP_STORAGE' (restore with: pct restore <newid> <archive>)."
else
  pct exec "$CTID" -- systemctl start aoe-forever-firstboot aoe-forever-server
  ADDR=$(pct exec "$CTID" -- hostname -I | awk '{print $1}')
  echo "== running: lobby at $ADDR:8001 (client) / $ADDR:8002 (JSON). Logs: pct exec $CTID -- journalctl -u aoe-forever-server -f"
fi
