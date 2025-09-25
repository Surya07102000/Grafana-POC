@echo off
setlocal enabledelayedexpansion

echo ========================================
echo    GRAFANA POC - DOCKER SETUP
echo ========================================
echo.

REM Check if Docker is installed and running
docker --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Docker is not installed or not in PATH
    echo.
    echo Please install Docker Desktop from:
    echo https://www.docker.com/products/docker-desktop
    echo.
    pause
    exit /b 1
)

echo ✓ Docker found: 
docker --version

REM Check if Docker is running
docker info >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Docker is not running
    echo Please start Docker Desktop and try again
    pause
    exit /b 1
)

echo ✓ Docker is running

REM Check if Docker Compose is available
docker compose version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Docker Compose is not available
    echo Please ensure Docker Desktop is properly installed
    pause
    exit /b 1
)

echo ✓ Docker Compose found:
docker compose version

echo.
echo ========================================
echo Starting Grafana POC Docker Stack...
echo ========================================
echo.

echo Building and starting containers...
docker compose up -d --build

if %errorlevel% neq 0 (
    echo ERROR: Failed to start Docker containers
    echo Check the error messages above
    pause
    exit /b 1
)

echo.
echo ✓ Containers started successfully!
echo.

echo Waiting for services to be ready...
timeout /t 30 >nul

echo.
echo ========================================
echo    GRAFANA POC - READY!
echo ========================================
echo.
echo 🌐 Grafana Web Interface: http://localhost:3000
echo    Username: admin
echo    Password: admin
echo.
echo 🔧 Metrics API: http://localhost:3001/api
echo    Health Check: http://localhost:3001/api/health
echo.
echo 🗃️  PostgreSQL Database: localhost:5432
echo    Database: grafana_poc
echo    Username: postgres
echo    Password: grafana123
echo.
echo 🔧 pgAdmin: http://localhost:5050
echo    Email: admin@grafana-poc.com
echo    Password: admin
echo.
echo ========================================
echo    CONTAINER STATUS
echo ========================================
echo.

docker compose ps

echo.
echo ========================================
echo    NEXT STEPS
echo ========================================
echo.
echo 1. Open Grafana: http://localhost:3000
echo 2. Login with admin/admin
echo 3. The PostgreSQL data source is pre-configured
echo 4. Import dashboards from grafana-config/dashboards/
echo 5. Monitor real-time metrics being generated
echo.
echo To stop the stack: docker compose down
echo To view logs: docker compose logs -f
echo.

REM Open Grafana in browser
timeout /t 3 >nul
start http://localhost:3000

echo Press any key to exit...
pause >nul
