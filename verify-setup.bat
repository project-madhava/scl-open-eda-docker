@echo off
setlocal
cd /d "%~dp0"

echo ========================================================================
echo  SCL Open-Source EDA Toolchain — Running Full Setup Verification
echo ========================================================================

docker info >nul 2>&1
if errorlevel 1 (
    echo.
    echo [ERROR] Docker Desktop is not running! Start Docker Desktop first.
    echo.
    pause
    exit /b 1
)

set GUI=0
docker compose run --rm scl-eda verify-toolchain
echo.
pause
endlocal
