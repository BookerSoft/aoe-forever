# AoE Forever lobby server on Proxmox VE (LXC)

Creates an unprivileged Ubuntu 24.04 container running the lobby server, MySQL 8 and RabbitMQ.
On the Proxmox host, as root:

```sh
curl -fsSLO https://raw.githubusercontent.com/BookerSoft/aoe-forever/main/deploy/proxmox/create-lxc.sh
bash create-lxc.sh                                                            # text UI: CT ID, disk storage + size,
                                                                              # OS-template storage, CPU/RAM, network, template?
bash create-lxc.sh --ctid 950 --storage local-lvm --disk 16 --tmpl-storage local   # same, no menu
bash create-lxc.sh --ctid 950 --ip 192.168.1.50/24,gw=192.168.1.1           # static IP
bash create-lxc.sh --ctid 9000 --template                                     # a reusable template
pct clone 9000 951 --hostname aoe-lobby --full && pct start 951               # server from the template
```

What happens:
- `install.sh` (inside the CT) installs packages, clones this repo to `/opt/aoe-forever/src`, builds a
  Python venv, and enables two services. No passwords are created at this point, so templates hold no secrets.
- `aoe-forever-firstboot` runs once on the first start: random DB and RabbitMQ passwords
  (`/etc/aoe-forever/secrets.env`), database `faf` from `db/schema-v126.sql`, newer migrations
  (`aoe-forever-migrate`), AoE/RoR game types and ladder queues from `db/aoe-bootstrap.sql`, and
  `/etc/aoe-forever/server.yml`.
  - It also keeps test logins **Host** and **Guest** (password `ananab`). To leave them out, put
    `AOEF_SEED_TEST_USERS=0` in `/etc/aoe-forever/firstboot.env` before the first start (in a template, before cloning).
- `aoe-forever-server` runs the lobby: TCP **8001** (Java client) and **8002** (JSON), and answers LAN discovery
  broadcasts on UDP **8003**, so clients on the same network find it without typing its address. Control port 4000 is localhost only.

Day to day:
```sh
pct exec 950 -- journalctl -u aoe-forever-server -f                 # logs
pct exec 950 -- bash -c 'cd /opt/aoe-forever/src && git pull && systemctl restart aoe-forever-server'   # update
pct exec 950 -- aoe-forever-migrate                                  # apply new db/migrations after an update
```

For internet play, forward TCP 8001 to the container. Game traffic goes peer to peer between players
(through the launcher), not through this server.

Tested: install + first boot + login/host smoke test in an Ubuntu 24.04 container (not yet on a real PVE host).
