#!/bin/sh
set -eu
cd "$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
command -v docker >/dev/null 2>&1 || { echo 'Can cai Docker Desktop/Engine va Compose.' >&2; exit 1; }
docker compose version
docker info >/dev/null
if [ ! -f .env ]; then cp .env.example .env; fi
docker compose config --quiet
docker compose --parallel 1 build
docker compose up -d --wait --wait-timeout 300
for service in identity-service product-service inventory-service; do
  docker compose exec -T -e DEMO_SEED_ENABLED=true "$service" pnpm db:seed
done
docker compose ps
echo 'MiniMart san sang. Xem README.md va WEB_PORT/GATEWAY_PORT trong .env.'
