@echo off
setlocal
cd /d "%~dp0"

echo ========================================================================
echo  SCL Open-Source EDA Toolchain — Starting Browser GUI Mode (Windows)
echo ========================================================================

docker info >nul 2>&1
if errorlevel 1 (
    echo.
    echo [ERROR] Docker Desktop is not running!
    echo   1. Open "Docker Desktop" from the Windows Start Menu.
    echo   2. Wait until the bottom-left status says "Engine running".
    echo   3. Run start-gui.bat again.
    echo.
    pause
    exit /b 1
)

if not exist "pdks\*.zip" (
    echo.
    echo [NOTE] No SCL PDK .zip files found in "%CD%\pdks\" yet.
    echo        You can still use open-source tools (iverilog, yosys, gtkwave, etc.).
    echo        To enable SCL 0.8um/1.2um PDKs, drop the .zip archive^(s^) from
    echo        https://verify.echiphub.in/ into "%CD%\pdks\" and restart.
    echo.
)

set GUI=1
echo Starting container... Once ready, open your browser to:
echo    http://localhost:6080/vnc.html
echo (Type "exit" in this window when finished; your files in workspace\ stay saved!)
echo.
docker compose run --rm --service-ports scl-eda
endlocal
