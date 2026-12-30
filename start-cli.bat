@echo off
setlocal
cd /d "%~dp0"

echo ========================================================================
echo  SCL Open-Source EDA Toolchain — Starting CLI Terminal Mode (Windows)
echo ========================================================================

docker info >nul 2>&1
if errorlevel 1 (
    echo.
    echo [ERROR] Docker Desktop is not running!
    echo   1. Open "Docker Desktop" from the Windows Start Menu.
    echo   2. Wait until the bottom-left status says "Engine running".
    echo   3. Run start-cli.bat again.
    echo.
    pause
    exit /b 1
)

set GUI=0
docker compose run --rm scl-eda
endlocal
