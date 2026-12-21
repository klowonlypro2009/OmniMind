#!/usr/bin/env bash
set -euo pipefail
PROJECT_DIR="${1:?Usage: prepare-0.6.28.sh <extracted-project-dir>}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PATCH_B64="$REPO_DIR/patches/0.6.28/obsidian-telemetry.patch.gz.b64"
TEMP_PATCH="$(mktemp)"
trap 'rm -f "$TEMP_PATCH"' EXIT
[[ -s "$PATCH_B64" ]] || { echo "Missing Obsidian Telemetry patch: $PATCH_B64" >&2; exit 1; }
bash "$REPO_DIR/scripts/prepare-0.6.27.sh" "$PROJECT_DIR"
base64 --decode "$PATCH_B64" | gzip --decompress > "$TEMP_PATCH"
(cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_PATCH")
REFINEMENT_B64="$REPO_DIR/patches/0.6.28/obsidian-telemetry-refinements.patch.gz.b64"
if [[ -s "$REFINEMENT_B64" ]]; then
  base64 --decode "$REFINEMENT_B64" | gzip --decompress > "$TEMP_PATCH"
  (cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_PATCH")
fi
LIBRARY_B64="$REPO_DIR/patches/0.6.28/obsidian-library-home-refinements.patch.gz.b64"
if [[ -s "$LIBRARY_B64" ]]; then
  base64 --decode "$LIBRARY_B64" | gzip --decompress > "$TEMP_PATCH"
  (cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_PATCH")
fi
MOTION_B64="$REPO_DIR/patches/0.6.28/obsidian-motion.patch.gz.b64"
if [[ -s "$MOTION_B64" ]]; then
  base64 --decode "$MOTION_B64" | gzip --decompress > "$TEMP_PATCH"
  (cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_PATCH")
fi
SURFACES_B64="$REPO_DIR/patches/0.6.28/obsidian-surfaces.patch.gz.b64"
if [[ -s "$SURFACES_B64" ]]; then
  base64 --decode "$SURFACES_B64" | gzip --decompress > "$TEMP_PATCH"
  (cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_PATCH")
fi
READER_B64="$REPO_DIR/patches/0.6.28/obsidian-reader.patch.gz.b64"
if [[ -s "$READER_B64" ]]; then
  base64 --decode "$READER_B64" | gzip --decompress > "$TEMP_PATCH"
  (cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_PATCH")
fi
UPDATE_B64="$REPO_DIR/patches/0.6.28/obsidian-update-scanner.patch.gz.b64"
if [[ -s "$UPDATE_B64" ]]; then
  base64 --decode "$UPDATE_B64" | gzip --decompress > "$TEMP_PATCH"
  (cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_PATCH")
fi
AI_B64="$REPO_DIR/patches/0.6.28/obsidian-ai-readiness.patch.gz.b64"
if [[ -s "$AI_B64" ]]; then
  base64 --decode "$AI_B64" | gzip --decompress > "$TEMP_PATCH"
  (cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_PATCH")
fi
DOCK_B64="$REPO_DIR/patches/0.6.28/obsidian-dock-beacon.patch.gz.b64"
if [[ -s "$DOCK_B64" ]]; then
  base64 --decode "$DOCK_B64" | gzip --decompress > "$TEMP_PATCH"
  (cd "$PROJECT_DIR" && patch --batch --forward --fuzz=0 -p1 -i "$TEMP_PATCH")
fi
GRADLE_FILE="$PROJECT_DIR/app/build.gradle.kts"
MAIN_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MainActivity.java"
DB_FILE="$PROJECT_DIR/app/src/main/java/com/omnimind/app/MemoryDatabase.java"
grep -Fq 'applicationId = "com.omnimind.app"' "$GRADLE_FILE"
grep -Fq 'versionCode = 34' "$GRADLE_FILE"
grep -Fq 'versionName = "0.6.28"' "$GRADLE_FILE"
grep -Fq 'private static final int DATABASE_VERSION = 5;' "$DB_FILE"
grep -Fq 'HomePreviewPolicy.shouldHide' "$MAIN_FILE"
grep -Fq 'generateMemoryWithModelStreaming' "$MAIN_FILE"
grep -Fq 'confirmCreateBackup' "$MAIN_FILE"
grep -Fq 'ChamferCardDrawable' "$MAIN_FILE"
grep -Fq 'neuralPulseView.setThinking(true)' "$MAIN_FILE"
grep -Fq 'StorageBreakdownView' "$MAIN_FILE"
grep -Fq 'new TelemetryGaugeView(this)' "$MAIN_FILE"
grep -Fq 'Math.min(3, recent.size())' "$MAIN_FILE"
grep -Fq 'attachDockScrollBehavior(homeScroll)' "$MAIN_FILE"
grep -Fq 'dockBeacon.animate().translationX(targetX)' "$MAIN_FILE"
grep -Fq 'AutoTransition accordion' "$MAIN_FILE"
grep -Fq 'new ChamferCardDrawable(PANEL, LINE, dp(14), dp(1))' "$MAIN_FILE"
grep -Fq 'CREATED //' "$MAIN_FILE"
grep -Fq 'new UpdateScannerView(this)' "$MAIN_FILE"
grep -Fq 'new NeuralPulseView(this)' "$MAIN_FILE"
grep -Fq 'label.toUpperCase(Locale.ROOT)' "$MAIN_FILE"
echo "Prepared OmniMind 0.6.28: Obsidian Telemetry native View layer; SQLite v5 and existing engines preserved."
