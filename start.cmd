@echo off
setlocal
cd /d "%~dp0"
docker compose version
if errorlevel 1 goto failure
docker info >nul 2>&1
if errorlevel 1 goto failure
if not exist .env copy /Y .env.example .env >nul
if errorlevel 1 goto failure
docker compose config --quiet
if errorlevel 1 goto failure
docker compose --parallel 1 build
if errorlevel 1 goto failure
docker compose up -d --wait --wait-timeout 300
if errorlevel 1 goto failure
docker compose exec -T -e DEMO_SEED_ENABLED=true identity-service pnpm db:seed
if errorlevel 1 goto failure
docker compose exec -T -e DEMO_SEED_ENABLED=true product-service pnpm db:seed
if errorlevel 1 goto failure
docker compose exec -T -e DEMO_SEED_ENABLED=true inventory-service pnpm db:seed
if errorlevel 1 goto failure
docker compose ps
if errorlevel 1 goto failure
echo MiniMart san sang. Xem README.md va WEB_PORT/GATEWAY_PORT trong .env.
exit /b 0
:failure
echo Khoi dong that bai. Kiem tra Docker, cong, Internet va logs nhu README.md.
exit /b 1
