#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${1:?Usage: prepare-0.6.20.sh <extracted-project-dir>}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PATCH_DIR="$REPO_DIR/patches/0.6.20"
FIX_PATCH_B64="$PATCH_DIR/archive-compile-fix.patch.gz.b64"
TEMP_PATCH="$(mktemp)"
TEMP_FIX_PATCH="$(mktemp)"
trap 'rm -f "$TEMP_PATCH" "$TEMP_FIX_PATCH"' EXIT

PARTS=( "$PATCH_DIR"/archive-redesign-*.b64 )
[[ "${#PARTS[@]}" -eq 9 ]] || { echo "Expected 9 archive-redesign patch segments, found ${#PARTS[@]}." >&2; exit 1; }
[[ -s "$FIX_PATCH_B64" ]] || { echo "Missing archive editor compile-fix patch." >&2; exit 1; }
for part in "${PARTS[@]}"; do
  [[ -s "$part" ]] || { echo "Missing or empty patch segment: $part" >&2; exit 1; }
done

bash "$REPO_DIR/scripts/prepare-0.6.19.sh" "$PROJECT_DIR"

cat "${PARTS[@]}" | base64 --decode | xz --decompress > "$TEMP_PATCH"
(cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_PATCH")

base64 --decode "$FIX_PATCH_B64" | gzip --decompress > "$TEMP_FIX_PATCH"
(cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_FIX_PATCH")

GRADLE_FILE="$PROJECT_DIR/app/build.gradle.kts"
DATABASE_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MemoryDatabase.java"
MAIN_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MainActivity.java"
NAV_LAYOUT="$PROJECT_DIR/app/src/main/res/layout/archive_navigation_tab.xml"
MEMORY_LAYOUT="$PROJECT_DIR/app/src/main/res/layout/item_archive_memory_card.xml"

grep -q 'applicationId = "com.omnimind.app"' "$GRADLE_FILE"
grep -q 'versionCode = 26' "$GRADLE_FILE"
grep -q 'versionName = "0.6.20"' "$GRADLE_FILE"
grep -Fq 'private static final int DATABASE_VERSION = 3;' "$DATABASE_FILE"
grep -Fq 'bounds.setReparent(true)' "$MAIN_FILE"
grep -Fq 'setDuration(400L)' "$MAIN_FILE"
grep -Fq 'ValueAnimator.areAnimatorsEnabled()' "$MAIN_FILE"
grep -Fq 'populateMemoryDetailCard' "$MAIN_FILE"
grep -Fq 'java.util.Collections.addAll(categoryOptions, MemoryDatabase.CATEGORIES)' "$MAIN_FILE"
grep -Fq '@color/omni_paper_ink' "$MEMORY_LAYOUT"
grep -Fq 'setCardBackgroundColor(PAPER)' "$MAIN_FILE"
grep -Fq '<color name="omni_paper">#E8E0D1</color>' "$PROJECT_DIR/app/src/main/res/values/colors.xml"
grep -Fq '<color name="my_light_primary">#B09769</color>' "$PROJECT_DIR/app/src/main/res/values/colors.xml"
grep -Fq 'singleLine="true"' "$NAV_LAYOUT"

echo "Prepared OmniMind 0.6.20: Memory Archive design, editable memory morph, reduced-motion support, and preserved SQLite v3."
