# RIWAA — Phase 7: Personal greeting name

## Changes
- Added first-launch Arabic welcome dialog asking the user what name they prefer to be called.
- Saved the chosen name locally under `riwaa.userName` (no account, server, or remote submission).
- Added a personalized greeting on the home screen.
- Added a Settings card to edit and save the preferred name at any time.
- Trimmed whitespace, stripped control characters, and limited the name to 40 characters.
- Included the name in the local backup whitelist and refreshes the greeting after restoring a backup.
- Bumped service worker cache version to `riwaa-v8`.

## Validation
- `npm test`: all 128 JS checks passed (including 12 Phase 7 name checks).
- `bash tests/run-native-tests.sh`: native source/manifest and 10 download scenarios passed.
- Extracted inline JavaScript `node --check`: passed.
- ZIP archive integrity: passed.
- No APK build or physical-device test was performed.
