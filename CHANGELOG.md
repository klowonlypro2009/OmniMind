# Changelog

## 0.6.30 — Keyboard-safe chat and smarter memory editing (released 2026-12-21)

- Handle Android edge-to-edge keyboard insets explicitly. Lift the Home composer above the IME, hide the bottom dock while the user types, and keep the current conversation scrolled into view.
- Make folder rename easier to find in Library with a visible Edit action and a long-press menu; add a confirmation-based chat command to rename an existing folder without losing its memories.
- Add a command that reads a selected memory and suggests a better title based on its actual content. The user must confirm the rename; memory content is never silently rewritten by the title suggestion.
- Run an isolated on-device proofreading task for new memory creation. Correct only clear spelling, punctuation, capitalization, and grammar errors; preserve meaning, names, facts, numbers, dates, and language. Offer the checked draft or the exact original before saving.
- Add a memory-editor action to check spelling and suggest a descriptive title. New memories also receive a proofreading review before normal Save.
- Strengthen task-following prompts and increase the local model's bounded response budget so it completes clear tasks rather than listing generic capabilities.
- Keep Java and native Android Views, package ID, signing identity, SQLite v5, existing backups, folders, goals, local model files, and updater. No new dependencies or database migration. Proofreading and title suggestions require the optional local AI model.

## 0.6.29 — AI-first Home and conversational Vault controls (released 2026-12-21)

- Replace the Home dashboard with a focused AI conversation workspace; keep recent memories, goals, and other utilities out of the default Home surface.
- Add quick prompts for recall, exploration, planning, study coaching, reflection, writing, and brainstorming, plus an on-demand tools menu.
- Add bounded in-memory conversation continuity for the local AI; conversation text is not added to the SQLite memory database.
- Add explicit chat commands to create memories, replace memory content, rename memories, move memories to existing folders, and pin or unpin entries.
- Parse Vault commands locally with deterministic rules; resolve exact memory titles and show a review/confirmation dialog before any write. Chat cannot delete memories.
- Fix narrow-screen Library wrapping by separating the Memories heading from its controls, giving sort/layout actions flexible width, and allowing bulk actions to scroll horizontally without splitting button labels.
- Resize the Home composer with the on-screen keyboard and retain the existing package ID, signing key, SQLite database version 5, backup/restore formats, local model, and updater.
- Use Java and native Android Views only; no new dependencies or database migration.

# Changelog

## 0.6.28 — Obsidian Telemetry

- Introduce the void/carbon/slate/chalk palette with acid-lime interaction signals and technical typography.
- Add native Java Canvas primitives: chamfered hardware surfaces, a reduced-motion-aware motion engine, a live neural waveform, segmented radial goal gauge, and SQLite/WAL/SHM storage breakdown.
- Rework Home with the Neural Deck Ask waveform, asymmetric NEW MEMORY / VAULT rail, goal focus telemetry, and up to three privacy-filtered recent memory index plates.
- Rework the detached bottom command dock with a compact active-state beacon treatment and scroll-aware tuck/return behavior.
- Add the animated GitHub release-check scanner and Qwen3-0.6B readiness waveform to Settings.
- Refine the full-screen memory dossier with a chamfered dark reading surface and monospaced created/edited telemetry.
- Restyle folder cartridges, command filters, memory index plates, goal mission surfaces, editor sheets, and System Console sections.
- Add an animated More Options accordion while preserving the existing compact editor fields and data behavior.
- Preserve the single-activity architecture, package ID, SQLite v5 schema, memories, folders, goals, milestones, linked records, v1/v2 backup and restore, local Qwen model files, AI/recall engines, updater, and existing signing identity.
- Use only Java and native Android Views/Canvas; no new Gradle dependencies.

## 0.6.28 — Obsidian Telemetry

- Introduce the void/carbon/slate/chalk palette with acid-lime interaction signals and technical typography.
- Add native Java Canvas primitives: chamfered hardware surfaces, a reduced-motion-aware motion engine, a live neural waveform, and segmented radial telemetry gauge.
- Rework Home with the Neural Deck Ask waveform, asymmetric NEW MEMORY / VAULT rail, goal focus region, and privacy-filtered recent memory index plates.
- Rework the detached bottom command dock with a compact active-state beacon treatment.
- Re-skin memory and goal surfaces, selection controls, editor sheets, and System Console sections using the instrument visual language.
- Preserve the single-activity architecture, package ID, SQLite v5 schema, memories, folders, goals, milestones, linked records, v1/v2 backup and restore, local Qwen model files, AI/recall engines, updater, and existing signing identity.
- Use only Java and native Android Views/Canvas; no new Gradle dependencies.

