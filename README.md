# OmniMind

## Current release: 0.6.30 — keyboard-safe chat and smarter memory editing

- Keep the Home composer above the Android keyboard with explicit edge-to-edge IME insets; hide the bottom navigation dock while typing so the input and draft stay visible.
- Make folder editing discoverable with a visible Edit action and long-press menu. Rename folders from chat with `Rename folder "School" to "Learning"`; contained memories stay with the folder.
- Ask OmniMind to read a saved memory and suggest a more descriptive title with `Rename memory "Untitled note" based on its content`. Review and confirm before the title changes; saved content stays unchanged.
- Proofread new memories with the on-device model before saving. Suggest a title and correct only clear spelling, punctuation, capitalization, and grammar issues while preserving facts, names, dates, language, and meaning. Review the corrected version or save the original.
- Add a visible “Check spelling & suggest title” action in the memory editor, plus stronger task-following instructions so the assistant does the requested brainstorming, comparison, planning, study, and writing instead of returning a generic list of capabilities.
- Keeps Java/native Android Views, package ID, signing identity, SQLite v5, backups, folders, goals, local model, and updater. No new dependencies or database migration. Requires the optional local AI model for proofreading and content-based title suggestions.

## Current release: 0.6.29 — AI-first Home and Vault control

- Home becomes a focused AI conversation surface rather than a dashboard. Goals, recent memories, and other utilities stay out of the default screen and remain available through the Library or Tools menu.
- Quick prompts include Recall, Explore, Plan, Study, Reflect, Write, and Ideas. Additional tools provide daily reflection, study coaching, brainstorming, Vault search, and local model management.
- Ask OmniMind to add a memory with `Remember that ...`. Update content with `Change memory Study routine to: ...`, rename with `Rename memory "Study routine" to "Math practice"`, move with `Move memory "Study routine" to folder "Learning"`, or pin/unpin with `Pin memory "Study routine"` / `Unpin memory "Study routine"`.
- Every chat-based Vault change is parsed locally, matched to an exact title where applicable, and shown in a confirmation preview before it is saved. Chat cannot delete memories.
- Library controls are reflowed for narrow phones so headings and button labels stay readable. The Home composer resizes with the keyboard.
- Keeps the Java/native Views architecture, app ID and signing identity, SQLite v5, saved memories, folders, goals, backups, local model, and updater. No new dependencies or database migration.


## Personal knowledge workspace in 0.6.25

- Rework Home into a personal workspace: Ask memories, create a memory, browse folders, see the current active or paused goal, and revisit up to three recent memories.
- Give Home its own compact folder-memory layout; retain the full reader/list card layout in Library. Keep Home previews privacy-aware: hide Personal-folder contents and common private-looking identifiers, contact details, and profile fields.
- Refine Library into two clear sections: Folders and Goals. Folder rows show the name, memory count, and update information on separate lines to prevent clipping.
- Add first-class offline goals with descriptions, reasons, optional target dates, Active/Paused/Completed/Archived states, ordered milestones, progress, next actions, and links to existing memories.
- Show goal focus and progress on Home; search goals by title, description, reason, status, and milestone.
- Include folders, colors/icons, goals, milestones, and goal-memory links in backup/restore. Older v1 backups remain importable; restore merges missing records and does not overwrite local memory rows or existing folder styles.
- Add SQLite version 5 tables with additive migration from version 4. Preserve existing memories, folders, connections, local models, package ID, signing certificate, and update flow. No new dependencies or cloud service.

## Home screen polish in 0.6.24

- Tighten Home spacing and hierarchy so the Ask area, capture actions, and recent memories fit more naturally on a phone screen.
- Make Home's recent-memory folder cards compact while keeping the fuller Library card layout unchanged.
- Clean card previews into readable single-line excerpts; hide punctuation-only or otherwise empty snippets instead of showing stray punctuation.
- Add a useful first-memory empty state with a direct create action.
- Keep the existing SQLite database version 4, memories, folders, connections, package ID, signing certificate, local model files, and updater behavior unchanged. No new dependencies or AI/model changes.

## Folder-shaped memories and Home refresh in 0.6.23

