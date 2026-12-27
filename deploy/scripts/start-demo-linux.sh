#!/usr/bin/env bash
# Launch the 3 SwarRelay / IIIT-NR voice-agent microservices on Linux (Conda env: minor)
# Usage: bash deploy/scripts/start-demo-linux.sh
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
APP_ROOT="$REPO_ROOT/code/daddycode"
PYTHON_BIN="${PYTHON_BIN:-/home/rtx/miniconda3/envs/minor/bin/python}"
LOG_DIR="$REPO_ROOT/deploy/logs"
mkdir -p "$LOG_DIR"

if [[ ! -x "$PYTHON_BIN" ]]; then
  echo "ERROR: Python interpreter not found at $PYTHON_BIN"
  echo "Activate your 'minor' Conda env or set PYTHON_BIN=/path/to/python."
  exit 1
fi

echo "==> Starting TTS Server (:8000)..."
(cd "$APP_ROOT/TTS" && "$PYTHON_BIN" -m uvicorn tts_server:app --host 127.0.0.1 --port 8000) \
  > "$LOG_DIR/tts.log" 2>&1 &
TTS_PID=$!

echo "==> Starting STT + Local BGE-M3 Embedder (:8001)..."
(cd "$APP_ROOT/STT/stt-service" && STT_HOST=127.0.0.1 STT_PORT=8001 STT_EOS_SILENCE_MS=800 STT_EOU_MIN_SILENCE_MS=450 "$PYTHON_BIN" run.py) \
  > "$LOG_DIR/stt.log" 2>&1 &
STT_PID=$!

echo "==> Starting Streamlit Voice UI (:8501)..."
(cd "$APP_ROOT" && "$PYTHON_BIN" -m streamlit run app/main_streamlit.py --server.address 127.0.0.1 --server.port 8501 --server.headless true) \
  > "$LOG_DIR/app.log" 2>&1 &
APP_PID=$!

cleanup() {
  echo ""
  echo "==> Stopping services..."
  kill "$TTS_PID" "$STT_PID" "$APP_PID" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

echo ""
echo "Services started (PIDs: TTS=$TTS_PID, STT=$STT_PID, APP=$APP_PID)"
echo "Logs: $LOG_DIR/{tts,stt,app}.log"
echo ""
echo "Local UI:   http://127.0.0.1:8501"
echo "TTS Health: http://127.0.0.1:8000/health"
echo "STT Health: http://127.0.0.1:8001/health"
echo ""
echo "To expose live over HTTPS for presentations, run in another terminal:"
echo "  caddy run --config \"$REPO_ROOT/deploy/proxy/Caddyfile\""
echo "  cloudflared tunnel --url http://127.0.0.1:8080"
echo ""
echo "Press Ctrl+C to stop all three services."
wait
