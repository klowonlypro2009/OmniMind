#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="\${1:?Usage: prepare-0.6.16.sh <extracted-project-dir>}"
SCRIPT_DIR="$(cd "$(dirname "\${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PATCH_B64="$REPO_DIR/patches/0.6.16/home-storage-updater.patch.gz.b64"
TEMP_PATCH="$(mktemp)"
trap 'rm -f "$TEMP_PATCH"' EXIT

[[ -f "$PATCH_B64" ]] || { echo "Missing 0.6.16 patch payload." >&2; exit 1; }
bash "$REPO_DIR/scripts/prepare-0.6.15.sh" "$PROJECT_DIR"

base64 --decode "$PATCH_B64" | gzip --decompress > "$TEMP_PATCH"
(cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_PATCH")

GRADLE_FILE="$PROJECT_DIR/app/build.gradle.kts"
DATABASE_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MemoryDatabase.java"
MAIN_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MainActivity.java"
UPDATE_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/AppUpdateManager.java"
MANIFEST_FILE="$PROJECT_DIR/app/src/main/AndroidManifest.xml"

grep -q 'versionCode = 22' "$GRADLE_FILE"
grep -q 'versionName = "0.6.16"' "$GRADLE_FILE"
grep -Fq 'private static final int DATABASE_VERSION = 3;' "$DATABASE_FILE"
grep -Fq 'getDatabasePath("omnimind.db")' "$MAIN_FILE"
grep -Fq 'buildSettingsPage' "$MAIN_FILE"
grep -Fq 'checkForUpdates(false)' "$MAIN_FILE"
grep -Fq 'NETWORK_WIFI' "$UPDATE_FILE"
grep -Fq 'ACCESS_NETWORK_STATE' "$MANIFEST_FILE"
grep -Fq 'PackageInstaller' "$MAIN_FILE"

echo "Prepared OmniMind 0.6.16 with redesigned Home, Settings, visible SQLite storage, and automatic update flow."
