# RIWAA — Phase 6 (Offline & Data Safety)

Date: 2026-11-28

## Changes
- Added local JSON backup export for a restricted allowlist of user data and selected preferences.
- Added restore from a JSON backup with a 2 MiB file limit, schema/version checks, allowlist-only keys, pre-validation, and user confirmation.
- Favorites and notes are merged on restore and capped at 2,000 entries each; progress/settings keys are restored from the backup.
- Added explicit backup status messaging; data is exported locally and not uploaded.
- Updated Service Worker cache version to `riwaa-v7`.
- Service Worker now caches only same-origin GET resources (no external/API content), retains a network-first navigation fallback to cached `index.html`, and cache-first/background-refreshes same-origin app resources.
- Audio, video, byte-range requests, and known audio extensions remain outside the cache; the 4 MB Adhan file is not precached.

## Validation
- `npm test`: 116 JS/static checks passed across Phases 1–6, including 15 Phase 6 checks.
- `bash tests/run-native-tests.sh`: 14 Java source syntax checks passed; manifest/service permissions checks passed; all 10 Adhan download scenarios passed.
- Inline JavaScript blocks and `sw.js` passed `node --check`.
- ZIP integrity verified after packaging.

## Limitations
- Backup export/import was validated structurally and by syntax checks, not on a physical Android device; download/file-picker behavior can vary in Capacitor WebView.
- Offline navigation and cache strategy were checked with project tests, not a full Android network-offline test.
- No APK was built; no emulator or physical-device UI testing was performed.
- Notification toggles remain preferences; Phase 6 does not implement a new notification scheduler.
