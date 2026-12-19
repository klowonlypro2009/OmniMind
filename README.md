# OmniMind

OmniMind is a local-first Android personal memory assistant. Memory storage, retrieval, and optional Qwen3-0.6B inference run on-device.

## Import the 0.6.6 source

The repository has its README, changelog, secret-safe `.gitignore`, and Android CI workflow. The Android source package is the remaining import step.

1. Download the sanitized **OmniMind 0.6.6 source ZIP** supplied in the setup conversation.
2. On GitHub, open this repository and choose **Add file → Upload files**.
3. Upload the ZIP file to the repository root with the exact name `OmniMind-0.6.6-source.zip`.
4. Commit the upload to `main`. GitHub Actions will then extract it, run JVM tests, and attempt a debug APK build.

The archive contains the Android project in an `OmniMind/` folder. Its private Code On The Go workspace metadata was excluded. Do not upload local.properties, signing keys, `release.properties`, personal databases, backups, or local model files.

## Build locally

Extract the source ZIP and open the extracted `OmniMind/` directory in Android Studio or Code On The Go. Use JDK 17, allow Gradle sync to finish, then run:

```bash
./gradlew testDebugUnitTest assembleDebug
```

The debug APK produced by CI is a test artifact, not a production update package.

## Local AI model

The optional Qwen3-0.6B LiteRT-LM model is downloaded separately by the app. It is not bundled in this repository or APK. It is approximately 614 MB and is verified by SHA-256 before import.

## Privacy and security

- Do not commit personal memory databases, user backups, local model files, signing keys, `release.properties`, passwords, or API tokens.
- OmniMind memory data is stored locally on the device.
- The repository is public. Do not put private or identifying user data in issues, commits, or test fixtures.
- Backups are not encrypted; keep exported backups private.

## Release and automatic updates

Production APK publishing and the in-app update client require a stable Android release-signing key. Never publish a signing key in this public repository. Configure signing credentials as GitHub Actions secrets before enabling signed release publishing. Android will still ask the user to approve installation through its package installer.

## Current version

- App version: 0.6.6
- Android application ID: `com.omnimind.app`
- Minimum Android SDK: 30
- Compile / target SDK: 36
