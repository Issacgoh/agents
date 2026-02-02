#!/usr/bin/env bash
set -euo pipefail

PORT="${OLLAMA_PORT:-11434}"
HOST="${OLLAMA_HOST:-127.0.0.1}:${PORT}"
LOG_DIR="${OLLAMA_LOG_DIR:-./logs}"
PID_FILE="${OLLAMA_PID_FILE:-./ollama.pid}"

mkdir -p "$LOG_DIR"

# If already running, exit cleanly
if [ -f "$PID_FILE" ] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
  echo "Ollama already running (pid $(cat "$PID_FILE")) on http://${HOST}"
  exit 0
fi

# Clean stale pid file
rm -f "$PID_FILE"

echo "Starting Ollama on http://${HOST}"
echo "Logs: ${LOG_DIR}/ollama.log"

# Recommended opts for Apple Silicon (can tweak later)
export OLLAMA_HOST="$HOST"
export OLLAMA_FLASH_ATTENTION="${OLLAMA_FLASH_ATTENTION:-1}"
export OLLAMA_KV_CACHE_TYPE="${OLLAMA_KV_CACHE_TYPE:-q8_0}"

# Start in background
nohup ollama serve > "${LOG_DIR}/ollama.log" 2>&1 &
echo $! > "$PID_FILE"

sleep 0.4

if kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
  echo "✅ Started (pid $(cat "$PID_FILE"))"
  echo "Health check: curl -i http://${HOST}/"
else
  echo "❌ Failed to start. Tail logs:"
  tail -n 120 "${LOG_DIR}/ollama.log" || true
  exit 1
fi
