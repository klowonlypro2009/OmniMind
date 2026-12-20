# OmniMind

OmniMind is a local-first Android personal memory assistant. Memories remain in the app's private SQLite database, and the optional Qwen3-0.6B model runs on-device after it is imported.

## Current source

The repository keeps `OmniMind-0.6.8-source.zip` as the reviewed base project. The 0.6.11 build applies a reproducible source patch through `scripts/prepare-0.6.11.sh`, then builds a signed APK and the exact prepared source ZIP.

## Build locally

1. Extract `OmniMind-0.6.8-source.zip`.
2. From a clone of this repository, run `bash scripts/prepare-0.6.11.sh <path-to-extracted-OmniMind>`.
3. Open the prepared `OmniMind/` folder in Android Studio or Code On The Go, use JDK 17, and allow Gradle sync to complete.
4. Run `./gradlew testDebugUnitTest assembleDebug`.

The debug APK is a test artifact, not a production update package.

## Personal-memory and AI improvements in 0.6.11

- Uses up to four LiteRT-LM CPU worker threads, capped to avoid excessive thread creation on mobile devices. GPU inference remains disabled for stability.
- Matches common singular/plural and verb forms such as `goal/goals` and `study/studying`.
- Recognizes broad personal-profile questions such as “What do you know about me?” and builds a recency-ranked summary from saved entries.
- Retrieves up to six relevant memories for topic questions, instead of four, while keeping the model prompt bounded.
- The local recall layer reads all saved memory rows when ranking a topic query. Only the best-matching evidence is placed in the model prompt because the on-device model has a limited context window.
- Profile summaries use a recent sample of up to eight entries and explicitly tell the model not to claim that the sample is the complete memory store.

These changes do not alter the SQLite schema, database version, application ID, local model files, or signing key. Existing saved memories are preserved.

## LiteRT-LM compatibility fix in 0.6.10

- Keeps LiteRT-LM JNI classes and callback members from R8 renaming or removal in minified release builds.
- Retains CPU-only inference to avoid relying on Kotlin exception fallback for native GPU crashes.
- Preserves the existing on-device model and memory storage.

## Earlier local AI features

- Warms an installed model in the background after the home screen appears.
- Streams general answers while tokens are generated.
- Keeps a short four-turn context for follow-up general questions.
- Records model-load time, first-token latency, generation duration, and active backend in local diagnostic logs.

## Automatic updates

- The app checks the public GitHub Releases feed on startup and offers a manual check in the top-right menu.
- Updates are downloaded using Android DownloadManager.
- Before opening Android's package installer, OmniMind verifies the APK against the SHA-256 value in the release notes.
- Android still requires user approval to install the downloaded package.
- The updater does not read, upload, replace, or migrate the private SQLite memories database.

## CI and production releases

- Pushes to `main` run unit tests and assemble debug plus minified release APKs.
- The signed release job runs on a matching version tag (such as `v0.6.11`) or a manual workflow dispatch.
- The release workflow requires Actions secrets named `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, and `ANDROID_KEY_PASSWORD`.
- **The keystore must be the exact same signing key that signed the currently installed OmniMind app.** Android rejects an update signed by a different certificate. Do not generate a replacement key for an in-place update.
- Keep the keystore private and maintain a secure offline backup. Never commit it to this public repository.

Each release body must contain `Version-Code: <integer>` and `SHA-256: <64 hex characters>`. The release workflow writes these lines automatically; the in-app updater refuses to install a release without both.

## Release process

1. Update `versionCode` and `versionName` in `app/build.gradle.kts`.
2. Update `CHANGELOG.md`.
3. Review the GitHub Actions debug build and tests.
4. Dispatch the Android CI workflow with the matching tag or push a matching tag (for this source, `v0.6.11`).
5. GitHub Actions signs and publishes the APK.
6. Installed OmniMind clients discover the update on their next startup or manual update check.

## Privacy and security

- Personal memories are stored locally in the app's private SQLite database.
- Do not commit local databases, backups, local model files, signing material, passwords, or API tokens.
- The repository is public. Do not put private user data into issues, commits, or test fixtures.
- OmniMind backup exports are not encrypted; keep them private.