- Turn each saved memory card into a small paper folder: a raised category tab, warm paper body, concise title/preview, and compact saved date. Folder tabs use a restrained set of muted archive colors so categories are easier to scan.
- Apply the folder card treatment consistently in Home and the Library; tapping still opens the existing full-screen memory reader/editor, and long-press selection, pinning, sorting, and bulk actions remain intact.
- Refine Home into a calmer starting point with a clearer message, compact Ask field, a single-line Ask action, and balanced New memory / Browse folders actions.
- Keep the charcoal, antique-brass, and paper palette, existing database version 4, memories, folders, connections, package ID, and release signing identity. No new dependencies or model changes.

## File library experience in 0.6.22

- Give folder rows real colored folder tabs and configurable folder icons, with memory counts and the last-updated date.
- Add persistent folder metadata in a new SQLite `folders` table. Existing memory rows and their `category` values stay in place; the migration is additive and does not recreate the memories table.
- Create, rename, recolor, change the icon of, and delete folders. Deleting a folder moves its memories to a safe remaining folder instead of deleting them.
- Upgrade memory cards with a document glyph, selection indicator, category, date, preview, and pin control.
- Add Newest, Oldest, A–Z, and Pinned first sorting, plus long-press multi-select for moving, pinning, and deleting memories.
- Keep the existing grid/list switch and open-memory reader/editor, now showing created and edited timestamps.
- Continue using Java, native Android Views, the current app ID, signing key, and existing memory category field. No new dependencies are required.


OmniMind is a local-first Android personal memory assistant. Memories remain in the app's private SQLite database, and the optional Qwen3-0.6B model runs on-device after it is imported.

## Folder navigation in 0.6.21

- Replace the folder browser's abrupt content swap with a reversible approximately 300 ms horizontal transition. The Library shifts slightly left and fades; the selected folder enters from the right.
- Add a subtle selected-category title hand-off into the folder header.
- Hide the Library overview search while folder contents are open, queue Back pressed during the opening animation, and ignore rapid duplicate folder taps.
- Restore the previous Library scroll position when returning from a folder.
- Respect Android's system animator duration scale. No dependencies, database changes, or model changes are introduced; SQLite database version remains 3.

## The Memory Archive in 0.6.20

OmniMind moves from a neon dashboard to a quieter personal archive: warm charcoal, paper-like memory cards, and a restrained brass accent.

- Home becomes a reading desk with a concise greeting, one Ask field, a New memory action, and recent memory cards.
- Library presents the existing categories as archive drawers with memory counts, search, All / Recent / Pinned / Updated filters, and list/grid viewing.
- Opening a memory expands the same paper card into a full-screen editable view. The 400 ms ease-out bounds/transform transition reverses on Back.
- Cards have light press feedback and list entries fade in with a small stagger. Folder and card transitions honor Android's system animator setting.
- Settings use four flat groups—Storage, On-device AI, Updates, and About—with dividers rather than nested cards.
- Bottom navigation uses custom icon-and-label tabs; labels are single-line and ellipsized instead of wrapping.

### Archive design tokens

| Token | Value |
|---|---|
| Background | `#191815` |
| Surface | `#24221D` |
| Raised surface | `#2D2A23` |
| Primary text | `#F1ECE2` |
| Secondary text | `#B5AD9D` |
| Brass accent | `#B09769` |
| Memory paper | `#E8E0D1` |
| Paper ink | `#29251E` |
| Divider | `#403B32` |

The intended title/body pairing is Lora + Inter (both available from Google Fonts). To keep the app immediately offline-capable and avoid downloading fonts at runtime, this build uses Android's local serif and sans-serif families as fallbacks. The type scale is 30sp display, 24sp screen title, 19sp memory title, 16sp body, 14sp supporting text, and 12sp metadata.

The layout uses an 8dp spacing grid, three corner radii (4/10/18dp), and two elevation levels (flat and 2–3dp). The app continues to use Java + native Android Views, matching the current project so the implementation remains practical to maintain from Code On The Go.

## Previous folder-first interface in 0.6.19

