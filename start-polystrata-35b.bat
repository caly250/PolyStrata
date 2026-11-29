@echo off
chcp 65001 >nul
setlocal
title PolyStrata - Qwen3.6-35B-A3B (128K)

set "PS_DIR=E:\PolyStrata"
set "PS_CONFIG=E:\PolyStrata\strata-qwen36-ud-q4_k_m.json"
set "PS_PY=C:\Python312\python.exe"
set "PS_PORT=8080"

echo.
echo  ============================================================
echo    PolyStrata  -  Qwen3.6-35B-A3B  IQ4
echo    128K context  /  all experts on the card  /  fastest decode
echo    AMD Radeon PRO W7800  /  gfx1100  /  HIP
echo  ============================================================
echo.

rem ---- already running? -------------------------------------------------
curl -s -m 5 "http://127.0.0.1:%PS_PORT%/health" >nul 2>nul
if not errorlevel 1 goto running

rem ---- sanity checks ----------------------------------------------------
if not exist "%PS_PY%" (
    echo  [X] Python not found: %PS_PY%
    echo      Install Python 3.12 or edit PS_PY in this script.
    echo.
    pause
    exit /b 1
)
if not exist "%PS_DIR%\serve\server.py" (
    echo  [X] PolyStrata not found: %PS_DIR%
    echo.
    pause
    exit /b 1
)
if not exist "%PS_CONFIG%" (
    echo  [X] Model config not found: %PS_CONFIG%
    echo.
    pause
    exit /b 1
)

echo  [*] Starting the engine...
echo      First load takes about 30-60 seconds: 22.7 GB of weights,
echo      5,913 hottest experts (10.5 GiB) go onto the card,
echo      the rest stay in RAM so that 128K context and 2 parallel
echo      slots both fit with zero VRAM spill.
echo      Your PC may be slow for half a minute. That is normal.
echo      Do NOT close this window.
echo.

echo  [*] Browser will open when the server is ready.
start "" /min cmd /c "timeout /t 8 >nul & start http://127.0.0.1:%PS_PORT%/"

cd /d "%PS_DIR%"
"%PS_PY%" -u "serve\server.py" --engine strata --config "%PS_CONFIG%" --port %PS_PORT%

echo.
echo  [!] The server has stopped.
echo.
pause
exit /b 0

rem ---- already-running branch ------------------------------------------
:running
echo  [=] PolyStrata is ALREADY running on port %PS_PORT%.
echo.
echo      Chat page:   http://127.0.0.1:%PS_PORT%/
echo      OpenAI API:  http://127.0.0.1:%PS_PORT%/v1
echo.
choice /c YN /m "  Open the chat page now"
if errorlevel 2 goto end
start "" "http://127.0.0.1:%PS_PORT%/"
:end
exit /b 0
