# OmniMind

OmniMind is a local-first Android personal memory assistant. Memory storage and recall remain on-device. Optional Qwen3-0.6B inference runs locally after the model is imported.

## Current source

The repository keeps `OmniMind-0.6.8-source.zip` as the reviewed base project. The 0.6.10 release applies the CPU-only inference patch and LiteRT-LM JNI/R8 keep rule through `scripts/prepare-0.6.10.sh`, then emits the exact prepared source ZIP alongside the signed APK.

## Build locally

1. Extract `OmniMind-0.6.8-source.zip`.
2. Run `bash scripts/prepare-0.6.10.sh <path-to-extracted-OmniMind>` from a clone of this repository. This applies the reviewed CPU-only patch, adds the JNI keep rule, and increments the app version to 0.6.10.
3. Open the prepared `OmniMind/` folder in Android Studio or Code On The Go, use JDK 17, and allow Gradle sync to complete.
4. Run `./gradlew testDebugUnitTest assembleDebug`.

The debug APK is a test artifact, not a production update package.

## Local AI stability fix in 0.6.10

- Adds Google's LiteRT-LM JNI keep rule to the app's R8 configuration. This prevents native callback classes and methods from being removed or renamed in minified release builds.
- Retains CPU-only inference from 0.6.9.
- Keeps streaming answers, short follow-up context, on-device inference, and existing model/memory storage.

## Local AI improvements retained from 0.6.8

- Warms an installed model in the background after the home screen appears.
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

- Pushes to `main` run unit tests and assemble a debug APK.
- The signed release job runs on a matching version tag (such as `v0.6.10`) or a manual workflow dispatch.
- The release workflow requires Actions secrets named `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, and `ANDROID_KEY_PASSWORD`.
- **The keystore must be the exact same signing key that signed the currently installed OmniMind app.** Android rejects an update signed by a different certificate. Do not generate a replacement key for an in-place update.
- Keep the keystore private and maintain a secure offline backup. Never commit it to this public repository.

Each release body must contain `Version-Code: <integer>` and `SHA-256: <64 hex characters>`. The release workflow writes these lines automatically; the in-app updater refuses to install a release without both.

## Release process

1. Update `versionCode` and `versionName` in `app/build.gradle.kts`.
2. Update `CHANGELOG.md`.
3. Run tests and review the GitHub Actions debug build.
4. Push a tag matching the Gradle version (for example, `v0.6.10`).
5. GitHub Actions signs and publishes the APK.
6. Installed OmniMind clients discover the update on their next startup or manual update check.

## Privacy and security

- Personal memories are stored locally in the app's private SQLite database.
- Do not commit local databases, backups, local model files, signing material, passwords, or API tokens.
- The repository is public. Do not put private user data into issues, commits, or test fixtures.
- OmniMind backup exports are not encrypted; keep them private.

## In-app updates

OmniMind checks GitHub Releases for a newer stable version when the app opens. You can also open the top-right tools menu and choose **Check for updates**. When an update is available, OmniMind downloads the signed APK, verifies its SHA-256 checksum, and asks Android to install it. Android may ask you to allow OmniMind to install apps; the final installation confirmation is handled by Android. Releases must be published (not saved as drafts) for the in-app checker to discover them.
