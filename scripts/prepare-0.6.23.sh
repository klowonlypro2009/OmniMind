#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${1:?Usage: prepare-0.6.23.sh <extracted-project-dir>}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PATCH_B64="$REPO_DIR/patches/0.6.23/home-folder-redesign.patch.gz.b64"
TEMP_PATCH="$(mktemp)"
trap 'rm -f "$TEMP_PATCH"' EXIT

[[ -s "$PATCH_B64" ]] || { echo "Missing Home folder-card patch: $PATCH_B64" >&2; exit 1; }

bash "$REPO_DIR/scripts/prepare-0.6.22.sh" "$PROJECT_DIR"
base64 --decode "$PATCH_B64" | gzip --decompress > "$TEMP_PATCH"
(cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_PATCH")

GRADLE_FILE="$PROJECT_DIR/app/build.gradle.kts"
MAIN_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MainActivity.java"
CARD_LAYOUT="$PROJECT_DIR/app/src/main/res/layout/item_archive_memory_card.xml"

grep -q 'applicationId = "com.omnimind.app"' "$GRADLE_FILE"
grep -q 'versionCode = 29' "$GRADLE_FILE"
grep -q 'versionName = "0.6.23"' "$GRADLE_FILE"
grep -Fq 'Your mind, organized.' "$MAIN_FILE"
grep -Fq 'private GradientDrawable folderTabBackground(String category)' "$MAIN_FILE"
grep -Fq 'Browse folders' "$MAIN_FILE"
grep -Fq 'R.id.memory_category' "$MAIN_FILE"
grep -Fq 'android:id="@+id/memory_folder_body"' "$CARD_LAYOUT"
grep -Fq 'android:id="@+id/memory_category"' "$CARD_LAYOUT"
test -s "$PROJECT_DIR/app/src/main/res/drawable/archive_memory_folder_body.xml"
test -s "$PROJECT_DIR/app/src/main/res/drawable/archive_memory_folder_tab.xml"
test -s "$PROJECT_DIR/app/src/main/res/drawable/archive_memory_folder_dot.xml"

echo "Prepared OmniMind 0.6.23: folder-shaped memory cards and a cleaner Home layout."
