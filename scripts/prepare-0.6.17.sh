#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${1:?Usage: prepare-0.6.17.sh <extracted-project-dir>}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PATCH_B64="$REPO_DIR/patches/0.6.17/silent-self-update.patch.gz.b64"
TEMP_PATCH="$(mktemp)"
trap 'rm -f "$TEMP_PATCH"' EXIT

[[ -f "$PATCH_B64" ]] || { echo "Missing 0.6.17 silent-update patch." >&2; exit 1; }
bash "$REPO_DIR/scripts/prepare-0.6.16.sh" "$PROJECT_DIR"

base64 --decode "$PATCH_B64" | gzip --decompress > "$TEMP_PATCH"
(cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_PATCH")

GRADLE_FILE="$PROJECT_DIR/app/build.gradle.kts"
MANIFEST_FILE="$PROJECT_DIR/app/src/main/AndroidManifest.xml"
MAIN_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MainActivity.java"

grep -q 'versionCode = 23' "$GRADLE_FILE"
grep -q 'versionName = "0.6.17"' "$GRADLE_FILE"
grep -Fq 'android.permission.UPDATE_PACKAGES_WITHOUT_USER_ACTION' "$MANIFEST_FILE"
grep -Fq 'setRequireUserAction' "$MAIN_FILE"
grep -Fq 'STATUS_PENDING_USER_ACTION' "$MAIN_FILE"
grep -Fq 'private static final int DATABASE_VERSION = 3;' \
  "$PROJECT_DIR/app/src/main/java/com/omnimind/app/MemoryDatabase.java"

echo "Prepared OmniMind 0.6.17 with Android's eligible silent self-update request and confirmation fallback."
