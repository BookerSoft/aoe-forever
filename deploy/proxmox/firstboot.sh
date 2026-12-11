#!/usr/bin/env bash
# AoE Forever: one-time setup on a container's first start (run by aoe-forever-firstboot.service).
# Creates random passwords, the MySQL database/user, the RabbitMQ vhost/user, applies migrations,
# loads the game types (AoE, RoR, AoE II, The Conquerors), and writes /etc/aoe-forever/server.yml.
# Set AOEF_SEED_TEST_USERS=0 in /etc/aoe-forever/firstboot.env to remove the Host/Guest test logins.
set -euo pipefail
ETC=/etc/aoe-forever
APP=/opt/aoe-forever
DONE="$ETC/.firstboot-done"
[ -f "$DONE" ] && exit 0
[ -f "$ETC/firstboot.env" ] && . "$ETC/firstboot.env"
SEED="${AOEF_SEED_TEST_USERS:-1}"

# Fresh machine identity if this came from a template.
if [ ! -s /etc/machine-id ]; then systemd-machine-id-setup; fi
ls /etc/ssh/ssh_host_*_key >/dev/null 2>&1 || { [ -x /usr/bin/ssh-keygen ] && ssh-keygen -A || true; }

DB_PASS=$(openssl rand -hex 16)
MQ_PASS=$(openssl rand -hex 16)

echo "== waiting for MySQL and RabbitMQ"
for i in $(seq 60); do mysqladmin ping --silent 2>/dev/null && break; sleep 2; done
for i in $(seq 60); do rabbitmqctl status >/dev/null 2>&1 && break; sleep 2; done

echo "== database"
mysql <<SQL
CREATE DATABASE IF NOT EXISTS faf CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'aoef'@'localhost' IDENTIFIED BY '${DB_PASS}';
ALTER USER 'aoef'@'localhost' IDENTIFIED BY '${DB_PASS}';
GRANT ALL PRIVILEGES ON faf.* TO 'aoef'@'localhost';
FLUSH PRIVILEGES;
SQL

echo "== rabbitmq"
rabbitmqctl add_vhost /faf-lobby 2>/dev/null || true
rabbitmqctl add_user faf-lobby "$MQ_PASS" 2>/dev/null || rabbitmqctl change_password faf-lobby "$MQ_PASS"
rabbitmqctl set_permissions -p /faf-lobby faf-lobby ".*" ".*" ".*"

cat > "$ETC/secrets.env" <<ENV
DB_PASSWORD=${DB_PASS}
MQ_PASSWORD=${MQ_PASS}
ENV
chmod 600 "$ETC/secrets.env"

cat > "$ETC/server.yml" <<YML
# AoE Forever lobby server config (overrides server/server/config.py defaults).
LOG_LEVEL: "INFO"
DB_SERVER: "127.0.0.1"
DB_LOGIN: "aoef"
DB_PASSWORD: "${DB_PASS}"
DB_NAME: "faf"
MQ_SERVER: "127.0.0.1"
MQ_USER: "faf-lobby"
MQ_PASSWORD: "${MQ_PASS}"
MQ_VHOST: "/faf-lobby"
USE_API: false
USE_POLICY_SERVER: false
ENABLE_METRICS: false
TADA_UPLOAD_ENABLE: false
CASE_SENSITIVE_MAP_NAMES: false
IRC_HOSTSTRING: ""   # no IRC server yet; set to "nick:~host:port" style hoststring to enable
YML
chown root:aoef "$ETC/server.yml"; chmod 640 "$ETC/server.yml"

echo "== schema"
if [ "$(mysql -N faf -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='faf'")" = 0 ]; then
  # Old migrations use MySQL 5.7-only syntax; load the v126 snapshot, then apply newer migrations.
  mysql faf < "$APP/src/db/schema-v126.sql"
  mysql faf -e "CREATE TABLE IF NOT EXISTS aoef_schema_history (version INT PRIMARY KEY, script VARCHAR(255) NOT NULL, applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP);
    INSERT IGNORE INTO aoef_schema_history (version, script) SELECT CAST(version AS UNSIGNED), script FROM schema_version WHERE version IS NOT NULL AND version <> '';"
fi
/usr/local/sbin/aoe-forever-migrate

echo "== game types (AoE, RoR, AoE II, The Conquerors), ladder queues"
mysql faf < "$APP/src/db/aoe-bootstrap.sql"
if [ "$SEED" = 1 ]; then
  echo "   keeping test logins Host/Guest (password ananab)"
else
  mysql faf -e "SET FOREIGN_KEY_CHECKS=0; DELETE FROM uniqueid_exempt WHERE user_id IN (1,2); DELETE FROM user_group_assignment WHERE user_id IN (1,2); DELETE FROM lobby_admin WHERE user_id IN (1,2); DELETE FROM avatars WHERE idUser IN (1,2); DELETE FROM login WHERE id IN (1,2); SET FOREIGN_KEY_CHECKS=1;"
  echo "   test logins removed"
fi

touch "$DONE"
echo "== first boot setup done"
