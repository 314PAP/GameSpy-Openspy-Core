# Deployment & Run Guide

Tento dokument popisuje doporučený postup práce s forkem.

## 1. Požadavky
- Linux host se skupinou docker
- Nainstalovaný Docker Engine + docker compose plugin
- Otevřené porty (neobsazené): 6667, 28910, 27900, 29900, 29901, 27901
- Port 3306 pro databázi (pokud je lokálně obsazen, změň mapování na např. `3307:3306` nebo port neexponuj)

## 2. Struktura repa (zkráceně)
```
openspy/            # hlavní binárka + moduly se kompilují sem
common/             # sdílený kód
peerchat/ ...       # jednotlivé moduly -> .so
scripts/init_db.sh  # inicializace databází a uživatele
openspy.cfg         # konfigurace modulů a DB
Dockerfile          # multi-stage build
docker-compose.yml  # orchestruje db + openspy
```

## 3. Build a spuštění (Docker)
```bash
docker compose build
# Pokud koliduje port 3306 změň v docker-compose.yml:
#   ports:
#     - "3307:3306"
docker compose up -d
docker compose logs -f openspy
```

## 4. Řešení kolize portu 3306
Zjištění, co port používá:
```bash
sudo lsof -i :3306 || ss -ltnp | grep 3306 || sudo fuser -v 3306/tcp
```
Možnosti:
- Vypnout lokální mariadb: `sudo systemctl stop mariadb` (nebo `mysql`)
- Upravit `docker-compose.yml` na `3307:3306`
- Odstranit export portu úplně, pokud nepotřebuješ přístup z hosta

## 5. Inicializace databáze
Probíhá automaticky při startu kontejneru `openspy` (před spuštěním binárky) skriptem:
```bash
scripts/init_db.sh
```
Vytvoří DB: GameTracker, Gamemaster, Presence, Matrix a uživatele `openspy` / `openspy`.

Ruční ověření:
```bash
docker compose exec db mysql -u root -psecret -e 'SHOW DATABASES;'
```

## 6. Lokální (host) build mimo Docker
```bash
sudo apt-get install -y build-essential g++ make git default-libmysqlclient-dev libgeoip-dev libssl-dev zlib1g-dev liblua5.4-dev
make clean || true
make start
# binárka: openspy/openspy
```

## 7. Typické logy & debug
Spuštění v popředí (bez compose):
```bash
./openspy/openspy
```
Sledování logů compose:
```bash
docker compose logs -f --tail=200 openspy
```

## 8. Prevence core dumpů
V repu je `.gitignore` s `openspy/core.*`. Navíc doporučeno přidat do `~/.bashrc`:
```bash
ulimit -c 0
```

## 9. Čistý rebuild
```bash
docker compose build --no-cache openspy
docker compose up -d --force-recreate
```

## 10. Aktualizace kódu + redeploy
```bash
git pull --rebase
docker compose build openspy
docker compose up -d
```

## 11. Známé varování
- `version` klíč v docker-compose odstraněn (Compose V2 jej ignoruje)
- Varování compilační `ISO C++ forbids converting a string constant to 'char*'` – legacy kód; lze později řešit přechodem na `const char*`

## 12. Možné další kroky
- Přidat healthcheck endpoint / skript (např. jednoduchý TCP connect test na moduly)
- Přepsat build na CMake
- CI workflow (GitHub Actions) pro build a základní smoke test

---
Aktuální stav: Docker image se buildí, DB port může kolidovat – uprav dle bodu 4.
