#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="\${1:?Usage: prepare-0.6.12.sh <extracted-project-dir>}"
SCRIPT_DIR="$(cd "$(dirname "\${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
bash "$REPO_DIR/scripts/prepare-0.6.11.sh" "$PROJECT_DIR"

python3 - "$PROJECT_DIR" <<'PY'
from pathlib import Path
import sys
root = Path(sys.argv[1])

def replace_once(path, old, new):
    text = path.read_text(encoding="utf-8")
    count = text.count(old)
    if count != 1:
        raise SystemExit(f"Expected one patch anchor in {path}; found {count}")
    path.write_text(text.replace(old, new, 1), encoding="utf-8")

main = root / "app/src/main/java/com/omnimind/app/MainActivity.java"
replace_once(main,
"""                    if (!result.hasEvidence || result.recentIntent) {
                        askAnswerText.setText(result.answer);
                        finishAskRequest();
                        return;
                    }""",
"""                    if (!result.hasEvidence) {
                        askAnswerText.setText(result.answer);
                        finishAskRequest();
                        return;
                    }""")

old_call = """                    askMemoryButton.setText("Generating…");
                    askAnswerText.setText("Preparing the local AI answer…");
                    localAiRuntime.generateWithModel(modelFile.getAbsolutePath(), result.contextPacket,
                            new OnDeviceAiRuntime.Callback() {
                                @Override public void onComplete(boolean success, String message) {
                                    if (!isCurrentAskRequest(requestId)) return;
                                    if (success) {
                                        StringBuilder response = new StringBuilder(cleanAssistantText(message));
                                        response.append("\\n\\nFrom your memories:");
                                        for (IntelligenceEngine.Evidence evidence : result.evidence) {
                                            response.append("\\n• ").append(evidence.memory.title);
                                        }
                                        askAnswerText.setText(response.toString());
                                    } else {
                                        askAnswerText.setText(result.answer +
                                                "\\n\\nLocal AI could not run: " + message);
                                    }
                                    finishAskRequest();
                                }
                            });"""
new_call = """                    askMemoryButton.setText("Thinking…");
                    askAnswerText.setText("Thinking about your saved memories…");
                    String memoryPrompt = result.contextPacket +
                            "\\nRESPONSE STYLE: Speak to the user naturally as OmniMind. Interpret the question " +
                            "and answer in your own words. Do not output a fixed retrieval template or merely " +
                            "copy the record fields. Use only the supplied memory evidence.";
                    localAiRuntime.generateMemoryWithModelStreaming(
                            modelFile.getAbsolutePath(), memoryPrompt,
                            new OnDeviceAiRuntime.StreamingCallback() {
                                @Override public void onProgress(String fullTextSoFar) {
                                    if (!isCurrentAskRequest(requestId)) return;
                                    if (fullTextSoFar == null || fullTextSoFar.isEmpty()) {
                                        askAnswerText.setText("Thinking about your saved memories…");
                                    } else {
                                        askAnswerText.setText(cleanAssistantText(fullTextSoFar) + "\\n\\nThinking…");
                                    }
                                }

                                @Override public void onComplete(boolean success, String message) {
                                    if (!isCurrentAskRequest(requestId)) return;
                                    if (success) {
                                        StringBuilder response = new StringBuilder(cleanAssistantText(message));
                                        response.append("\\n\\nBased on these saved memories:");
                                        for (IntelligenceEngine.Evidence evidence : result.evidence) {
                                            response.append("\\n• ").append(evidence.memory.title);
                                        }
                                        askAnswerText.setText(response.toString());
                                    } else {
                                        askAnswerText.setText("I found relevant saved memories, but the AI " +
                                                "couldn't generate a response: " + message);
                                    }
                                    finishAskRequest();
                                }
                            });"""
replace_once(main, old_call, new_call)

runtime = root / "app/src/main/java/com/omnimind/app/OnDeviceAiRuntime.kt"
marker = "    private fun generateGeneralStreaming(prompt: String, callback: StreamingCallback): String {"
memory_stream = r"""    /**
     * Stream a memory-grounded answer in a fresh conversation. Memory content is
     * never appended to the rolling general-Q&A conversation.
     */
    fun generateMemoryWithModelStreaming(
        modelPath: String,
        contextPacket: String,
        callback: StreamingCallback
    ) {
        if (closed.get()) {
            deliverStreamingComplete(callback, false, "The local AI runtime has been closed.")
            return
        }
        try {
            worker.execute {
                val requestStartedAt = SystemClock.elapsedRealtime()
                try {
                    ensureLoaded(modelPath)
                    val prompt = contextPacket.take(MAX_PROMPT_CHARS)
                    val answer = generateMemoryStreaming(prompt, callback)
                    val elapsed = SystemClock.elapsedRealtime() - requestStartedAt
                    Log.i(TAG, "request_total_ms=" + elapsed +
                        ", prompt_chars=" + prompt.length + ", memory_question=true, backend=" + activeBackend)
                    if (answer.isBlank()) throw IllegalStateException("The local model returned an empty answer.")
                    deliverStreamingComplete(callback, true, cleanModelText(answer))
                } catch (error: Exception) {
                    val message = error.message?.takeIf { it.isNotBlank() }
                        ?: "The local AI operation failed."
                    deliverStreamingComplete(callback, false, message)
                }
            }
        } catch (error: Exception) {
            deliverStreamingComplete(callback, false, "The local AI worker is unavailable.")
        }
    }

    private fun generateMemoryStreaming(prompt: String, callback: StreamingCallback): String {
        val activeEngine = engine
            ?: throw IllegalStateException("The local AI model is not loaded.")
        val conversation = activeEngine.createConversation(
            ConversationConfig(systemInstruction = Contents.of(memorySystemInstruction()))
        )
        val output = StringBuilder()
        val latch = CountDownLatch(1)
        val terminal = AtomicBoolean(false)
        val failure = AtomicReference<Throwable?>(null)
        val startedAt = SystemClock.elapsedRealtime()
        val firstTokenAt = AtomicReference<Long?>(null)
        val chunkCount = AtomicInteger(0)

        try {
            conversation.sendMessageAsync(
                Contents.of(prompt),
                object : MessageCallback {
                    override fun onMessage(message: Message) {
                        val chunk = message.toString()
                        if (chunk.isEmpty() || terminal.get()) return
                        val snapshot: String
                        synchronized(output) {
                            output.append(chunk)
                            snapshot = output.toString()
                        }
                        firstTokenAt.compareAndSet(null, SystemClock.elapsedRealtime())
                        chunkCount.incrementAndGet()
                        deliverStreamingProgress(callback, snapshot)
                    }

                    override fun onDone() {
                        if (terminal.compareAndSet(false, true)) latch.countDown()
                    }

                    override fun onError(throwable: Throwable) {
                        failure.set(throwable)
                        if (terminal.compareAndSet(false, true)) latch.countDown()
                    }
                },
                extraContext = mapOf("enable_thinking" to false),
                maxOutputToken = MAX_MEMORY_OUTPUT_TOKENS
            )

            if (!latch.await(STREAM_TIMEOUT_SECONDS, TimeUnit.SECONDS)) {
                terminal.set(true)
                runCatching { conversation.cancelProcess() }
                throw TimeoutException("The local model took too long to finish. Try a shorter memory question.")
            }
            failure.get()?.let { throw IllegalStateException(it.message ?: "Local memory generation failed.", it) }
            val result = synchronized(output) { output.toString() }
            if (result.isBlank()) throw IllegalStateException("The local model returned an empty answer.")
            val firstTokenMs = firstTokenAt.get()?.minus(startedAt) ?: -1L
            val streamMs = SystemClock.elapsedRealtime() - startedAt
            Log.i(TAG, "memory_first_token_ms=" + firstTokenMs + ", memory_stream_ms=" + streamMs +
                ", chunks=" + chunkCount.get() + ", output_chars=" + result.length + ", backend=" + activeBackend)
            return result
        } catch (error: Throwable) {
            if (terminal.compareAndSet(false, true)) {
                runCatching { conversation.cancelProcess() }
            }
            if (error is Exception) throw error
            throw IllegalStateException("Local memory generation failed.", error)
        } finally {
            runCatching { conversation.close() }
        }
    }

"""
const runtimeText = runtime.read_text(encoding="utf-8");
if (runtimeText.count(marker) != 1) throw new Error("Memory streaming insertion point is not unique");
runtime.write_text(runtimeText.replace(marker, memory_stream + marker, 1), encoding="utf-8");

replace_once(runtime,
"""            "Answer directly in one to three short sentences." """.trimEnd(),
"""            "Respond conversationally in your own words, like a helpful personal assistant. " +
            "Interpret the question and synthesize relevant evidence instead of repeating a fixed retrieval template. " +
            "Do not invent personal facts. Keep the answer concise and grounded in the supplied memories." """);
replace_once(runtime,
"""        private const val MAX_OUTPUT_TOKENS = 96""",
"""        private const val MAX_OUTPUT_TOKENS = 96
        private const val MAX_MEMORY_OUTPUT_TOKENS = 128""");

intel = root / "app/src/main/java/com/omnimind/app/IntelligenceEngine.java"
replace_once(intel,
r'.append("Rules: Answer directly in 1-3 short sentences. Use simple language.\n")',
r'.append("Rules: Answer naturally in your own words, directly addressing the user. Do not repeat a fixed retrieval template or simply echo the memory fields. Use simple language.\n")')
PY

GRADLE_FILE="$PROJECT_DIR/app/build.gradle.kts"
sed -i 's/versionCode = 17/versionCode = 18/' "$GRADLE_FILE"
sed -i 's/versionName = "0.6.11"/versionName = "0.6.12"/' "$GRADLE_FILE"

grep -q 'versionCode = 18' "$GRADLE_FILE"
grep -q 'versionName = "0.6.12"' "$GRADLE_FILE"
grep -Fq 'generateMemoryWithModelStreaming' "$PROJECT_DIR/app/src/main/java/com/omnimind/app/MainActivity.java"
grep -Fq 'private fun generateMemoryStreaming' "$PROJECT_DIR/app/src/main/java/com/omnimind/app/OnDeviceAiRuntime.kt"
if grep -Fq 'if (!result.hasEvidence || result.recentIntent)' "$PROJECT_DIR/app/src/main/java/com/omnimind/app/MainActivity.java"; then
  echo "Recent-memory questions are still bypassing AI generation." >&2
  exit 1
fi
grep -Fq 'private static final int DATABASE_VERSION = 3;' "$PROJECT_DIR/app/src/main/java/com/omnimind/app/MemoryDatabase.java"
grep -Fq -- '-keep class com.google.ai.edge.litertlm.** { *; }' "$PROJECT_DIR/app/proguard-rules.pro"
echo "Prepared OmniMind 0.6.12 with conversational, streaming AI responses for all memory questions."
