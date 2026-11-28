# RIWAA — Phase 4

## Features added
- Quran khatma planner: 30/60/custom days (1–365), estimated daily portion based on total ayah count, opens the portion in the existing Quran reader, and saves progress locally. Same-day duplicate completion is prevented.
- Reader section: choose a reciter and surah, stream a full-surah MP3, show clear online requirement and load/play errors. No audio download/offline cache was added.
- Daily hadith card: rotates through three curated entries and allows cycling manually; includes book/reference labels.
- Hijri date display: uses the browser's `Intl.DateTimeFormat` Islamic calendar locale and warns about local sighting/calculation differences.
- Features are accessed from the Quran tab's additional-tools card. Existing app navigation/content/styles were not intentionally removed or redesigned.

## Tests
- `npm test`: all Phase 1–3 tests plus 12 Phase 4 structural checks passed.
- `bash tests/run-native-tests.sh`: Java source syntax/manifest checks and 10 downloader scenarios passed.
- Extracted inline JavaScript syntax checks passed with `node --check`.
- ZIP archive integrity checked after packaging.

## Limitations / not tested
- Reader stream links require internet and may be unavailable; no offline reader download feature.
- Khatma portion is estimated by ayah count, not page count or juz.
- Hijri date is device/browser-calculated and can differ by a day from local authority.
- Hadith UI/entries checked structurally only; no device UI test.
- No APK built and no physical Android device tested in this phase.
