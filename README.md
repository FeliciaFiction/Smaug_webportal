# Smaug AI Image Detector

A local web interface for detecting AI-generated images using the [Smaug AI Image Detector](https://huggingface.co/abacusai/Smaug-AI-Image-Detector) model with llama.cpp (CPU-only).

## Features

- 🖱️ **Drag & Drop**: Simply drag an image anywhere on the webpage to analyze it
- 🔄 **Continuous Use**: Drag a new image at any time — no reset needed
- ⚡ **Fast Mode**: Optional 1-crop mode for ~3x faster inference (slightly less accurate)
- 💻 **CPU Only**: Runs entirely on your CPU using llama.cpp with GGUF quantization
- 🔒 **Private**: All processing happens locally, no images leave your computer

## Requirements

- Windows 10/11 (x64) or Linux (x86_64/aarch64)
- Python 3.8+ with venv support
- ~1.5 GB disk space (llama-server binaries + model files)
- Internet connection for the first-time install

## Setup

### Quick Install (recommended)

Clone the repository, then run the install script for your platform. It creates the venv, installs dependencies, downloads llama-server from GitHub, and downloads the models:

**Windows:**
```powershell
git clone https://github.com/FeliciaFiction/Smaug_webportal.git
cd Smaug_webportal
.\install.bat
```

**Linux:**
```bash
git clone https://github.com/FeliciaFiction/Smaug_webportal.git
cd Smaug_webportal
chmod +x install.sh start_server.sh stop_server.sh
./install.sh
```

> **Note for WSL users:** Run the scripts from your WSL home directory (e.g. `~/Smaug_webportal`), not from `/mnt/c/...`. The Windows filesystem doesn't support the symlinks Python venvs need.

### Manual Setup

#### 1. Download llama-server

Download the latest build from the [llama.cpp releases](https://github.com/ggml-org/llama.cpp/releases):
- **Windows**: `llama-bXXXXX-bin-win-vulkan-x64.zip` (or CUDA variant)
- **Linux**: `llama-bXXXXX-bin-ubuntu-vulkan-x64.tar.gz` (or arm64 variant)

Extract it into a `llama.cpp` folder in the project directory.

#### 2. Install Python Dependencies

**Windows:**
```powershell
python -m venv .venv
.\.venv\Scripts\pip install flask pillow requests huggingface_hub
```

**Linux:**
```bash
python3 -m venv .venv
./.venv/bin/pip install flask pillow requests huggingface_hub
```

#### 3. Download Model Files

**Windows:**
```powershell
.\.venv\Scripts\python -c "from huggingface_hub import hf_hub_download; [hf_hub_download('abacusai/Smaug-AI-Image-Detector-GGUF', f, local_dir='models') for f in ['Smaug-AI-Image-Detector-Q8_0.gguf', 'mmproj-Smaug-AI-Image-Detector-Q8_0.gguf', 'head.json']]"
```

**Linux:**
```bash
./.venv/bin/python -c "from huggingface_hub import hf_hub_download; [hf_hub_download('abacusai/Smaug-AI-Image-Detector-GGUF', f, local_dir='models') for f in ['Smaug-AI-Image-Detector-Q8_0.gguf', 'mmproj-Smaug-AI-Image-Detector-Q8_0.gguf', 'head.json']]"
```

## Usage

### One-Click Start (recommended)

Run the start script for your platform — it launches llama-server and the web portal in the background, waits for them to be ready, and opens your browser:

**Windows:**
```powershell
.\start_server.bat
```

**Linux:**
```bash
./start_server.sh
```

The browser opens automatically at http://127.0.0.1:5000

Server output is logged to:
- `logs/llama-server.log` — the inference backend
- `logs/web.log` — the Flask web app

To stop both servers, run:

**Windows:**
```powershell
.\stop_server.bat
```

**Linux:**
```bash
./stop_server.sh
```

### Manual Start

#### Step 1: Start the llama-server

**Windows:**
```powershell
.\llama.cpp\llama-server.exe -m models\Smaug-AI-Image-Detector-Q8_0.gguf --mmproj models\mmproj-Smaug-AI-Image-Detector-Q8_0.gguf --embeddings --pooling mean --image-max-tokens 140 --port 8081 --host 127.0.0.1 -ngl 0
```

**Linux:**
```bash
./llama.cpp/llama-server -m models/Smaug-AI-Image-Detector-Q8_0.gguf --mmproj models/mmproj-Smaug-AI-Image-Detector-Q8_0.gguf --embeddings --pooling mean --image-max-tokens 140 --port 8081 --host 127.0.0.1 -ngl 0
```

Wait for it to show the server is listening on port 8081. Keep this window open.

#### Step 2: Start the Web Interface

In a new terminal:

**Windows:**
```powershell
.\.venv\Scripts\python app.py
```

**Linux:**
```bash
./.venv/bin/python app.py
```

### Step 3: Open in Browser

Open your browser and navigate to:

```
http://127.0.0.1:5000
```

### Step 4: Analyze Images

1. Drag and drop any image anywhere on the page
2. Wait for the analysis (a few seconds on CPU)
3. View the result: AI-generated or real photo
4. Drag another image to analyze it — the result updates automatically

## How It Works

1. **llama-server** runs the Smaug vision encoder (EmbeddingGemma-2) in embedding mode
2. **Web app** crops the image into 528×528 views (3 crops by default)
3. Each crop is sent to llama-server to get a 768-dimensional embedding
4. A linear classification head converts embeddings to logits
5. Logits are averaged and passed through sigmoid to get the final probability

## Configuration

- **Port**: llama-server runs on port 8081, web app on port 5000
- **Crops**: Default is 3 crops (more accurate), fast mode uses 1 crop
- **Threshold**: 0.5 is the default threshold for AI vs real classification

## Troubleshooting

### "Cannot connect to llama-server"

Make sure `start_server.bat` (Windows) or `start_server.sh` (Linux) has been run and the server is listening on port 8081. Check `logs/llama-server.log` for errors.

### "Detector not ready"

Wait a few seconds after starting for it to initialize. Check `logs/web.log` for error messages.

### Slow inference

- Use "Fast mode" checkbox for ~3x speedup (slightly less accurate)
- Close other applications to free up CPU
- The model is ~536 MB total, first inference may be slower

### Model files not found

Re-run the download command from the Setup section.

## Technical Details

- **Model**: Smaug-AI-Image-Detector-Q8_0 (310 MB) + mmproj (226 MB)
- **Architecture**: EmbeddingGemma-2 vision encoder + linear classifier
- **Input**: Any image, processed as three 528×528 crops at native resolution
- **Output**: Probability in [0, 1] that the image is AI-generated
- **Performance**: ~2-5 seconds per image on CPU (depends on your CPU)

## Credits

- **Model**: [Smaug-AI-Image-Detector](https://huggingface.co/abacusai/Smaug-AI-Image-Detector) by [Abacus.AI](https://abacus.ai/)
- **Base Model**: [Google EmbeddingGemma-2](https://huggingface.co/google/embeddinggemma-2)
- **Inference**: [llama.cpp](https://github.com/ggml-org/llama.cpp)
- **GGUF Conversion**: [Smaug-AI-Image-Detector-GGUF](https://huggingface.co/abacusai/Smaug-AI-Image-Detector-GGUF)

### Citation

If you use this model in your research, please cite:

```bibtex
@misc{abacusai2026smaugaiimagedetector,
  title  = {Smaug-AI-Image-Detector},
  author = {Abacus.AI},
  year   = {2026},
  url    = {https://huggingface.co/abacusai/Smaug-AI-Image-Detector}
}
```

## License

Apache 2.0 (same as the base model and EmbeddingGemma-2)
