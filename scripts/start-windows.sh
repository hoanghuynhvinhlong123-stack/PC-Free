#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [[ ! -f .env ]]; then
  echo "Missing .env. Create it from .env.example and set a unique Windows password."
  exit 1
fi

set -a
# shellcheck disable=SC1091
source ./.env
set +a

: "${WINDOWS_USERNAME:?Set WINDOWS_USERNAME in .env}"
: "${WINDOWS_PASSWORD:?Set WINDOWS_PASSWORD in .env}"

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker CLI not found in this Codespace."
  exit 1
fi
if ! docker compose version >/dev/null 2>&1; then
  echo "Docker Compose v2 is required (docker compose)."
  exit 1
fi
if ! docker info >/dev/null 2>&1; then
  echo "Docker daemon is unavailable. Check the Codespace Docker service and restart it if needed."
  exit 1
fi

ROOT="$(docker info --format '{{.DockerRootDir}}' 2>/dev/null || true)"
if [[ "$ROOT" != "/tmp/docker-data" ]]; then
  echo "Warning: Docker Root Dir is '$ROOT', not /tmp/docker-data."
  echo "The daemon storage change may not have been applied; check docker info."
fi

if [[ -c /dev/kvm ]]; then
  OVERRIDE="$(mktemp)"
  trap 'rm -f "$OVERRIDE"' EXIT
  cat > "$OVERRIDE" <<'YAML'
services:
  windows:
    devices:
      - /dev/kvm:/dev/kvm
YAML
  echo "KVM device found: enabling hardware virtualization."
  docker compose -f windows10.yml -f "$OVERRIDE" up -d
else
  echo "Warning: /dev/kvm is unavailable. Windows may use software emulation and run very slowly."
  echo "If startup fails or performance is unusable, this Codespace host may not support Windows virtualization."
  docker compose -f windows10.yml up -d
fi

echo
echo "Container status:"
docker compose -f windows10.yml ps
echo
echo "Open the Codespaces PORTS tab and open port 8006."
echo "Keep port 8006 PRIVATE; do not make it public."
