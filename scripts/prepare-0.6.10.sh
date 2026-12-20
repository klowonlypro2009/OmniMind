#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${1:?Usage: prepare-0.6.10.sh <extracted-project-dir>}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
RUNTIME_TARGET="$PROJECT_DIR/app/src/main/java/com/omnimind/app/OnDeviceAiRuntime.kt"
GRADLE_FILE="$PROJECT_DIR/app/build.gradle.kts"
PROGUARD_FILE="$PROJECT_DIR/app/proguard-rules.pro"
README_FILE="$PROJECT_DIR/README.md"
CHANGELOG_FILE="$PROJECT_DIR/CHANGELOG.md"
JNI_KEEP_RULE='-keep class com.google.ai.edge.litertlm.** { *; }'

[[ -f "$RUNTIME_TARGET" ]] || { echo "Missing runtime source: $RUNTIME_TARGET" >&2; exit 1; }
[[ -f "$GRADLE_FILE" ]] || { echo "Missing Gradle file: $GRADLE_FILE" >&2; exit 1; }
[[ -f "$PROGUARD_FILE" ]] || { echo "Missing ProGuard rules file: $PROGUARD_FILE" >&2; exit 1; }
[[ -f "$README_FILE" ]] || { echo "Missing README: $README_FILE" >&2; exit 1; }
[[ -f "$CHANGELOG_FILE" ]] || { echo "Missing changelog: $CHANGELOG_FILE" >&2; exit 1; }

# Start from the reviewed 0.6.8 archive and apply the already-tested CPU-only
# 0.6.9 changes before layering the JNI/R8 compatibility fix.
grep -q 'versionCode = 14' "$GRADLE_FILE" || { echo "Expected source versionCode 14" >&2; exit 1; }
grep -q 'versionName = "0.6.8"' "$GRADLE_FILE" || { echo "Expected source versionName 0.6.8" >&2; exit 1; }
(cd "$PROJECT_DIR" && patch --forward -p1 -i "$REPO_DIR/patches/0.6.9/cpu-only-inference.patch")

grep -q 'versionCode = 15' "$GRADLE_FILE"
grep -q 'versionName = "0.6.9"' "$GRADLE_FILE"

# Fail closed if the release build no longer consumes this rules file.
grep -q 'isMinifyEnabled = true' "$GRADLE_FILE" || {
  echo "Expected release R8 minification to remain enabled" >&2
  exit 1
}
grep -q '"proguard-rules.pro"' "$GRADLE_FILE" || {
  echo "Release build is not configured to consume app/proguard-rules.pro" >&2
  exit 1
}

if ! grep -Fqx -- "$JNI_KEEP_RULE" "$PROGUARD_FILE"; then
  cat >> "$PROGUARD_FILE" <<'RULES'

# LiteRT-LM resolves these SDK classes and callback members by name through JNI.
# R8 cannot see those native lookups, so keep the whole package from renaming/removal.
-keep class com.google.ai.edge.litertlm.** { *; }
RULES
fi

# Bump the installable app version for an in-place update; do not alter the
# package ID, local databases, model files, or signing configuration.
sed -i 's/versionCode = 15/versionCode = 16/' "$GRADLE_FILE"
sed -i 's/versionName = "0.6.9"/versionName = "0.6.10"/' "$GRADLE_FILE"
sed -i "1s/OmniMind 0.6.9/OmniMind 0.6.10/; s/What.s new in 0.6.9/What's new in 0.6.10/" "$README_FILE"

CHANGELOG_TMP="$CHANGELOG_FILE.tmp"
{
  head -n 1 "$CHANGELOG_FILE"
  printf '\n## 0.6.10 — LiteRT-LM JNI/R8 compatibility fix\n\n'
  printf '%s\n' \
    '- Keep LiteRT-LM JNI classes and members from R8 renaming or removal, preventing the native callback lookup failure that caused SIGABRT during generation.' \
    '- Retain CPU-only inference from 0.6.9; no model, memory database, package ID, or signing-key changes.' \
    '- Preserve streaming answers and the existing local model and memory storage.'
  tail -n +2 "$CHANGELOG_FILE"
} > "$CHANGELOG_TMP"
mv "$CHANGELOG_TMP" "$CHANGELOG_FILE"

# Add the fix to the release README.
sed -i '/## What.s new in 0.6.10/a\\n- Keeps LiteRT-LM JNI classes and callback methods from R8 shrinking/obfuscation.\n- Retains CPU-only on-device inference.' "$README_FILE"

grep -q 'versionCode = 16' "$GRADLE_FILE"
grep -q 'versionName = "0.6.10"' "$GRADLE_FILE"
grep -Fq -- "$JNI_KEEP_RULE" "$PROGUARD_FILE"
if grep -q 'Backend.GPU()' "$RUNTIME_TARGET"; then
  echo "GPU backend is still present in the prepared runtime" >&2
  exit 1
fi

echo "Prepared OmniMind 0.6.10 (versionCode 16) with the LiteRT-LM JNI/R8 keep rule and CPU-only inference."
