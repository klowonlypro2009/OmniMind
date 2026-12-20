#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${1:?Usage: prepare-0.6.27.sh <extracted-project-dir>}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PATCH_B64="$REPO_DIR/patches/0.6.27/full-ui-renovation.patch.gz.b64"
TEMP_PATCH="$(mktemp)"
trap 'rm -f "$TEMP_PATCH"' EXIT

[[ -s "$PATCH_B64" ]] || { echo "Missing full UI renovation patch: $PATCH_B64" >&2; exit 1; }

# Start from the already-validated calm Home and complete knowledge workspace.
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

# Main interaction surfaces must all use the common sheet and selection patterns.
grep -Fq 'import com.google.android.material.bottomsheet.BottomSheetDialog;' "$MAIN_FILE"
grep -Fq 'private void showEditor(@Nullable MemoryDatabase.Memory existing)' "$MAIN_FILE"
grep -Fq 'private void showGoalEditor(@Nullable Long existingId)' "$MAIN_FILE"
grep -Fq 'private void showFolderEditor(@Nullable String existingName)' "$MAIN_FILE"
grep -Fq 'private void showMemoryPreviewDialog(MemoryDatabase.Memory source)' "$MAIN_FILE"
grep -Fq 'private void showLinkMemoryToGoalDialog(long goalId' "$MAIN_FILE"
grep -Fq 'private void linkMemoryToGoalDialog(long memoryId)' "$MAIN_FILE"
grep -Fq 'private void showOmniBottomSheet(' "$MAIN_FILE"
grep -Fq 'private View createFolderGridTile(String category)' "$MAIN_FILE"
grep -Fq 'private void renderAskSources(' "$MAIN_FILE"
grep -Fq 'private LinearLayout settingsGroup(' "$MAIN_FILE"
grep -Fq 'int limit = Math.min(2, recent.size());' "$MAIN_FILE"

# The patch changes only MainActivity and the version fields; dependency catalog and database remain untouched.
grep -Fq 'implementation(libs.android.material)' "$GRADLE_FILE"
[[ "$(grep -c 'DATABASE_VERSION = 5' "$DB_FILE")" -eq 1 ]]

echo "Prepared OmniMind 0.6.27: complete UI renovation, SQLite v5 preserved."
