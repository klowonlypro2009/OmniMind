#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${1:?Usage: prepare-0.6.11.sh <extracted-project-dir>}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PATCH_B64="$REPO_DIR/patches/0.6.11/ai-memory-and-cpu.patch.gz.b64"
GRADLE_FILE="$PROJECT_DIR/app/build.gradle.kts"
RUNTIME_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/OnDeviceAiRuntime.kt"
DATABASE_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MemoryDatabase.java"
PROGUARD_FILE="$PROJECT_DIR/app/proguard-rules.pro"
TEMP_PATCH="$(mktemp)"
trap 'rm -f "$TEMP_PATCH"' EXIT

[[ -f "$GRADLE_FILE" && -f "$RUNTIME_FILE" && -f "$DATABASE_FILE" && -f "$PATCH_B64" ]] || {
  echo "The extracted OmniMind source or 0.6.11 patch is incomplete." >&2
  exit 1
}
grep -q 'versionCode = 14' "$GRADLE_FILE"
grep -q 'versionName = "0.6.8"' "$GRADLE_FILE"

base64 --decode "$PATCH_B64" | gzip --decompress > "$TEMP_PATCH"
(cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_PATCH")

grep -q 'versionCode = 17' "$GRADLE_FILE"
grep -q 'versionName = "0.6.11"' "$GRADLE_FILE"
grep -q 'isMinifyEnabled = true' "$GRADLE_FILE"
grep -Fq -- '-keep class com.google.ai.edge.litertlm.** { *; }' "$PROGUARD_FILE"
grep -Fq 'applicationId = "com.omnimind.app"' "$GRADLE_FILE"
grep -Fq 'private static final int DATABASE_VERSION = 3;' "$DATABASE_FILE"
grep -Fq 'Backend.CPU(threadCount = cpuThreads)' "$RUNTIME_FILE"
if grep -q 'Backend.GPU()\|GPU_BACKEND' "$RUNTIME_FILE"; then
  echo "Unsafe GPU inference path remains in the prepared runtime." >&2
  exit 1
fi

echo "Prepared OmniMind 0.6.11 with bounded CPU threading and improved local memory recall."
