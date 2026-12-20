#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${1:?Usage: prepare-0.6.25.sh <extracted-project-dir>}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PATCH_DIR="$REPO_DIR/patches/0.6.25"
TEMP_B64="$(mktemp)"
TEMP_PATCH="$(mktemp)"
trap 'rm -f "$TEMP_B64" "$TEMP_PATCH"' EXIT

shopt -s nullglob
PARTS=("$PATCH_DIR"/workspace-*.b64)
[[ "${#PARTS[@]}" -eq 11 ]] || { echo "Expected 11 workspace patch parts, found ${#PARTS[@]}" >&2; exit 1; }
for PART in "${PARTS[@]}"; do cat "$PART" >> "$TEMP_B64"; done
[[ "$(wc -c < "$TEMP_B64" | tr -d '[:space:]')" -eq 28192 ]] || { echo "Workspace patch archive length mismatch" >&2; exit 1; }

bash "$REPO_DIR/scripts/prepare-0.6.24.sh" "$PROJECT_DIR"
base64 --decode "$TEMP_B64" | gzip --decompress > "$TEMP_PATCH"
(cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_PATCH")

GRADLE_FILE="$PROJECT_DIR/app/build.gradle.kts"
MAIN_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MainActivity.java"
DB_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MemoryDatabase.java"

grep -Fq 'applicationId = "com.omnimind.app"' "$GRADLE_FILE"
grep -Fq 'versionCode = 31' "$GRADLE_FILE"
grep -Fq 'versionName = "0.6.25"' "$GRADLE_FILE"
grep -Fq 'private static final int DATABASE_VERSION = 5;' "$DB_FILE"
grep -Fq 'CREATE TABLE IF NOT EXISTS goals' "$DB_FILE"
grep -Fq 'backup.put("goals", goals)' "$DB_FILE"
grep -Fq 'backup.put("folders", folders)' "$DB_FILE"
grep -Fq 'Your mind, organized.' "$MAIN_FILE"
grep -Fq 'Browse folders' "$MAIN_FILE"
grep -Fq 'private void openLibraryOverview(String section)' "$MAIN_FILE"
grep -Fq 'private void renderGoals()' "$MAIN_FILE"
grep -Fq 'private void showGoalDetail(long goalId)' "$MAIN_FILE"
grep -Fq 'HomePreviewPolicy.shouldHide' "$MAIN_FILE"
grep -Fq 'R.layout.item_archive_memory_card_home' "$MAIN_FILE"
test -s "$PROJECT_DIR/app/src/main/res/layout/item_archive_memory_card_home.xml"
test -s "$PROJECT_DIR/app/src/main/java/com/omnimind/app/GoalProgress.java"
test -s "$PROJECT_DIR/app/src/main/java/com/omnimind/app/HomePreviewPolicy.java"
test -s "$PROJECT_DIR/app/src/test/java/com/omnimind/app/GoalProgressTest.java"
test -s "$PROJECT_DIR/app/src/test/java/com/omnimind/app/HomePreviewPolicyTest.java"

echo "Prepared OmniMind 0.6.25: Home, Library, goals, privacy-aware previews, and database version 5."
