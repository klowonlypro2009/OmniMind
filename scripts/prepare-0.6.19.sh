#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${1:?Usage: prepare-0.6.19.sh <extracted-project-dir>}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PATCH_B64="$REPO_DIR/patches/0.6.19/folder-experience.patch.gz.b64"
FIX_PATCH_B64="$REPO_DIR/patches/0.6.19/folder-experience-fix.patch.gz.b64"
TEMP_PATCH="$(mktemp)"
TEMP_FIX_PATCH="$(mktemp)"
trap 'rm -f "$TEMP_PATCH" "$TEMP_FIX_PATCH"' EXIT

[[ -f "$PATCH_B64" ]] || { echo "Missing 0.6.19 folder-experience patch." >&2; exit 1; }
[[ -f "$FIX_PATCH_B64" ]] || { echo "Missing 0.6.19 folder-experience fix patch." >&2; exit 1; }
bash "$REPO_DIR/scripts/prepare-0.6.18.sh" "$PROJECT_DIR"

base64 --decode "$PATCH_B64" | gzip --decompress > "$TEMP_PATCH"
(cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_PATCH")

base64 --decode "$FIX_PATCH_B64" | gzip --decompress > "$TEMP_FIX_PATCH"
(cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_FIX_PATCH")

GRADLE_FILE="$PROJECT_DIR/app/build.gradle.kts"
DATABASE_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MemoryDatabase.java"
MAIN_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MainActivity.java"

grep -q 'applicationId = "com.omnimind.app"' "$GRADLE_FILE"
grep -q 'versionCode = 25' "$GRADLE_FILE"
grep -q 'versionName = "0.6.19"' "$GRADLE_FILE"
grep -Fq 'private static final int DATABASE_VERSION = 3;' "$DATABASE_FILE"
grep -Fq 'private void openFolder(' "$MAIN_FILE"
grep -Fq 'private void closeFolder()' "$MAIN_FILE"
grep -Fq 'folderOpenFlap.animate()' "$MAIN_FILE"
grep -Fq 'private void renderHomeRecent()' "$MAIN_FILE"
grep -Fq 'private void resetFolderTileFlaps()' "$MAIN_FILE"
grep -Fq 'LinearLayout.LayoutParams libraryButtonLp' "$MAIN_FILE"

echo "Prepared OmniMind 0.6.19 with a simplified home, true folder navigation, and reversible folder animation."