## 0.6.27 — Compact capture and editor experience

- Refine the memory creation and editing sheets into a compact, responsive bottom-sheet experience.
- Keep title, thought, and category immediately visible; move tags and pinning into expandable More options.
- Preserve existing tag and pin values when editing memories, and automatically expose advanced options when needed.
- Adapt memory, folder, and goal editor dialogs to the available screen height and resize for the on-screen keyboard.
- Preserve the calm Home foundation, existing SQLite data, folders, goals, linked memories, backup/restore, offline AI, model files, app identity, and signing identity.
- No new dependencies. Version 0.6.27 / version code 33.

## 0.6.25 — Personal knowledge workspace

- Rework Home around Ask, memory capture, folder browsing, current goal focus, and compact recent memories.
- Use a dedicated compact folder-memory card on Home while preserving the full Library memory card and reader transition.
- Hide Personal-folder content and common private-looking identifiers, contact details, and profile fields from Home previews.
- Rework Library into Folders and Goals sections. Show folder counts and update dates on separate lines; use wrap-content rows so metadata is not clipped.
- Add persistent goals, milestone tracking, progress, next actions, target dates, statuses, and links to saved memories.
- Display active or paused goal focus on Home and allow goal search across details and milestone titles.
- Extend backups with folder colors/icons, goals, milestones, and goal-memory links. Keep old v1 backups importable and merge without overwriting existing local memories or folder customizations.
- Add SQLite version 5 through an additive migration. Preserve existing memory rows, folders, connections, package ID, signing certificate, model files, and updater. No new dependencies.
- Bump version to 0.6.25 / version code 31.

## 0.6.24 — Home screen polish

- Tighten Home spacing and hierarchy to give the Ask area, capture actions, and recent memories a better fit on a phone screen.
- Use compact folder-style cards for Home's recent memories while retaining the existing fuller Library card layout.
- Normalize memory previews and suppress punctuation-only excerpts so cards do not display stray markers such as `:` or `...`.
- Add a first-memory empty state with a direct create action.
- Bump to version 0.6.24 / version code 30. Preserve package ID, signing certificate, SQLite database version 4, memories, folders, connections, local models, and updater behavior. No new dependencies or AI/model changes.


## 0.6.23 — Folder-shaped memories and focused Home

- Replace plain document-like memory cards with paper folder cards. Each card has a raised category tab, muted category color, paper body, readable title/preview, and compact date metadata.
- Use the folder-card design on both Home's recent memories and the Library memory list. Preserve the existing memory detail/editor transition, long-press selection, pinning, sorting, and bulk actions.
- Refine Home spacing and hierarchy, replace the Library-like title with a Home introduction, and make the Ask button reliably stay on one line.
- Put New memory and Browse folders side by side as balanced primary/secondary actions.
- Bump the app to version 0.6.23 / version code 29. Preserve app ID, signing identity, SQLite database version 4, existing memories, folders, connections, model files, and updater behavior. No new Gradle dependencies.


## 0.6.22 — File library and folder management

- Add a persistent folders table through an additive SQLite version 4 migration; preserve the existing memories table, IDs, content, categories, and connections.
- Upgrade Library folder tiles with colored tabs, configurable folder icons/colors, memory counts, and last-updated metadata.
- Add create, rename, customize, and delete folder actions. Deleting a folder moves its memories to another folder rather than deleting them.
- Add document-style memory cards and visible selection state.
- Add Newest, Oldest, A–Z, and Pinned first sort options.
- Add long-press multi-selection with bulk move, pin/unpin, and delete actions.
- Keep the existing grid/list mode and add created/edited timestamps to the memory reader.
- Preserve package ID, existing signing identity, and local model files; no new Gradle dependencies.
- Publish the signed v0.6.22 APK and prepared source archive after CI and signing verification.


## 0.6.21 — Reversible folder navigation

- Add an approximately 300 ms horizontal folder transition: the Library shifts slightly left and fades while the selected folder enters from the right.
- Add a subtle selected-category title hand-off into the folder header.
- Hide the Library overview search while folder contents are visible.
- Prevent duplicate taps during transitions and defer Back pressed during folder opening until the transition finishes.
- Restore the Library scroll position when returning from a folder.
- Respect Android's system animator duration scale, including reduced-motion settings.
- Preserve the application ID, signing key, SQLite database version 3, saved memories, connections, and local model files. No new dependencies or database migration.

