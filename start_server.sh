#!/bin/bash
set -e

cd "$(dirname "$0")"

echo "Starting Smaug AI Image Detector (background)..."
echo ""

mkdir -p logs

# Start llama-server in background, logging to logs/llama-server.log
./llama.cpp/llama-server \
    -m models/Smaug-AI-Image-Detector-Q8_0.gguf \
    --mmproj models/mmproj-Smaug-AI-Image-Detector-Q8_0.gguf \
    --embeddings \
    --pooling mean \
    --image-max-tokens 140 \
    --port 8081 \
    --host 127.0.0.1 \
    -ngl 0 \
    > logs/llama-server.log 2>&1 &

LLAMA_PID=$!
echo $LLAMA_PID > logs/llama-server.pid

# Wait for the server to be ready (poll the health endpoint)
echo "Waiting for llama-server to start..."
while true; do
    if curl -s -o /dev/null -w "%{http_code}" http://127.0.0.1:8081/health | grep -q "200"; then
        break
    fi
    sleep 2
done
echo "llama-server is ready!"
echo ""

# Start the web portal in background, logging to logs/web.log
.venv/bin/python app.py > logs/web.log 2>&1 &
WEB_PID=$!
echo $WEB_PID > logs/web.pid

# Give the web app a moment, then open the browser
sleep 3

# Try to open browser (works on most Linux desktops)
if command -v xdg-open &> /dev/null; then
    xdg-open http://127.0.0.1:5000 > /dev/null 2>&1 &
elif command -v sensible-browser &> /dev/null; then
    sensible-browser http://127.0.0.1:5000 > /dev/null 2>&1 &
fi

echo ""
echo "============================================================"
echo " Both servers are running in the background."
echo ""
echo " - llama-server : port 8081  (log: logs/llama-server.log)"
echo " - Web portal   : port 5000  (log: logs/web.log)"
echo ""
echo " To stop them, run: ./stop_server.sh"
echo "============================================================"