# OmniMind

OmniMind is a local-first Android personal memory assistant. Memory storage, retrieval, and optional Qwen3-0.6B inference run on-device.

## Current source snapshot

The initial Android project source for **0.6.6** is stored in [source/OmniMind-0.6.6-source.tar.xz](source/OmniMind-0.6.6-source.tar.xz). Extract it to obtain the Gradle Android project in the `OmniMind/` directory.

This snapshot is an import of the existing 0.6.6 project. The repository is the canonical place for future source changes.

## Build locally

1. Extract `source/OmniMind-0.6.6-source.tar.xz`.
2. Open the extracted `OmniMind/` directory in Android Studio or Code On The Go.
3. Use JDK 17 and allow Gradle sync to finish.
4. Build the debug APK with `./gradlew assembleDebug`.

A GitHub Actions workflow runs JVM tests and assembles a debug APK on pushes and pull requests. The resulting debug APK is a CI artifact, not a production update package.

## Local AI model

The optional Qwen3-0.6B LiteRT-LM model is downloaded separately by the app. It is not bundled in this repository or APK. It is approximately 614 MB and is verified by SHA-256 before import.

## Privacy and security

- Do not commit personal memory databases, user backups, local model files, signing keys, `release.properties`, passwords, or API tokens.
- OmniMind memory data is stored locally on the device.
- The repository is public. Do not put private or identifying user data in issues, commits, or test fixtures.
- Backups are not encrypted; keep exported backups private.

## Release and automatic updates

The source repository and CI checks are initialized first. Production APK publishing and the in-app update client require a stable Android release-signing key. Never publish a signing key in this public repository. Configure signing credentials as GitHub Actions secrets before enabling signed release publishing.

## Current version

- App version: 0.6.6
- Android application ID: `com.omnimind.app`
- Minimum Android SDK: 30
- Compile / target SDK: 36
