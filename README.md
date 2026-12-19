# OmniMind

OmniMind is a local-first Android personal memory assistant. Memory storage, retrieval, and optional Qwen3-0.6B inference run on-device.

## Import the 0.6.6 source

The repository has been initialized with project documentation and CI configuration. The Android project source still needs to be imported from the [OmniMind 0.6.6 source package](https://github.com/klowonlypro2009/OmniMind).

1. Download the sanitized OmniMind 0.6.6 project ZIP supplied with the setup instructions.
2. Extract it. It contains an `OmniMind/` folder.
3. Open that folder and select its contents, including hidden files such as `.gitignore` and the `gradle/` folder.
4. Upload those contents to the **repository root** (the same level as this README). Do not upload the enclosing `OmniMind/` folder itself.
5. Do not upload `.cg/`, local.properties, signing keys, `release.properties`, personal databases, backups, or local model files.

After the project files are in the repository root, GitHub Actions will run the JVM tests and build a debug APK.

## Build locally

Use JDK 17, open the repository root as an Android project, allow Gradle sync to finish, then run:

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