- Rebuild Home as a focused workspace for asking OmniMind, creating a memory, and revisiting recent memories. Remove the large marketing panel and decorative micro-labels.
- Turn Library into a real folder browser using the categories already stored in the existing database. Opening a folder enters a separate contents view; Back and Android Back return to the folder grid.
- Animate the folder's front flap in perspective as it opens, transition into its contents, and reverse the motion when returning to the library.
- Use simplified memory cards, a dedicated folder search action, and icon-based navigation.
- Reduce Settings to compact Storage, On-device AI, Updates, and About sections.

- The 0.6.19 preparation script applies a small compatibility fix after the main UI patch and verifies the reversible folder animation hooks before building.
- Keep the Neon Forest green palette, application ID, signing certificate, SQLite database version 3, saved memories, connections, model files, backups, and update behavior unchanged.

## Previous Neon Forest interface in 0.6.18

- Introduce a deep-forest visual system with electric-lime accents, quiet green borders, rounded surfaces, and restrained highlight treatment.
- Rework Home around a clearer capture hero, local-AI status, focused Ask area, and a memory-vault entry point.
- Replace the old category-chip shelf with custom folder tiles generated from the categories already present in the local memory database. Selecting a folder filters the existing memory list; no memory is moved or rewritten.
- Refresh the bottom navigation and Settings typography/surfaces so Home, Folders, and Settings share one visual language.
- Preserve the existing application ID, signing certificate, SQLite database version 3, saved memories, connections, model files, backups, and update behavior.

## Self-update behavior in 0.6.17

- When installing an update from within OmniMind, request Android's no-user-action self-update path where the device allows it.
- This requires the app to have permission to install packages, meet Android's target-SDK requirements, and be installing itself. Android can still return a user-confirmation request; OmniMind keeps that callback as the fallback.
- APKs are still checksum-verified before installation, and downloads remain Wi-Fi-only by default unless mobile data is explicitly enabled.

## Complete Home, Settings, storage, and updater redesign in 0.6.16

- Rework Home around thought capture, a focused "Ask your mind" area, concise answer space, and a small memory-library summary rather than a full memory list.
- Add a clearer three-destination navigation: **Home**, **Memories**, and **Settings**. The overflow menu now provides direct access to memory storage, backups, local AI, and update controls.
- Add a Storage panel that shows the actual app-private SQLite path, database and WAL/SHM sizes, memory count, and connection count, with copy-path, backup, and restore actions.
- Keep the canonical database at databases/omnimind.db inside OmniMind's private app storage. It is not a file in Downloads and is not normally visible to other file managers. Use the in-app backup action to export a portable copy.
- Automatically check the GitHub Releases feed at startup when enabled, download verified updates over Wi-Fi by default, and offer an explicit mobile-data option. Resume downloads completed while OmniMind was closed.
- Hand the verified APK to Android's PackageInstaller and handle its confirmation/result callbacks. Android still requires the user to approve ordinary app installation; OmniMind cannot silently replace itself.
- Preserve SQLite database version 3, all saved memories and connections, the application ID, model files, and the existing release signing certificate.

## Current source

The repository keeps `OmniMind-0.6.8-source.zip` as the reviewed base project. The 0.6.29 build chains the 0.6.28 Obsidian Telemetry preparation and applies the AI-first Home, responsive Library, and chat-to-Vault patch through `scripts/prepare-0.6.29.sh`. GitHub Actions tests and builds the prepared Android project; the signed release is published only after the matching version is approved and the signing certificate is verified.

## Personal memory and response improvements in 0.6.15

- The memory list no longer runs a new database search on every keystroke. Typing a question leaves the list visible; tap **Search** to filter the list, or **Ask OmniMind** to request an AI answer.
- Builds a derived personal-memory map from saved entries: stable profile facts, goals and priorities, important events, learning and development, and related memories.
- Uses explicit user-created memory connections plus on-device similarity suggestions to surface related entries during AI recall.
- Routes broad profile questions such as “What do you know about me?” to personal-memory recall.
- Gives the model clearer conversational instructions: answer the actual question, synthesize evidence, explain complex ideas in readable steps, and distinguish saved facts from cautious interpretations.
- Expands the bounded local prompt to fit the selected memory map while keeping the response token limit moderate.

