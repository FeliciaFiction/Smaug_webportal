@echo off
setlocal
cd /d "%~dp0"

echo Starting Smaug AI Image Detector (background)...
echo.

if not exist "logs" mkdir logs

REM Start llama-server hidden, logging to logs\llama-server.log
powershell -Command "Start-Process -FilePath '%~dp0llama.cpp\llama-server.exe' -ArgumentList '-m','models\Smaug-AI-Image-Detector-Q8_0.gguf','--mmproj','models\mmproj-Smaug-AI-Image-Detector-Q8_0.gguf','--embeddings','--pooling','mean','--image-max-tokens','140','--port','8081','--host','127.0.0.1','-ngl','0' -WorkingDirectory '%~dp0.' -WindowStyle Hidden -RedirectStandardOutput '%~dp0logs\llama-server.log' -RedirectStandardError '%~dp0logs\llama-server.err.log'"

REM Wait for the server to be ready (poll the health endpoint)
echo Waiting for llama-server to start...
:waitloop
timeout /t 2 /nobreak >nul
powershell -Command "try { (Invoke-WebRequest -Uri http://127.0.0.1:8081/health -UseBasicParsing -TimeoutSec 2).StatusCode } catch { exit 1 }" >nul 2>&1
if errorlevel 1 goto waitloop
echo llama-server is ready!
echo.

REM Start the web portal hidden (pythonw = no console window), logging to logs\web.log
start "" /b "%~dp0.venv\Scripts\pythonw.exe" "%~dp0app.py" > "%~dp0logs\web.log" 2>&1

REM Give the web app a moment, then open the browser
timeout /t 3 /nobreak >nul
start "" "http://127.0.0.1:5000"

echo.
echo ============================================================
echo  Both servers are running in the background.
echo.
echo  - llama-server : port 8081  (log: logs\llama-server.log)
echo  - Web portal   : port 5000  (log: logs\web.log)
echo.
echo  To stop them, run: stop_server.bat
echo ============================================================
timeout /t 5