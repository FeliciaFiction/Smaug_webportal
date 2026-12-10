@echo off
setlocal
cd /d "%~dp0"

echo ============================================================
echo  Smaug AI Image Detector - Install Script
echo ============================================================
echo.

REM --- 1. Create Python virtual environment if missing ---
if not exist ".venv\Scripts\python.exe" (
    echo [1/3] Creating Python virtual environment...
    python -m venv .venv
    if errorlevel 1 (
        echo ERROR: Failed to create venv. Is Python installed and on PATH?
        pause
        exit /b 1
    )
) else (
    echo [1/3] Virtual environment already exists, skipping.
)

REM --- 2. Install Python dependencies ---
echo [2/3] Installing Python dependencies (flask, pillow, requests, huggingface_hub)...
".venv\Scripts\python.exe" -m pip install --upgrade pip >nul
".venv\Scripts\python.exe" -m pip install flask pillow requests huggingface_hub
if errorlevel 1 (
    echo ERROR: Failed to install Python dependencies.
    pause
    exit /b 1
)

REM --- 3. Download model files ---
echo [3/3] Downloading Smaug model files (~550 MB, this may take a while)...
if not exist "models" mkdir models
".venv\Scripts\python.exe" -c "from huggingface_hub import hf_hub_download; import os; [hf_hub_download('abacusai/Smaug-AI-Image-Detector-GGUF', f, local_dir='models') for f in ['Smaug-AI-Image-Detector-Q8_0.gguf', 'mmproj-Smaug-AI-Image-Detector-Q8_0.gguf', 'head.json']]"
if errorlevel 1 (
    echo ERROR: Failed to download model files. Check your internet connection.
    pause
    exit /b 1
)

echo.
echo ============================================================
echo  Installation complete!
echo.
echo  To start the app, run: start_server.bat
echo ============================================================
pause