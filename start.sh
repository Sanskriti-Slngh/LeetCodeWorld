#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

BACKEND_PORT="${BACKEND_PORT:-8000}"
FRONTEND_PORT="${FRONTEND_PORT:-3000}"
VENV_DIR="$ROOT_DIR/.venv"

if ! command -v python3 >/dev/null 2>&1; then
  echo "Python 3 is required. Install it from https://www.python.org/downloads/"
  exit 1
fi

if ! command -v node >/dev/null 2>&1 || ! command -v npm >/dev/null 2>&1; then
  echo "Node.js and npm are required. Install them from https://nodejs.org/"
  exit 1
fi

if [[ ! -x "$VENV_DIR/bin/python" ]]; then
  echo "Creating Python environment..."
  python3 -m venv "$VENV_DIR"
fi

echo "Checking backend dependencies..."
"$VENV_DIR/bin/python" -m pip install -q -r backend/requirements.txt

echo "Checking frontend dependencies..."
(cd web && npm install --silent)

if [[ ! -f "$ROOT_DIR/.env" ]]; then
  cp "$ROOT_DIR/.env.example" "$ROOT_DIR/.env"
  echo "Created .env from .env.example. An OpenAI key is only needed to generate new plans."
fi

cleanup() {
  trap - EXIT INT TERM
  [[ -n "${BACKEND_PID:-}" ]] && kill "$BACKEND_PID" 2>/dev/null || true
  [[ -n "${FRONTEND_PID:-}" ]] && kill "$FRONTEND_PID" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

echo "Starting LeetCode Worlds..."
FRONTEND_ORIGIN="http://localhost:${FRONTEND_PORT}" \
  "$VENV_DIR/bin/python" -m uvicorn backend.app:app --host 127.0.0.1 --port "$BACKEND_PORT" &
BACKEND_PID=$!

(cd web && npm run dev -- --hostname 127.0.0.1 --port "$FRONTEND_PORT") &
FRONTEND_PID=$!

URL="http://127.0.0.1:${FRONTEND_PORT}"
echo "Game: $URL"
echo "API:  http://127.0.0.1:${BACKEND_PORT}/docs"
echo "Press Ctrl-C to stop both servers."

if command -v open >/dev/null 2>&1; then
  open "$URL" >/dev/null 2>&1 || true
fi

wait "$BACKEND_PID" "$FRONTEND_PID"