#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${1:?Usage: prepare-0.6.9.sh <extracted-project-dir>}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
RUNTIME_TARGET="$PROJECT_DIR/app/src/main/java/com/omnimind/app/OnDeviceAiRuntime.kt"
GRADLE_FILE="$PROJECT_DIR/app/build.gradle.kts"

[[ -f "$RUNTIME_TARGET" ]] || { echo "Missing runtime source: $RUNTIME_TARGET" >&2; exit 1; }
[[ -f "$GRADLE_FILE" ]] || { echo "Missing Gradle file: $GRADLE_FILE" >&2; exit 1; }

# This patch is pinned to the reviewed 0.6.8 source archive. Refuse other versions.
grep -q 'versionCode = 14' "$GRADLE_FILE" || { echo "Expected source versionCode 14" >&2; exit 1; }
grep -q 'versionName = "0.6.8"' "$GRADLE_FILE" || { echo "Expected source versionName 0.6.8" >&2; exit 1; }

(cd "$PROJECT_DIR" && patch --forward -p1 -i "$REPO_DIR/patches/0.6.9/cpu-only-inference.patch")

grep -q 'versionCode = 15' "$GRADLE_FILE"
grep -q 'versionName = "0.6.9"' "$GRADLE_FILE"
if grep -q 'Backend.GPU()' "$RUNTIME_TARGET"; then
  echo "GPU backend is still present in the prepared runtime" >&2
  exit 1
fi

echo "Prepared OmniMind 0.6.9 (versionCode 15) with CPU-only LiteRT-LM inference."
