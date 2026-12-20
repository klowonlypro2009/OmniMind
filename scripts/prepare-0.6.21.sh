#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${1:?Usage: prepare-0.6.21.sh <extracted-project-dir>}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PATCH_B64="$REPO_DIR/patches/0.6.21/folder-navigation.patch.gz.b64"
TEMP_PATCH="$(mktemp)"
trap 'rm -f "$TEMP_PATCH"' EXIT

[[ -s "$PATCH_B64" ]] || { echo "Missing folder-navigation patch: $PATCH_B64" >&2; exit 1; }

bash "$REPO_DIR/scripts/prepare-0.6.20.sh" "$PROJECT_DIR"
base64 --decode "$PATCH_B64" | gzip --decompress > "$TEMP_PATCH"
(cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_PATCH")

GRADLE_FILE="$PROJECT_DIR/app/build.gradle.kts"
DATABASE_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MemoryDatabase.java"
MAIN_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MainActivity.java"

grep -q 'applicationId = "com.omnimind.app"' "$GRADLE_FILE"
grep -q 'versionCode = 27' "$GRADLE_FILE"
grep -q 'versionName = "0.6.21"' "$GRADLE_FILE"
grep -Fq 'private static final int DATABASE_VERSION = 3;' "$DATABASE_FILE"
grep -Fq 'private boolean folderTransitioning = false;' "$MAIN_FILE"
grep -Fq 'private void openFolder(String category, @Nullable View sourceTitleView)' "$MAIN_FILE"
grep -Fq 'private void closeFolder()' "$MAIN_FILE"
grep -Fq 'folderBackRequested' "$MAIN_FILE"
grep -Fq 'android.provider.Settings.Global.ANIMATOR_DURATION_SCALE' "$MAIN_FILE"
grep -Fq 'setDuration(190L)' "$MAIN_FILE"

echo "Prepared OmniMind 0.6.21: reversible folder slide navigation, title hand-off, rapid-tap/back handling, and reduced-motion support."
