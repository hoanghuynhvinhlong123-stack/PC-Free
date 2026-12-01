#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [[ ! -f .env ]]; then
  echo "Missing .env. Create it from .env.example and set a unique Windows password."
  exit 1
fi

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

# Compose reads .env itself. Validate without sourcing it in the shell.
if ! docker compose -f windows10.yml config -q; then
  echo "Invalid Compose configuration or missing .env values. Check .env locally."
  exit 1
fi

ROOT="$(docker info --format '{{.DockerRootDir}}' 2>/dev/null || true)"
if [[ "$ROOT" != "/tmp/docker-data" ]]; then
  echo "Warning: Docker Root Dir is '$ROOT', not /tmp/docker-data."
  echo "The daemon storage change may not have been applied; check docker info."
fi

OVERRIDE="$(mktemp)"
trap 'rm -f "$OVERRIDE"' EXIT
{
  echo 'services:'
  echo '  windows:'
  if [[ -c /dev/kvm ]]; then
    echo '    devices:'
    echo '      - /dev/kvm:/dev/kvm'
    echo '    environment:'
    echo '      KVM: "Y"'
    echo "KVM device found: hardware virtualization will be enabled."
  else
    echo "Warning: /dev/kvm is unavailable. Windows may use software emulation and run very slowly."
    echo "If startup fails or performance is unusable, this Codespace host may not support Windows virtualization."
  fi
  if [[ -c /dev/net/tun ]]; then
    if [[ ! -c /dev/kvm ]]; then echo '    devices:'; fi
    echo '      - /dev/net/tun:/dev/net/tun'
  fi
} > "$OVERRIDE"

if [[ -c /dev/kvm || -c /dev/net/tun ]]; then
  docker compose -f windows10.yml -f "$OVERRIDE" up -d
else
  docker compose -f windows10.yml up -d
fi

echo
echo "Container status:"
docker compose -f windows10.yml ps
echo
echo "Open the Codespaces PORTS tab and open port 8006."
echo "Keep port 8006 PRIVATE; do not make it public."
