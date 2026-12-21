#!/usr/bin/env bash
set -euo pipefail
PROJECT_DIR="${1:?Usage: prepare-0.6.29.sh <extracted-project-dir>}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PATCH_B64="$REPO_DIR/patches/0.6.29/ai-first-memory-control.patch.gz.b64"
TEMP_PATCH="$(mktemp)"
trap 'rm -f "$TEMP_PATCH"' EXIT
bash "$REPO_DIR/scripts/prepare-0.6.28.sh" "$PROJECT_DIR"
[[ -s "$PATCH_B64" ]] || { echo "Missing AI-first Home patch: $PATCH_B64" >&2; exit 1; }
base64 --decode "$PATCH_B64" | gzip --decompress > "$TEMP_PATCH"
(cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_PATCH")
GRADLE_FILE="$PROJECT_DIR/app/build.gradle.kts"
MAIN_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MainActivity.java"
COMMAND_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MemoryCommandEngine.java"
grep -Fq 'applicationId = "com.omnimind.app"' "$GRADLE_FILE"
grep -Fq 'versionCode = 35' "$GRADLE_FILE"
grep -Fq 'versionName = "0.6.29"' "$GRADLE_FILE"
grep -Fq 'MemoryCommandEngine.parse(raw)' "$MAIN_FILE"
grep -Fq 'handleMemoryCommand(question)' "$MAIN_FILE"
grep -Fq 'class MemoryCommandEngine' "$COMMAND_FILE"
echo "Prepared OmniMind 0.6.29: AI-first Home and explicit local Vault commands; SQLite v5 preserved."
