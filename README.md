# GameSpy OpenSpy Core (Fork Setup)

Tento fork obsahuje úpravy pro build na moderním Linuxu (odstranění `stropts.h`, náhrada `my_bool`, přidání Lua a Docker).

## Rychlé spuštění (Docker)

```bash
docker compose build
docker compose up
```

Po startu běží služby na portech: 6667 (peerchat), 28910 (server browsing), další Gamespy porty 27900, 29900, 29901, 27901.

Pokud je lokální port 3306 (MariaDB/MySQL) obsazen, uprav v `docker-compose.yml` mapování např. na `3307:3306` nebo port úplně odeber.

## Lokální build

```bash
sudo apt-get update
sudo apt-get install -y build-essential g++ make git default-libmysqlclient-dev libgeoip-dev libssl-dev zlib1g-dev liblua5.4-dev
make clean || true
make start
```

Výsledná binárka: `openspy/openspy` a moduly v `openspy/modules/*.so`.

## Konfigurace
Konfig soubor `openspy.cfg` (příklad v kořeni) definuje MySQL připojení a moduly. IP adresy nastaveny na 0.0.0.0 pro bind.

## Databáze
SQL dumpy: `GameTracker.sql`, `Gamemaster.sql`, `Presence.sql`. Skript `scripts/init_db.sh` vytvoří DB a uživatele.

## Změny oproti upstream
- Podmíněné includy `stropts.h`
- Náhrada MySQL typu `my_bool` -> `bool`
- Přidán Makefile support pro Lua (legacystatsprocessor)
- Dockerfile a docker-compose

## Další možné zlepšení
- Přidat health-check skript pro moduly
- Hardening build flagů (-O2 -fstack-protector-strong)
- Přechod na CMake pro lepší správu závislostí

## Troubleshooting
Port 3306 already in use:
```
sudo lsof -i :3306 || ss -ltnp | grep 3306 || sudo fuser -v 3306/tcp
```
Řešení: změň mapování na hostu (`3307:3306`), zastav lokální DB službu (`sudo systemctl stop mariadb`), nebo neexponuj port.

Inicializace DB se nespustila: zkontroluj log `docker compose logs -f openspy` – skript `scripts/init_db.sh` se spouští v entrypointu.

Více detailů v `DEPLOYMENT.md`.
