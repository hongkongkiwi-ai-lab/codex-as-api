#!/usr/bin/env bash
# Build/run codex-as-api with Apple Container (macOS 26+, Apple silicon).
set -euo pipefail
command -v container >/dev/null || { echo "Apple Container CLI not found (macOS 26+)" >&2; exit 1; }
IMAGE="${IMAGE:-codex-as-api:local}"
if [ "${PULL:-0}" = "1" ]; then
  container image pull --arch arm64 "${IMAGE}"
else
  container build --arch arm64 -t "$IMAGE" -f Dockerfile .
fi
mkdir -p "${APPDATA:-$PWD/data}"
container delete --force codex-as-api >/dev/null 2>&1 || true
container run --rm -d --name codex-as-api --arch arm64 \
  -p "${PORT:-18080}:18080" \
  -e CODEX_AS_API_HOST=0.0.0.0 -e CODEX_AS_API_PORT=18080 \
  -e CODEX_AS_API_HOME=/data \
  -e CODEX_AS_API_ADMIN_KEY="${CODEX_AS_API_ADMIN_KEY:-}" \
  -e CODEX_AS_API_MODEL="${CODEX_AS_API_MODEL:-}" \
  -v "${APPDATA:-$PWD/data}:/data" \
  "$IMAGE"
echo "started codex-as-api on http://127.0.0.1:${PORT:-18080}"
