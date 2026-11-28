# RIWAA — Phase 5

Date: 2026-11-28

## Implemented
- Added a home shortcut and a new local "RIWAA space" section.
- Added internal search over bundled Quran verses, loaded Azkar, and bundled Hadith entries.
- Added unified local favorites for search results, selected Quran verses, and the current Hadith, with removal controls.
- Added local personal notes with a saved date and delete controls.
- Added separate notification preference switches. They save locally and are explicitly presented as preferences only; they are not yet connected to a new scheduling engine.
- Added a tranquil mode with a saved Quran verse, short Azkar text, and next prayer display when prayer timings are available.
- Incremented service-worker cache version to riwaa-v6.

## Validation performed
- `npm test`: all 101 JavaScript/static checks across existing and new feature tests passed.
- `bash tests/run-native-tests.sh`: Java syntax and manifest checks passed; all 10 Adhan download scenarios passed.
- Extracted inline JavaScript passed `node --check`.
- ZIP integrity checked after packaging.

## Limitations
- Notification preference switches do not yet schedule new notifications.
- No APK build, emulator, or physical-device tests were performed.
- Existing remote content and prayer data still require internet as before; favorites, notes, and the saved tranquility verse are local.