## 0.6.20 — The Memory Archive

- Replace the high-saturation Neon Forest treatment with a warm charcoal, paper, ink, and muted-brass archive palette.
- Rebuild Home as a reading desk: concise greeting, one Ask field, New memory action, and recent memories on paper cards.
- Rework Library around the existing categories as archive drawers with counts, search, All / Recent / Pinned / Updated filters, and list/grid mode.
- Expand a selected memory card into a full-screen editable view with a 400 ms ease-out bounds/transform transition and reverse Back transition.
- Add gentle press feedback and staggered list entry; respect Android's system animator setting for folder and memory transitions.
- Reorganize Settings into flat Storage, On-device AI, Updates, and About groups. Use icon tabs with single-line navigation labels.
- Keep app ID and signing key unchanged. Keep SQLite database version 3 and preserve existing memories, connections, model files, backups, and updater behavior.

## 0.6.19 — Folder-first product redesign

- Rebuild Home around a compact brand header, one focused Ask OmniMind surface, two clear actions, and a short recent-memory list.
- Replace the folder-filter shelf with a real Library browser. Each category opens a dedicated contents view, and Back returns to the folder grid.
- Add a perspective flap animation to the folder tile and matching open/close transitions when entering or leaving a folder.
- Add icon navigation and a dedicated folder-search action; simplify memory cards and remove decorative micro-labels.
- Reorganize Settings into compact Storage, On-device AI, Updates, and About sections.
- Preserve the Neon Forest palette, package ID, signing identity, SQLite database version 3, existing memories and connections, model files, backups, and update logic.

## 0.6.18 — Neon Forest folder-themed interface

- Replace the previous blue-charcoal/mint palette with a deep-forest base, electric-lime primary accent, softer green highlights, and consistent outlined surfaces.
- Rework Home with a clearer brand header, capture hero, local-AI indicator, and memory-vault entry point.
- Replace category chips with a responsive two-column shelf of custom folder tiles generated from the database's existing memory categories; tapping a folder filters the current list.
- Refresh the bottom navigation, memory cards, input outlines, and Settings heading to match the shared visual system.
- Keep the application ID and signing identity unchanged. Preserve SQLite database version 3, memories, connections, model files, backups, and update/install code.
- Release publishing is gated on CI tests, debug/release builds, and verification of the existing APK signing certificate.

## 0.6.17 — Eligible no-user-action self-update

- Declare Android's normal UPDATE_PACKAGES_WITHOUT_USER_ACTION permission.
- Set PackageInstaller sessions to request USER_ACTION_NOT_REQUIRED on Android 12 and later, enabling silent in-app self-updates when Android's installer, target SDK, and package-install permission requirements are satisfied.
- Keep STATUS_PENDING_USER_ACTION handling as the fallback whenever the device requires user confirmation.
- Preserve Wi-Fi-first verified update downloads, SQLite database version 3, memories, connections, application ID, model files, and release signing identity.

## 0.6.16 — Full Home, Settings, memory storage, and updater redesign

- Rework Home with a clearer capture-first layout, focused Ask area, clean answer space, and compact library summary.
- Add Home, Memories, and Settings destinations plus a reworked overflow menu for storage, backups, local AI, and updates.
- Show the real app-private SQLite database path and the database/WAL/SHM sizes, memory count, and connection count. Add copy-path, backup, and restore actions.
- Keep the existing SQLite database at version 3; no destructive migration, uninstall, or reset is required.
- Check GitHub releases automatically when enabled, download checksum-verified APKs over Wi-Fi by default, allow explicit mobile-data downloads, and resume completed downloads after app restarts.
- Use Android PackageInstaller sessions with result callbacks. Android's required user confirmation remains part of the installation; silent app self-installation is not supported.
- Preserve existing memories and connections, app ID, local model files, and release signing certificate.

## 0.6.15 — Profile answer, Memories page, and in-app update flow

- Build broad personal-profile answers from explicit, durable first-person memories only; filter weak notes, junk titles, one-off activities, and save timestamps.
- Detect first-person perspective leakage and use a deterministic second-person summary when the local model speaks as if it were the user.
- Move memory browsing and filters to a dedicated **Memories** page, keeping Home focused on thought capture and asking questions.
- Stream the checksum-verified APK into an Android PackageInstaller session. Handle its user-confirmation and completion callbacks so OmniMind can return to the app after a successful install.
- Clear pending download state when an install session is submitted, preventing a second installation session from being started on resume.
- Android still requires user confirmation for ordinary app updates; OmniMind does not attempt silent installation.
- Preserve SQLite database version 3, existing memories and connections, application ID, model files, and the current signing certificate.

