#!/bin/bash
set -e

cd "$(dirname "$0")"

echo "============================================================"
echo " Smaug AI Image Detector - Install Script (Linux)"
echo "============================================================"
echo ""

# --- 1. Create Python virtual environment if missing ---
if [ ! -f ".venv/bin/python" ]; then
    echo "[1/4] Creating Python virtual environment..."
    python3 -m venv .venv
    if [ $? -ne 0 ]; then
        echo "ERROR: Failed to create venv. Is Python 3 installed?"
        exit 1
    fi
else
    echo "[1/4] Virtual environment already exists, skipping."
fi

# --- 2. Install Python dependencies ---
echo "[2/4] Installing Python dependencies (flask, pillow, requests, huggingface_hub)..."
.venv/bin/python -m pip install --upgrade pip > /dev/null
.venv/bin/python -m pip install flask pillow requests huggingface_hub
if [ $? -ne 0 ]; then
    echo "ERROR: Failed to install Python dependencies."
    exit 1
fi

# --- 3. Download llama-server from GitHub ---
echo "[3/4] Downloading llama-server from GitHub..."
if [ -d "llama.cpp" ]; then
    rm -rf llama.cpp
fi
mkdir -p llama.cpp

# Detect architecture and download appropriate release
ARCH=$(uname -m)
if [ "$ARCH" = "x86_64" ]; then
    ASSET_PATTERN="bin-ubuntu-vulkan-x64"
elif [ "$ARCH" = "aarch64" ]; then
    ASSET_PATTERN="bin-ubuntu-vulkan-arm64"
else
    echo "ERROR: Unsupported architecture: $ARCH"
    exit 1
fi

# Get latest release with assets
RELEASE_JSON=$(curl -s "https://api.github.com/repos/ggml-org/llama.cpp/releases?per_page=10")
DOWNLOAD_URL=$(echo "$RELEASE_JSON" | python3 -c "
import sys, json
releases = json.load(sys.stdin)
for rel in releases:
    for asset in rel.get('assets', []):
        if '$ASSET_PATTERN' in asset['name'] and asset['name'].endswith('.tar.gz'):
            print(asset['browser_download_url'])
            sys.exit(0)
print('')
")

if [ -z "$DOWNLOAD_URL" ]; then
    echo "ERROR: No suitable Linux release found for $ARCH"
    exit 1
fi

echo "Downloading llama-server..."
curl -L -o llama.cpp/llama.tar.gz "$DOWNLOAD_URL"
if [ $? -ne 0 ]; then
    echo "ERROR: Failed to download llama-server."
    exit 1
fi

tar -xzf llama.cpp/llama.tar.gz -C llama.cpp --strip-components=1
rm llama.cpp/llama.tar.gz

if [ ! -f "llama.cpp/llama-server" ]; then
    echo "ERROR: llama-server binary not found after extraction."
    exit 1
fi

chmod +x llama.cpp/llama-server

# --- 4. Download model files ---
echo "[4/4] Downloading Smaug model files (~550 MB, this may take a while)..."
mkdir -p models
.venv/bin/python -c "
from huggingface_hub import hf_hub_download
files = ['Smaug-AI-Image-Detector-Q8_0.gguf', 'mmproj-Smaug-AI-Image-Detector-Q8_0.gguf', 'head.json']
for f in files:
    hf_hub_download('abacusai/Smaug-AI-Image-Detector-GGUF', f, local_dir='models')
"
if [ $? -ne 0 ]; then
    echo "ERROR: Failed to download model files."
    exit 1
fi

echo ""
echo "============================================================"
echo " Installation complete!"
echo ""
echo " To start the app, run: ./start_server.sh"
echo "============================================================"