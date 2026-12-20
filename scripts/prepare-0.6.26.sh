#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${1:?Usage: prepare-0.6.26.sh <extracted-project-dir>}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PATCH_B64="$REPO_DIR/patches/0.6.26/home-screen-simplify.patch.gz.b64"
TEMP_PATCH="$(mktemp)"
trap 'rm -f "$TEMP_PATCH"' EXIT

[[ -s "$PATCH_B64" ]] || { echo "Missing calm Home patch: $PATCH_B64" >&2; exit 1; }

bash "$REPO_DIR/scripts/prepare-0.6.25.sh" "$PROJECT_DIR"
base64 --decode "$PATCH_B64" | gzip --decompress > "$TEMP_PATCH"
(cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_PATCH")

GRADLE_FILE="$PROJECT_DIR/app/build.gradle.kts"
MAIN_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MainActivity.java"
DB_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MemoryDatabase.java"

grep -Fq 'applicationId = "com.omnimind.app"' "$GRADLE_FILE"
grep -Fq 'versionCode = 32' "$GRADLE_FILE"
grep -Fq 'versionName = "0.6.26"' "$GRADLE_FILE"
grep -Fq 'private static final int DATABASE_VERSION = 5;' "$DB_FILE"
grep -Fq 'CREATE TABLE IF NOT EXISTS goals' "$DB_FILE"
if grep -Fq 'Your mind, organized.' "$MAIN_FILE"; then echo 'Obsolete Home hero remains' >&2; exit 1; fi
if grep -Fq 'Browse folders' "$MAIN_FILE"; then echo 'Duplicate Browse folders Home action remains' >&2; exit 1; fi
grep -Fq '＋ New' "$MAIN_FILE"
grep -Fq 'homeFocusContainer = null;' "$MAIN_FILE"
grep -Fq 'int limit = Math.min(2, recent.size());' "$MAIN_FILE"
grep -Fq 'text("Recent memories", 17, TEXT, true)' "$MAIN_FILE"

echo "Prepared OmniMind 0.6.26: simplified Home landing screen."
