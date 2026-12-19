# OmniMind

OmniMind is a local-first Android personal memory assistant. Memory storage and recall remain on-device. Optional Qwen3-0.6B inference runs locally after the model is imported.

## Current source

The current Android project source is **OmniMind 0.6.8**. Upload `OmniMind-0.6.8-source.zip` to the repository root. The ZIP contains the Gradle project under `OmniMind/`.

## Build locally

1. Extract the source ZIP and open the `OmniMind/` folder in Android Studio or Code On The Go.
2. Use JDK 17 and allow Gradle sync to complete.
3. Run `./gradlew testDebugUnitTest assembleDebug`.

The debug APK is a test artifact, not a production update package.

## Local AI improvements in 0.6.8

- Warms an installed model in the background after the home screen appears.
- Tries GPU inference first and falls back to CPU when needed.
- Streams general answers as they are generated.
- Keeps a short four-turn context for follow-up questions.
- Records load time, first-token latency, generation time, and active backend in local diagnostic logs.

## Automatic updates

- The app checks the public GitHub Releases feed on startup and offers a manual check in the top-right menu.
- Updates are downloaded using Android DownloadManager.
- Before opening Android's package installer, OmniMind verifies the APK against the SHA-256 value in the release notes.
- Android still requires user approval to install the downloaded package.
- The updater does not read, upload, replace, or migrate the private SQLite memories database.

## CI and production releases

- Pushes to `main` that change `OmniMind-0.6.8-source.zip` run unit tests and assemble a debug APK.
- Pushing a matching version tag such as `v0.6.8` runs the signed release job and publishes a GitHub Release.
- The release workflow requires Actions secrets named `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, and `ANDROID_KEY_PASSWORD`.
- **The keystore must be the exact same signing key that signed the currently installed OmniMind app.** Android rejects an update signed by a different certificate. Do not generate a replacement key for an in-place update.
- Keep the keystore private and maintain a secure offline backup. Never commit it to this public repository.

Each release body must contain `Version-Code: <integer>` and `SHA-256: <64 hex characters>`. The release workflow writes these lines automatically; the in-app updater refuses to install a release without both.

## Release process

1. Update `versionCode` and `versionName` in `app/build.gradle.kts`.
2. Update `CHANGELOG.md`.
3. Run tests and review the GitHub Actions debug build.
4. Push a tag matching the Gradle version (for example, `v0.6.8`).
5. GitHub Actions signs and publishes the APK.
6. Installed OmniMind clients discover the update on their next startup or manual update check.

## Privacy and security

- Personal memories are stored locally in the app's private SQLite database.
- Do not commit local databases, backups, local model files, signing material, passwords, or API tokens.
- The repository is public. Do not put private user data into issues, commits, or test fixtures.
- OmniMind backup exports are not encrypted; keep them private.
