@echo off
echo ========================================
echo   GRAFANA POC - DEPLOYMENT TEST
echo ========================================
echo.

echo Testing Docker deployment...
echo.

REM Check container status
echo 1. Container Status:
docker compose ps

echo.
echo 2. Testing API Endpoints:
echo.

echo   Testing Metrics API Health...
curl -s http://localhost:3001/api/health | findstr "healthy"
if %errorlevel% equ 0 (
    echo   ✓ Metrics API is healthy
) else (
    echo   ❌ Metrics API health check failed
)

echo.
echo   Testing Metrics Data...
curl -s http://localhost:3001/api/metrics | findstr "timestamp"
if %errorlevel% equ 0 (
    echo   ✓ Metrics data is being generated
) else (
    echo   ❌ Metrics data generation failed
)

echo.
echo   Testing Grafana Health...
curl -s http://localhost:3000/api/health | findstr "ok"
if %errorlevel% equ 0 (
    echo   ✓ Grafana is healthy
) else (
    echo   ❌ Grafana health check failed
)

echo.
echo 3. Database Connectivity:
docker compose exec postgres psql -U postgres -d grafana_poc -c "SELECT COUNT(*) FROM system_metrics;" | findstr -v "count"

echo.
echo ========================================
echo    DEPLOYMENT STATUS
echo ========================================
echo.

REM Check all services
set all_healthy=true

docker compose ps | findstr "healthy.*postgres" >nul
if %errorlevel% neq 0 set all_healthy=false

docker compose ps | findstr "healthy.*metrics" >nul
if %errorlevel% neq 0 set all_healthy=false

docker compose ps | findstr "healthy.*grafana" >nul
if %errorlevel% neq 0 set all_healthy=false

if "%all_healthy%"=="true" (
    echo ✅ ALL SERVICES ARE RUNNING SUCCESSFULLY!
    echo.
    echo 🌐 Access Points:
    echo    Grafana: http://localhost:3000 ^(admin/admin^)
    echo    Metrics API: http://localhost:3001/api
    echo    pgAdmin: http://localhost:5050 ^(admin@grafana-poc.com/admin^)
    echo    PostgreSQL: localhost:5433 ^(postgres/grafana123^)
    echo.
    echo 📊 The Grafana POC is ready for evaluation!
) else (
    echo ❌ Some services are not healthy
    echo Please check the container logs: docker compose logs
)

echo.
pause
