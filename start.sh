#!/bin/sh
set -eu
cd "$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
project_dir=$(pwd)
# macOS can return decomposed Unicode paths, while Buildx checks NFC paths.
if [ "$(uname -s)" = Darwin ]; then
  project_dir=$(printf '%s' "$project_dir" | iconv -f UTF-8-MAC -t UTF-8)
fi
compose() {
  docker compose --project-directory "$project_dir" "$@"
}
command -v docker >/dev/null 2>&1 || { echo 'Can cai Docker Desktop/Engine va Compose.' >&2; exit 1; }
compose version
docker info >/dev/null
if [ ! -f .env ]; then cp .env.example .env; fi
compose config --quiet
compose --parallel 1 build
compose up -d --wait --wait-timeout 300
for service in identity-service product-service inventory-service; do
  compose exec -T -e DEMO_SEED_ENABLED=true "$service" pnpm db:seed
done
compose ps
echo 'MiniMart san sang. Xem README.md va WEB_PORT/GATEWAY_PORT trong .env.'
