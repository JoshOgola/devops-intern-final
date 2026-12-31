#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

NOMAD_ALLOC_DIR="${NOMAD_ALLOC_DIR:-$HOME/.local/share/devops-intern-final/nomad/alloc}"

if [[ ! -d "$NOMAD_ALLOC_DIR" ]]; then
    echo "ERROR: Nomad allocation directory not found: $NOMAD_ALLOC_DIR" >&2
    echo "Set NOMAD_ALLOC_DIR to your actual Nomad allocation directory." >&2
    exit 1
fi

export NOMAD_ALLOC_DIR

echo "Using Nomad allocation directory: $NOMAD_ALLOC_DIR"

docker compose \
    -f "$SCRIPT_DIR/docker-compose.yaml" \
    up -d
