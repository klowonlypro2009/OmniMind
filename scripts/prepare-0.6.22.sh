#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${1:?Usage: prepare-0.6.22.sh <extracted-project-dir>}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PATCH_B64="$REPO_DIR/patches/0.6.22/folder-library.patch.gz.b64"
TEMP_PATCH="$(mktemp)"
trap 'rm -f "$TEMP_PATCH"' EXIT

[[ -s "$PATCH_B64" ]] || { echo "Missing folder-library patch: $PATCH_B64" >&2; exit 1; }

bash "$REPO_DIR/scripts/prepare-0.6.21.sh" "$PROJECT_DIR"
base64 --decode "$PATCH_B64" | gzip --decompress > "$TEMP_PATCH"
(cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_PATCH")
FIX_PATCH="$REPO_DIR/patches/0.6.22/layout-fix.patch"
[[ -s "$FIX_PATCH" ]] || { echo "Missing layout fix: $FIX_PATCH" >&2; exit 1; }
(cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$FIX_PATCH")

GRADLE_FILE="$PROJECT_DIR/app/build.gradle.kts"
DATABASE_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MemoryDatabase.java"
MAIN_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MainActivity.java"
CARD_LAYOUT="$PROJECT_DIR/app/src/main/res/layout/item_archive_memory_card.xml"

grep -q 'applicationId = "com.omnimind.app"' "$GRADLE_FILE"
grep -q 'versionCode = 28' "$GRADLE_FILE"
grep -q 'versionName = "0.6.22"' "$GRADLE_FILE"
grep -Fq 'private static final int DATABASE_VERSION = 4;' "$DATABASE_FILE"
grep -Fq 'public boolean createFolder(' "$DATABASE_FILE"
grep -Fq 'public boolean renameFolder(' "$DATABASE_FILE"
grep -Fq 'public int deleteFolder(' "$DATABASE_FILE"
grep -Fq 'public int moveMemories(' "$DATABASE_FILE"
grep -Fq 'public int setMemoriesPinned(' "$DATABASE_FILE"
grep -Fq 'private void showMemorySortMenu()' "$MAIN_FILE"
grep -Fq 'private void showFolderEditor(@Nullable String existingName)' "$MAIN_FILE"
grep -Fq 'private void showMoveSelectedDialog()' "$MAIN_FILE"
grep -Fq 'private void confirmDeleteSelected()' "$MAIN_FILE"
grep -Fq 'R.id.memory_selected' "$MAIN_FILE"
grep -Fq 'android:id="@+id/memory_file_icon"' "$CARD_LAYOUT"
test "$(sed -n '/@+id\/memory_selected/,/\/TextView/p' "$CARD_LAYOUT" | grep -c 'android:background=')" -eq 1

echo "Prepared OmniMind 0.6.22: persistent folders, document-style cards, sort, selection, move/pin/delete, and reader timestamps."
