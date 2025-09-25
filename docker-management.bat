@echo off
setlocal enabledelayedexpansion

:menu
cls
echo ========================================
echo   GRAFANA POC - DOCKER MANAGEMENT
echo ========================================
echo.
echo Select an option:
echo.
echo 1. 🚀 Start Stack (docker compose up)
echo 2. ⏹️  Stop Stack (docker compose down)
echo 3. 🔄 Restart Stack
echo 4. 🔧 Rebuild and Start (docker compose up --build)
echo 5. 📊 View Container Status
echo 6. 📋 View Logs (all services)
echo 7. 📋 View Logs (specific service)
echo 8. 🧹 Clean Up (remove containers and volumes)
echo 9. 💾 Backup Database
echo 10. 🌐 Open Web Interfaces
echo 0. ❌ Exit
echo.
set /p choice="Enter your choice (0-10): "

if "%choice%"=="1" goto :start_stack
if "%choice%"=="2" goto :stop_stack
if "%choice%"=="3" goto :restart_stack
if "%choice%"=="4" goto :rebuild_stack
if "%choice%"=="5" goto :container_status
if "%choice%"=="6" goto :view_logs_all
if "%choice%"=="7" goto :view_logs_specific
if "%choice%"=="8" goto :cleanup
if "%choice%"=="9" goto :backup_db
if "%choice%"=="10" goto :open_interfaces
if "%choice%"=="0" goto :exit
goto :invalid

:start_stack
echo.
echo 🚀 Starting Docker stack...
docker compose up -d
if %errorlevel% equ 0 (
    echo ✓ Stack started successfully
    timeout /t 3 >nul
    docker compose ps
) else (
    echo ❌ Failed to start stack
)
pause
goto :menu

:stop_stack
echo.
echo ⏹️ Stopping Docker stack...
docker compose down
if %errorlevel% equ 0 (
    echo ✓ Stack stopped successfully
) else (
    echo ❌ Failed to stop stack
)
pause
goto :menu

:restart_stack
echo.
echo 🔄 Restarting Docker stack...
docker compose down
timeout /t 3 >nul
docker compose up -d
if %errorlevel% equ 0 (
    echo ✓ Stack restarted successfully
    timeout /t 3 >nul
    docker compose ps
) else (
    echo ❌ Failed to restart stack
)
pause
goto :menu

:rebuild_stack
echo.
echo 🔧 Rebuilding and starting Docker stack...
docker compose down
docker compose up -d --build
if %errorlevel% equ 0 (
    echo ✓ Stack rebuilt and started successfully
    timeout /t 3 >nul
    docker compose ps
) else (
    echo ❌ Failed to rebuild stack
)
pause
goto :menu

:container_status
echo.
echo 📊 Container Status:
echo.
docker compose ps
echo.
echo Container Details:
docker stats --no-stream
pause
goto :menu

:view_logs_all
echo.
echo 📋 Viewing logs for all services (Ctrl+C to exit)...
docker compose logs -f
pause
goto :menu

:view_logs_specific
echo.
echo Select service to view logs:
echo 1. postgres
echo 2. metrics-app
echo 3. grafana
echo 4. pgadmin
echo.
set /p service_choice="Enter choice (1-4): "

if "%service_choice%"=="1" set service_name=postgres
if "%service_choice%"=="2" set service_name=metrics-app
if "%service_choice%"=="3" set service_name=grafana
if "%service_choice%"=="4" set service_name=pgadmin

if not defined service_name (
    echo Invalid choice
    pause
    goto :menu
)

echo.
echo 📋 Viewing logs for %service_name% (Ctrl+C to exit)...
docker compose logs -f %service_name%
pause
goto :menu

:cleanup
echo.
echo ⚠️  WARNING: This will remove all containers, volumes, and data!
echo This action cannot be undone.
echo.
set /p confirm="Are you sure? (yes/no): "

if /i "%confirm%"=="yes" (
    echo 🧹 Cleaning up Docker resources...
    docker compose down -v --remove-orphans
    docker system prune -f
    echo ✓ Cleanup completed
) else (
    echo Cleanup cancelled
)
pause
goto :menu

:backup_db
echo.
echo 💾 Creating database backup...
set backup_file=backup_%date:~-4,4%%date:~-10,2%%date:~-7,2%_%time:~0,2%%time:~3,2%%time:~6,2%.sql
set backup_file=%backup_file: =0%

docker compose exec postgres pg_dump -U postgres grafana_poc > %backup_file%
if %errorlevel% equ 0 (
    echo ✓ Database backup created: %backup_file%
) else (
    echo ❌ Backup failed
)
pause
goto :menu

:open_interfaces
echo.
echo 🌐 Opening web interfaces...
echo.
echo Opening Grafana...
start http://localhost:3000
timeout /t 2 >nul

echo Opening pgAdmin...
start http://localhost:5050
timeout /t 2 >nul

echo Opening API documentation...
start http://localhost:3001/api
timeout /t 2 >nul

echo.
echo Access Points:
echo - Grafana: http://localhost:3000 (admin/admin)
echo - pgAdmin: http://localhost:5050 (admin@grafana-poc.com/admin)
echo - API: http://localhost:3001/api
echo.
pause
goto :menu

:invalid
echo.
echo ❌ Invalid choice. Please enter a number between 0-10.
pause
goto :menu

:exit
echo.
echo Thank you for using Grafana POC Docker Management!
echo.
echo Current stack status:
docker compose ps 2>nul
echo.
pause
exit /b 0
