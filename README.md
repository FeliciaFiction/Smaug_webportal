# Smaug AI Image Detector

A local web interface for detecting AI-generated images using the [Smaug AI Image Detector](https://huggingface.co/abacusai/Smaug-AI-Image-Detector) model with llama.cpp (CPU-only).

## Features

- 🖱️ **Drag & Drop**: Simply drag an image anywhere on the webpage to analyze it
- 🔄 **Continuous Use**: Drag a new image at any time — no reset needed
- ⚡ **Fast Mode**: Optional 1-crop mode for ~3x faster inference (slightly less accurate)
- 💻 **CPU Only**: Runs entirely on your CPU using llama.cpp with GGUF quantization
- 🔒 **Private**: All processing happens locally, no images leave your computer

## Requirements

- Windows with llama.cpp binaries (already at `d:\git\llama-vulkan`)
- Python 3.8+ with venv support
- ~600 MB disk space for model files

## Setup

### Quick Install (recommended)

Run the install script — it creates the venv, installs dependencies, and downloads the models:

```powershell
d:\git\Smaug\install.bat
```

### Manual Setup

#### 1. Download Model Files

```powershell
d:\git\Smaug\.venv\Scripts\python -c "from huggingface_hub import hf_hub_download; import os; os.makedirs('d:/git/Smaug/models', exist_ok=True); [hf_hub_download('abacusai/Smaug-AI-Image-Detector-GGUF', f, local_dir='d:/git/Smaug/models') for f in ['Smaug-AI-Image-Detector-Q8_0.gguf', 'mmproj-Smaug-AI-Image-Detector-Q8_0.gguf', 'head.json']]"
```

#### 2. Install Python Dependencies

```powershell
d:\git\Smaug\.venv\Scripts\pip install flask pillow requests
```

## Usage

### One-Click Start (recommended)

Run the start script — it launches llama-server, waits for it to be ready, starts the web portal, and opens your browser:

```powershell
d:\git\Smaug\start_server.bat
```

Two windows open:
- **Smaug llama-server**: the inference backend (keep it open)
- **Smaug Web Portal**: the Flask web app (keep it open)

The browser opens automatically at http://127.0.0.1:5000

### Manual Start

#### Step 1: Start the llama-server

```powershell
d:\git\llama-vulkan\llama-server.exe -m d:\git\Smaug\models\Smaug-AI-Image-Detector-Q8_0.gguf --mmproj d:\git\Smaug\models\mmproj-Smaug-AI-Image-Detector-Q8_0.gguf --embeddings --pooling mean --image-max-tokens 140 --port 8081 --host 127.0.0.1 -ngl 0
```

Wait for it to show the server is listening on port 8081. Keep this window open.

**Note:** The server runs on port 8081 (not 8080, which is used by another service on your system).

#### Step 2: Start the Web Interface

In a new terminal:

```powershell
d:\git\Smaug\.venv\Scripts\python d:\git\Smaug\app.py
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

Make sure `start_server.bat` is running and shows the server is listening on port 8081.

### "Detector not ready"

Wait a few seconds after starting `app.py` for it to initialize. Check the terminal for error messages.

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