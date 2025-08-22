#!/usr/bin/env bash
set -euo pipefail
mysql -h "$MYSQL_HOST" -u root -p"$MYSQL_ROOT_PASSWORD" <<'SQL'
CREATE DATABASE IF NOT EXISTS GameTracker CHARACTER SET latin1;
CREATE DATABASE IF NOT EXISTS Gamemaster CHARACTER SET latin1;
CREATE DATABASE IF NOT EXISTS Presence CHARACTER SET latin1;
CREATE DATABASE IF NOT EXISTS Matrix CHARACTER SET latin1;
CREATE USER IF NOT EXISTS 'openspy'@'%' IDENTIFIED BY 'openspy';
GRANT ALL PRIVILEGES ON GameTracker.* TO 'openspy'@'%';
GRANT ALL PRIVILEGES ON Gamemaster.* TO 'openspy'@'%';
GRANT ALL PRIVILEGES ON Presence.* TO 'openspy'@'%';
GRANT ALL PRIVILEGES ON Matrix.* TO 'openspy'@'%';
FLUSH PRIVILEGES;
SQL

mysql -h "$MYSQL_HOST" -u root -p"$MYSQL_ROOT_PASSWORD" GameTracker < GameTracker.sql || true
mysql -h "$MYSQL_HOST" -u root -p"$MYSQL_ROOT_PASSWORD" Gamemaster < Gamemaster.sql || true
mysql -h "$MYSQL_HOST" -u root -p"$MYSQL_ROOT_PASSWORD" Presence < Presence.sql || true

echo "DB init done"
