# OmniMind

OmniMind is a local-first Android personal memory assistant. Memories remain in the app's private SQLite database, and the optional Qwen3-0.6B model runs on-device after it is imported.

## Current source

The repository keeps `OmniMind-0.6.8-source.zip` as the reviewed base project. The 0.6.12 build replays the reviewed 0.6.11 changes and then applies the conversational-memory response fix through `scripts/prepare-0.6.12.sh`. GitHub Actions builds a signed APK and the exact prepared source ZIP.

## Personal-memory and AI improvements in 0.6.12

- Routes matched personal-memory questions, including “my last memory”, through the local AI model instead of returning a prebuilt retrieval template whenever a model is installed.
- Streams memory-grounded answers while the model generates them, so the response appears progressively.
- Uses a fresh isolated conversation for each memory answer. Personal memory evidence is not mixed into the rolling general Q&A conversation.
- Strengthens response instructions so OmniMind interprets the question and answers in natural language while remaining grounded in retrieved evidence.
- Retains the 0.6.11 device-aware CPU threading, improved word-form matching, and expanded memory retrieval.

These changes do not alter the SQLite schema or database version, application ID, model files, or signing key. Existing saved memories are preserved.

## Local AI stability fixes

- Keeps LiteRT-LM JNI classes and callback members from R8 renaming/removal in minified release builds.
- Retains CPU-only inference to avoid relying on Kotlin exception fallback for native GPU crashes.
- Keeps streaming general answers, short follow-up context, on-device inference, and diagnostic timing logs.

## Build locally

1. Extract `OmniMind-0.6.8-source.zip`.
2. From a clone of this repository, run `bash scripts/prepare-0.6.12.sh <path-to-extracted-OmniMind>`.
3. Open the prepared `OmniMind/` folder in Android Studio or Code On The Go, use JDK 17, and allow Gradle sync to complete.
4. Run `./gradlew testDebugUnitTest assembleDebug`.

## Automatic updates

- The app checks the public GitHub Releases feed on startup and offers a manual check in the top-right menu.
- Updates are downloaded using Android DownloadManager.
- Before opening Android's package installer, OmniMind verifies the APK against the SHA-256 value in the release notes.
- Android still requires user approval to install the downloaded package.
- The updater does not read, upload, replace, or migrate the private SQLite memories database.

## CI and production releases

- Pushes to `main` run unit tests and build debug plus minified release APKs.
- The signed release job runs on a matching version tag (such as `v0.6.12`) or a manual workflow dispatch.
- The release workflow requires Actions secrets named `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, and `ANDROID_KEY_PASSWORD`.
- **The keystore must be the exact same signing key that signed the currently installed OmniMind app.** Android rejects an update signed by a different certificate. Do not generate a replacement key for an in-place update.
- Keep the keystore private. Never commit it to this public repository.

Each release body must contain `Version-Code: <integer>` and `SHA-256: <64 hex characters>`. The release workflow writes these lines automatically; the in-app updater refuses releases without both.

## Privacy and security

- Personal memories stay in the app's private SQLite database.
- Do not commit local databases, backups, model files, signing material, passwords, or API tokens.
- The repository is public; do not put private user data into issues, commits, or test fixtures.
- OmniMind backup exports are not encrypted; keep them private.
