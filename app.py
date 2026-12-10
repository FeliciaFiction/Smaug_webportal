"""Smaug AI Image Detector - Web Interface

A simple web app that lets you drag and drop images to detect if they're AI-generated.
Uses llama-server with the Smaug GGUF model for CPU-only inference.

Start the server first with start_server.bat, then run:
    python app.py

Open http://127.0.0.1:5000 in your browser.
"""

import base64
import io
import json
import math
import os
import threading
import time
from pathlib import Path

import requests
from flask import Flask, render_template, request, jsonify
from PIL import Image, ImageOps

app = Flask(__name__)

# Configuration
LLAMA_SERVER = "http://127.0.0.1:8081"
HEAD_PATH = Path(__file__).parent / "models" / "head.json"
CROP, SIDE = 528, 576

# Global state
detector_state = {
    "weights": None,
    "bias": None,
    "marker": None,
    "ready": False,
    "error": None,
}


def load_head():
    """Load the classification head weights."""
    if HEAD_PATH.exists():
        with open(HEAD_PATH) as f:
            h = json.load(f)
            detector_state["weights"] = h["weight"]
            detector_state["bias"] = h["bias"]
            return True
    return False


def get_marker():
    """Get the media marker from the llama-server."""
    try:
        r = requests.get(f"{LLAMA_SERVER}/props", timeout=10)
        r.raise_for_status()
        detector_state["marker"] = r.json()["media_marker"]
        return True
    except Exception as e:
        detector_state["error"] = f"Cannot connect to llama-server: {e}"
        return False


def init_detector():
    """Initialize the detector in a background thread."""
    print("Initializing Smaug AI Image Detector...")
    
    if not load_head():
        detector_state["error"] = "head.json not found. Run the download script first."
        return
    
    if not get_marker():
        return
    
    detector_state["ready"] = True
    print("Detector ready!")


def views(img, crops=3):
    """Shorter side to 576 px, then 528 x 528 crops at native resolution."""
    img = ImageOps.exif_transpose(img).convert("RGB")
    w, h = img.size
    
    if min(w, h) > SIDE:
        s = SIDE / min(w, h)
        img = img.resize((round(w * s), round(h * s)), Image.LANCZOS)
    elif min(w, h) < CROP:
        s = CROP / min(w, h)
        img = img.resize((math.ceil(w * s), math.ceil(h * s)), Image.BICUBIC)
    
    w, h = img.size
    cx, cy = (w - CROP) // 2, (h - CROP) // 2
    
    if crops == 1:
        return [img.crop((cx, cy, cx + CROP, cy + CROP))]
    
    if w >= h:
        return [img.crop((x, cy, x + CROP, cy + CROP)) for x in (0, cx, w - CROP)]
    return [img.crop((cx, y, cx + CROP, y + CROP)) for y in (0, cy, h - CROP)]


def compute_logit(view):
    """Compute the logit for a single image view."""
    buf = io.BytesIO()
    view.save(buf, format="PNG")
    
    body = {
        "content": {
            "prompt_string": detector_state["marker"],
            "multimodal_data": [base64.b64encode(buf.getvalue()).decode()],
        },
        "embd_normalize": 2,
    }
    
    r = requests.post(f"{LLAMA_SERVER}/embeddings", json=body, timeout=300)
    r.raise_for_status()
    
    e = r.json()[0]["embedding"]
    e = e[0] if isinstance(e[0], list) else e
    
    return sum(a * x for a, x in zip(detector_state["weights"], e)) + detector_state["bias"]


def detect_image(image_data, crops=3):
    """Detect if an image is AI-generated. Returns probability in [0, 1]."""
    img = Image.open(io.BytesIO(image_data))
    
    logits = [compute_logit(v) for v in views(img, crops)]
    avg_logit = sum(logits) / len(logits)
    probability = 1 / (1 + math.exp(-avg_logit))
    
    return probability


@app.route("/")
def index():
    return render_template("index.html")


@app.route("/status")
def status():
    return jsonify({
        "ready": detector_state["ready"],
        "error": detector_state["error"],
    })


@app.route("/detect", methods=["POST"])
def detect():
    if not detector_state["ready"]:
        return jsonify({"error": "Detector not ready. Is llama-server running?"}), 503
    
    if "image" not in request.files:
        return jsonify({"error": "No image uploaded"}), 400
    
    file = request.files["image"]
    image_data = file.read()
    
    try:
        crops = int(request.form.get("crops", 3))
        probability = detect_image(image_data, crops)
        
        return jsonify({
            "probability": probability,
            "is_ai": probability > 0.5,
            "confidence": abs(probability - 0.5) * 2,  # 0 to 1
        })
    except Exception as e:
        return jsonify({"error": str(e)}), 500


if __name__ == "__main__":
    # Initialize detector in background
    thread = threading.Thread(target=init_detector, daemon=True)
    thread.start()
    
    print("\n" + "=" * 60)
    print("Smaug AI Image Detector - Web Interface")
    print("=" * 60)
    print("\nOpen http://127.0.0.1:5000 in your browser")
    print("Make sure llama-server is running (start_server.bat)")
    print("\nPress Ctrl+C to stop\n")
    
    app.run(host="127.0.0.1", port=5000, debug=False)