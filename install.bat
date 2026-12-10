@echo off
setlocal
cd /d "%~dp0"

echo ============================================================
echo  Smaug AI Image Detector - Install Script
echo ============================================================
echo.

REM --- 1. Create Python virtual environment if missing ---
if not exist ".venv\Scripts\python.exe" (
    echo [1/4] Creating Python virtual environment...
    python -m venv .venv
    if errorlevel 1 (
        echo ERROR: Failed to create venv. Is Python installed and on PATH?
        pause
        exit /b 1
    )
) else (
    echo [1/4] Virtual environment already exists, skipping.
)

REM --- 2. Install Python dependencies ---
echo [2/4] Installing Python dependencies (flask, pillow, requests, huggingface_hub)...
".venv\Scripts\python.exe" -m pip install --upgrade pip >nul
".venv\Scripts\python.exe" -m pip install flask pillow requests huggingface_hub
if errorlevel 1 (
    echo ERROR: Failed to install Python dependencies.
    pause
    exit /b 1
)

REM --- 3. Download llama-server from GitHub ---
echo [3/4] Downloading llama-server from GitHub...
if exist "llama.cpp" rmdir /s /q "llama.cpp"
mkdir llama.cpp
powershell -Command "$ErrorActionPreference = 'Stop'; $releases = Invoke-RestMethod -Uri 'https://api.github.com/repos/ggml-org/llama.cpp/releases?per_page=10'; $rel = $releases | Where-Object { $_.assets.Count -gt 0 } | Select-Object -First 1; $asset = $rel.assets | Where-Object { $_.name -match 'bin-win-vulkan-x64\.zip$' } | Select-Object -First 1; if (-not $asset) { $asset = $rel.assets | Where-Object { $_.name -match 'bin-win-cuda-12\.4-x64\.zip$' } | Select-Object -First 1 }; if ($asset) { Write-Host ('Downloading ' + $asset.name + '...'); Invoke-WebRequest -Uri $asset.browser_download_url -OutFile 'llama.cpp\llama.zip'; Add-Type -AssemblyName System.IO.Compression.FileSystem; [System.IO.Compression.ZipFile]::ExtractToDirectory((Resolve-Path 'llama.cpp\llama.zip').Path, (Join-Path (Get-Location) 'llama.cpp')); Remove-Item 'llama.cpp\llama.zip' } else { throw 'No suitable Windows release found' }"
if errorlevel 1 (
    echo ERROR: Failed to download llama-server. Check your internet connection.
    pause
    exit /b 1
)

REM --- 4. Download model files ---
echo [4/4] Downloading Smaug model files (~550 MB, this may take a while)...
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