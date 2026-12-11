#!/bin/bash

cd "$(dirname "$0")"

echo "Stopping Smaug AI Image Detector servers..."

# Stop llama-server
if [ -f "logs/llama-server.pid" ]; then
    PID=$(cat logs/llama-server.pid)
    if kill -0 "$PID" 2>/dev/null; then
        kill "$PID"
        echo "Stopped llama-server (PID: $PID)"
    fi
    rm -f logs/llama-server.pid
fi

# Stop the Flask web portal
if [ -f "logs/web.pid" ]; then
    PID=$(cat logs/web.pid)
    if kill -0 "$PID" 2>/dev/null; then
        kill "$PID"
        echo "Stopped web portal (PID: $PID)"
    fi
    rm -f logs/web.pid
fi

echo "Servers stopped."