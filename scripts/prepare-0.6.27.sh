#!/usr/bin/env bash
set -euo pipefail
PROJECT_DIR="${1:?Usage: prepare-0.6.27.sh <extracted-project-dir>}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PATCH_B64="$REPO_DIR/patches/0.6.27/editor-and-form-redesign.patch.gz.b64"
TEMP_PATCH="$(mktemp)"
trap 'rm -f "$TEMP_PATCH"' EXIT
[[ -s "$PATCH_B64" ]] || { echo "Missing UI renovation patch: $PATCH_B64" >&2; exit 1; }
bash "$REPO_DIR/scripts/prepare-0.6.26.sh" "$PROJECT_DIR"
base64 --decode "$PATCH_B64" | gzip --decompress > "$TEMP_PATCH"
(cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_PATCH")
GRADLE_FILE="$PROJECT_DIR/app/build.gradle.kts"
MAIN_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MainActivity.java"
DB_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MemoryDatabase.java"
grep -Fq 'applicationId = "com.omnimind.app"' "$GRADLE_FILE"
grep -Fq 'versionCode = 33' "$GRADLE_FILE"
grep -Fq 'versionName = "0.6.27"' "$GRADLE_FILE"
grep -Fq 'private static final int DATABASE_VERSION = 5;' "$DB_FILE"
grep -Fq 'CREATE TABLE IF NOT EXISTS goals' "$DB_FILE"
grep -Fq 'More options  ▾' "$MAIN_FILE"
grep -Fq 'sizeFormDialog(dialog, 0.82f)' "$MAIN_FILE"
grep -Fq 'SOFT_INPUT_ADJUST_RESIZE' "$MAIN_FILE"
echo "Prepared OmniMind 0.6.27: calm Home and compact responsive creation/edit forms."
