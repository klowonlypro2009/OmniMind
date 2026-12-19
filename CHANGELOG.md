# Changelog

## 0.6.7 — In-app update checker

- Automatically checks the public GitHub Releases feed on app startup.
- Adds a manual update check in the top-right menu.
- Shows release notes before downloading.
- Downloads update APKs with Android DownloadManager.
- Verifies the APK SHA-256 before asking Android to install it.
- Handles Android's per-app install permission and recovers if a download completes while OmniMind is closed.
- Leaves the existing memory database and local AI model untouched.

## 0.6.6 — General Q&A and faster responses

- Separates general knowledge questions from personal-memory recall.
- Keeps personal-memory answers grounded in retrieved saved memories.
- Uses concise prompts and a short generation limit for the local model.
- Understands requests for memories saved on the current local day.
- Keeps the optional AI model on-device.