## 0.6.14 — Conservative automatic memory capture

- Automatically saves a narrow set of durable first-person statements: preferences, interests, learning focus, goals, and project work.
- Uses deterministic on-device rules; it does not ask a cloud model to infer personal facts.
- Rejects questions, short fragments, temporary remarks, and a broad set of sensitive topics including health, location, finances/credentials, religion, political views, sexual orientation, and substance use.
- Deduplicates against all memory categories. A longer restatement updates the existing row while preserving its title, category, tags, and pinned state.
- Keeps SQLite database version 3; no table migration or destructive data operation is introduced.
- Automatic capture is currently connected to the Ask input. Persistent multi-turn chat and conversation history are not included in this release yet.

## 0.6.13 — Stable memory browsing and richer personal understanding

- Stop filtering the memory list on every typed character. Add a separate explicit Search action beside Ask OmniMind.
- Build a local five-layer personal-memory map covering stable profile context, goals, events, relationships, and learning/development.
- Include user-connected and automatically related memories in AI context without changing the SQLite schema.
- Route broad personal-profile questions through the on-device model.
- Improve conversational instructions so replies synthesize saved evidence, answer directly, and use clearer explanations for complex questions.
- Increase the bounded prompt window while keeping the output budget moderate.


## 0.6.12 — Conversational memory answers

- Route recent-memory questions through the on-device AI instead of returning the deterministic retrieval template whenever a model is installed.
- Stream memory-grounded answers as tokens arrive and keep each memory answer in a fresh conversation isolated from general Q&A.
- Ask the model to interpret the user's question and synthesize evidence in natural language, without echoing a fixed template.
- Preserve the existing SQLite schema/database version and every saved memory.

## 0.6.11 — Better personal recall and CPU tuning

- Use a device-aware LiteRT-LM CPU worker-thread setting, capped at four threads; GPU inference remains disabled.
- Improve saved-memory matching for common plural and verb forms.
- Recognize broad profile questions such as “What do you know about me?” and use a clearly labeled, recency-ranked sample.
- Expand topical AI evidence from four to six matched memories while keeping the prompt bounded.
- Keep all saved data in the existing SQLite database; no schema or database-version change.

## 0.6.10 — LiteRT-LM JNI/R8 compatibility fix

- Keep LiteRT-LM JNI classes and members from R8 renaming or removal, preventing the native callback lookup failure that caused SIGABRT during generation.
- Retain CPU-only inference from 0.6.9; no model, memory database, package ID, or signing-key changes.
- Preserve streaming answers and existing local model and memory storage.

## 0.6.9 — CPU-only inference stability fix

- Disable the GPU backend and run local inference on the LiteRT-LM CPU backend.
- Avoid relying on Kotlin exception fallback for native GPU crashes, which can terminate the Android process before fallback code runs.
- Keep streaming answers, short follow-up context, on-device inference, and existing memory/model storage unchanged.

## 0.6.8 — Faster and more usable local AI

- Warm an already-installed local model in the background after the home screen appears.
- Stream general answers into the result panel while tokens are generated.
- Keep a short four-turn general conversation so follow-up questions can refer to recent context.
- Log model-load time, first-token latency, generation duration, and active backend for performance diagnosis.
- Clean common Markdown markers from model output.
- Keep memory-recall prompts isolated from general conversation history.
- Preserve the existing package ID, local memory database, model file, and signing key.

## 0.6.7 — In-app update checker

- Automatically checks the public GitHub Releases feed on app startup.
- Adds a manual update check in the top-right menu.
- Downloads update APKs with Android DownloadManager.
- Verifies SHA-256 before opening Android's package installer.
- Handles the install-unknown-apps permission and completed downloads after app restarts.
- Leaves the existing memory database and local AI model untouched.

## 0.6.6 — General Q&A and faster responses

- Separates general knowledge questions from personal-memory recall.
- Keeps personal-memory answers grounded in retrieved saved memories.
- Uses concise prompts and a short generation limit for the local model.
- Understands requests for memories saved on the current local day.
- Keeps the optional AI model on-device.
