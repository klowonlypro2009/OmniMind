#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${1:?Usage: prepare-0.6.24.sh <extracted-project-dir>}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PATCH_B64="$REPO_DIR/patches/0.6.24/home-screen-polish.patch.gz.b64"
TEMP_PATCH="$(mktemp)"
trap 'rm -f "$TEMP_PATCH"' EXIT

[[ -s "$PATCH_B64" ]] || { echo "Missing Home-screen patch: $PATCH_B64" >&2; exit 1; }

bash "$REPO_DIR/scripts/prepare-0.6.23.sh" "$PROJECT_DIR"
base64 --decode "$PATCH_B64" | gzip --decompress > "$TEMP_PATCH"
(cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_PATCH")

GRADLE_FILE="$PROJECT_DIR/app/build.gradle.kts"
MAIN_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MainActivity.java"
RECALL_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/RecallEngine.java"
TEST_FILE="$PROJECT_DIR/app/src/test/java/com/omnimind/app/RecallEngineTest.java"
DB_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MemoryDatabase.java"

grep -q 'applicationId = "com.omnimind.app"' "$GRADLE_FILE"
grep -q 'versionCode = 30' "$GRADLE_FILE"
grep -q 'versionName = "0.6.24"' "$GRADLE_FILE"
grep -q 'DATABASE_VERSION = 4' "$DB_FILE"
grep -Fq 'Your mind, organized.' "$MAIN_FILE"
grep -Fq 'Start with one thought' "$MAIN_FILE"
grep -Fq 'createMemoryCard(recent.get(i), "", true)' "$MAIN_FILE"
grep -Fq 'RecallEngine.displaySnippet(memory.content, query' "$MAIN_FILE"
grep -Fq 'public static String displaySnippet(String content, String query, int maxLength)' "$RECALL_FILE"
grep -Fq 'displaySnippetHidesPunctuationOnlyContent' "$TEST_FILE"
grep -Fq 'displaySnippetNormalizesWhitespaceAndLeadingMarkers' "$TEST_FILE"

echo "Prepared OmniMind 0.6.24: compact Home cards and cleaner memory previews."
