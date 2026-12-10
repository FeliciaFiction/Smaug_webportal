@echo off
setlocal
cd /d "%~dp0"

echo Starting llama-server with Smaug AI Image Detector (CPU only)...
echo.

REM Start llama-server in a separate window
start "Smaug llama-server" cmd /k "cd /d "%~dp0." && llama.cpp\llama-server.exe -m models\Smaug-AI-Image-Detector-Q8_0.gguf --mmproj models\mmproj-Smaug-AI-Image-Detector-Q8_0.gguf --embeddings --pooling mean --image-max-tokens 140 --port 8081 --host 127.0.0.1 -ngl 0"

REM Wait for the server to be ready (poll the health endpoint)
echo Waiting for llama-server to start...
:waitloop
timeout /t 2 /nobreak >nul
powershell -Command "try { (Invoke-WebRequest -Uri http://127.0.0.1:8081/health -UseBasicParsing -TimeoutSec 2).StatusCode } catch { exit 1 }" >nul 2>&1
if errorlevel 1 goto waitloop
echo llama-server is ready!
echo.

REM Start the web portal in a separate window
start "Smaug Web Portal" cmd /k "cd /d "%~dp0." && .venv\Scripts\python.exe app.py"

REM Give the web app a moment, then open the browser
timeout /t 3 /nobreak >nul
start "" "http://127.0.0.1:5000"

echo.
echo Both servers started. You can close this window.
echo - llama-server window: the inference backend
echo - Smaug Web Portal window: the Flask web app
timeout /t 5