The personal-memory map is derived from your existing saved entries. It does not create unsupported personal facts, upload memories, or duplicate data into a new profile database. The SQLite schema and database version remain unchanged; all existing memories, manual connections, model files, application ID, and signing key are preserved.


## Automatic memory capture in 0.6.15

- Detects a narrow set of durable first-person statements: explicit preferences, interests, learning focus, goals, and project work.
- Runs locally with deterministic rules; it does not ask a cloud model to infer personal facts.
- Rejects questions, short fragments, temporary status updates, and several sensitive categories such as health, location, financial credentials, religion, and political information.
- Reuses matching entries and updates an existing entry when a longer restatement clearly contains it, rather than creating another copy.
- Keeps the existing SQLite schema at version 3. Existing memories, connections, backups, model files, application ID, and signing key remain unchanged.
- Automatic capture is connected to the current Ask input. Persistent multi-turn chat and full conversation history are not part of this first capture release yet.

## Changes in 0.6.15

- Rebuilds broad profile answers from explicit, durable first-person memories only. Arbitrary notes, short titles, one-off activities, and save timestamps are not treated as stable facts.
- Prevents the local model from speaking as if it were the user. A deterministic, correctly voiced summary is used if the model reverses the speaker.
- Moves the memory browser to a dedicated **Memories** page; Home stays focused on capturing thoughts and asking questions.
- Uses Android's package-install result flow so OmniMind can return to the foreground and reopen after the user approves an update in Android's installer.
- Preserves the existing database schema, saved memories, app ID, model files, and signing key.

## Earlier local AI stability and speed improvements

- LiteRT-LM JNI classes are kept from R8 renaming/removal in minified release builds.
- Local inference remains CPU-only to avoid native GPU-driver crashes.
- CPU worker threads are bounded for mobile devices.
- Memory-grounded answers stream as the model generates them in a fresh conversation, isolated from general Q&A.
- General Q&A retains its own short follow-up conversation.
- The app records model-load, first-token, and generation timing in local diagnostics.

## Build locally

1. Extract `OmniMind-0.6.8-source.zip`.
2. From a clone of this repository, run `bash scripts/prepare-0.6.29.sh <path-to-extracted-OmniMind>`.
3. Open the prepared `OmniMind/` folder in Android Studio or Code On The Go, use JDK 17, and allow Gradle sync to complete.
4. Run `./gradlew testDebugUnitTest assembleDebug assembleRelease`.

## Automatic updates

- The app checks the public GitHub Releases feed on startup and offers a manual check in the top-right menu.
- Updates are downloaded using Android DownloadManager.
- Before opening Android's package installer, OmniMind verifies the APK against the SHA-256 value in the release notes.
- Android still requires user approval to install the downloaded package.
- The updater does not read, upload, replace, or migrate the private SQLite memories database.

## CI and production releases

- Pushes to `main` run unit tests and build debug plus minified release APKs.
- The signed release job runs on a matching version tag (such as `v0.6.29`) or a manual workflow dispatch.
- The release workflow requires Actions secrets named `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, and `ANDROID_KEY_PASSWORD`.
- **The keystore must be the exact same signing key that signed the currently installed OmniMind app.** Android rejects an update signed by a different certificate. Do not generate a replacement key for an in-place update.
- Keep the keystore private. Never commit it to this public repository.

Each release body must contain `Version-Code: <integer>` and `SHA-256: <64 hex characters>`. The release workflow writes these lines automatically; the in-app updater refuses releases without both.

## Privacy and security

- Personal memories and explicit memory connections remain on-device in the private SQLite database.
- The personal-memory map is calculated locally from existing entries; it does not store a second copy of inferred facts.
- Do not commit local databases, backups, model files, signing material, passwords, or API tokens.
- The repository is public; do not put private user data into issues, commits, or test fixtures.
- OmniMind backup exports are not encrypted; keep them private.


## Current release

OmniMind v0.6.30 — Keyboard-safe chat and smarter memory editing (versionCode 36). See the [GitHub release](https://github.com/klowonlypro2009/OmniMind/releases/tag/v0.6.30) for the signed APK and prepared source archive.
