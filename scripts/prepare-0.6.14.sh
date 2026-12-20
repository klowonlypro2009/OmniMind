#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${1:?Usage: prepare-0.6.14.sh <extracted-project-dir>}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

bash "$REPO_DIR/scripts/prepare-0.6.13.sh" "$PROJECT_DIR"

mkdir -p "$PROJECT_DIR/app/src/main/java/com/omnimind/app"
mkdir -p "$PROJECT_DIR/app/src/test/java/com/omnimind/app"
cp "$REPO_DIR/patches/0.6.14/AutoMemoryCaptureEngine.java" \
  "$PROJECT_DIR/app/src/main/java/com/omnimind/app/AutoMemoryCaptureEngine.java"
cp "$REPO_DIR/patches/0.6.14/AutoMemoryCaptureEngineTest.java" \
  "$PROJECT_DIR/app/src/test/java/com/omnimind/app/AutoMemoryCaptureEngineTest.java"

python3 - "$PROJECT_DIR" <<'PY'
from pathlib import Path
import sys

root = Path(sys.argv[1])

def replace_once(path, old, new):
    value = path.read_text(encoding="utf-8")
    count = value.count(old)
    if count != 1:
        raise SystemExit(f"Expected exactly one patch anchor in {path}; found {count}")
    path.write_text(value.replace(old, new, 1), encoding="utf-8")

database = root / "app/src/main/java/com/omnimind/app/MemoryDatabase.java"
replace_once(database,
'''    /**
     * Returns the standard categories plus any non-empty categories already present in''',
'''    /**
     * Stores a high-confidence automatic memory without creating repeated copies.
     * Exact or contained duplicates reuse the existing row. A longer restatement
     * that contains the earlier sentence updates that row while preserving its pin.
     */
    public long saveAutomaticMemory(AutoMemoryCaptureEngine.Candidate candidate) {
        if (candidate == null || candidate.content == null || candidate.content.trim().isEmpty()) return -1L;
        String incoming = AutoMemoryCaptureEngine.normalizeForComparison(candidate.content);
        List<Memory> existing = getMemories("", candidate.category);
        for (Memory memory : existing) {
            String saved = AutoMemoryCaptureEngine.normalizeForComparison(memory.content);
            if (saved.isEmpty()) continue;
            if (incoming.equals(saved) || saved.contains(incoming)) {
                return memory.id;
            }
            if (incoming.contains(saved) && incoming.length() > saved.length() + 12) {
                save(memory.id, candidate.title, candidate.content, candidate.category,
                        memory.tags == null || memory.tags.trim().isEmpty()
                                ? candidate.tags : memory.tags,
                        memory.pinned);
                return memory.id;
            }
        }
        return save(0L, candidate.title, candidate.content, candidate.category,
                candidate.tags, false);
    }

    /**
     * Returns the standard categories plus any non-empty categories already present in''')

main = root / "app/src/main/java/com/omnimind/app/MainActivity.java"
replace_once(main,
'''        searchLayout.setError(null);
        int requestId = ++askRequestSequence;''',
'''        searchLayout.setError(null);
        captureAutomaticMemory(question);
        int requestId = ++askRequestSequence;''')

replace_once(main,
'''    private void answerGeneralQuestion(String question, int requestId) {''',
'''    /**
     * Captures only explicit, durable first-person statements. Extraction and
     * SQLite writes stay on-device and off the main thread.
     */
    private void captureAutomaticMemory(String userText) {
        final AutoMemoryCaptureEngine.Candidate candidate =
                AutoMemoryCaptureEngine.extract(userText);
        if (candidate == null || database == null) return;
        try {
            memoryListExecutor.execute(() -> {
                try {
                    database.saveAutomaticMemory(candidate);
                    mainHandler.post(() -> {
                        if (!isFinishing() && !isDestroyed()) renderMemories();
                    });
                } catch (Exception error) {
                    Log.w("OmniMindMemory", "Automatic memory capture was skipped.", error);
                }
            });
        } catch (RuntimeException rejected) {
            Log.w("OmniMindMemory", "Automatic memory worker is unavailable.", rejected);
        }
    }

    private void answerGeneralQuestion(String question, int requestId) {''')

gradle = root / "app/build.gradle.kts"
value = gradle.read_text(encoding="utf-8")
if 'versionCode = 19' not in value or 'versionName = "0.6.13"' not in value:
    raise SystemExit("Unexpected version anchor; refusing to change the app version.")
value = value.replace('versionCode = 19', 'versionCode = 20', 1)
value = value.replace('versionName = "0.6.13"', 'versionName = "0.6.14"', 1)
gradle.write_text(value, encoding="utf-8")

if "saveAutomaticMemory" not in database.read_text(encoding="utf-8"):
    raise SystemExit("Automatic memory database method was not installed.")
if "captureAutomaticMemory(question)" not in main.read_text(encoding="utf-8"):
    raise SystemExit("Automatic memory capture was not connected to the input.")
print("Prepared OmniMind 0.6.14 with conservative offline automatic memory capture.")
PY
