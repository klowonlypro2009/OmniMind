#!/usr/bin/env bash
set -euo pipefail
PROJECT_DIR="${1:?Usage: prepare-0.6.28.sh <extracted-project-dir>}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
# Start from the verified v0.6.27 project; v0.6.28 feature patches are layered here.
bash "$REPO_DIR/scripts/prepare-0.6.27.sh" "$PROJECT_DIR"
echo "Prepared v0.6.28 diagnostic baseline; feature implementation patches pending."
