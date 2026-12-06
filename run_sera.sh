#!/usr/bin/env bash

set -e

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
BACKEND_DIR="$ROOT_DIR/backend"
BACKEND_PORT=8080
BACKEND_PID=""

cleanup() {
  if [[ -n "$BACKEND_PID" ]]; then
    kill -TERM -- "-$BACKEND_PID" 2>/dev/null || kill "$BACKEND_PID" 2>/dev/null || true
  fi
}

trap cleanup EXIT INT TERM

if ! curl --noproxy '*' -fsS "http://127.0.0.1:$BACKEND_PORT/api/health" >/dev/null 2>&1; then
  BACKEND_VM_PORT=""
  for candidate in $(seq 8183 8200); do
    if ! ss -ltn "sport = :$candidate" | grep -q ":$candidate"; then
      BACKEND_VM_PORT="$candidate"
      break
    fi
  done

  if [[ -z "$BACKEND_VM_PORT" ]]; then
    echo "No free Dart VM service port found between 8183 and 8200." >&2
    exit 1
  fi

  cd "$BACKEND_DIR"
  setsid env PORT="$BACKEND_PORT" dart run --enable-vm-service="$BACKEND_VM_PORT" --enable-asserts .dart_frog/server.dart &
  BACKEND_PID=$!

  for _ in $(seq 1 30); do
    if curl --noproxy '*' -fsS "http://127.0.0.1:$BACKEND_PORT/api/health" >/dev/null 2>&1; then
      break
    fi
    if ! kill -0 "$BACKEND_PID" 2>/dev/null; then
      echo "Dart Frog exited during startup." >&2
      exit 1
    fi
    sleep 0.2
  done
fi

cd "$ROOT_DIR"
flutter run -d linux
