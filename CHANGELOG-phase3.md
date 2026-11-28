# RIWAA — Phase 3: Native Android widgets (work-in-progress)

## Implemented in this phase
- Added native AppWidgetProvider classes for five widget types: prayer-times, Quran ayah, daily azkar, interactive tasbeeh counter, and next-prayer countdown.
- Added shared RemoteViews layout and widget provider XML metadata for launcher placement/resizing.
- Added native `RiwaaAlarm.syncWidgets` bridge method to accept JSON widget data from the WebView, persist it locally, and refresh installed widgets. Expected payload keys: `prayerTimes`, `prayerStatus`, `ayah`, `ayahInfo`, `zikr`, `zikrInfo`, `tasbeehCount`, `nextPrayer`, `countdown`.
- Tasbeeh widget plus-button increments a persistent Android-local count and refreshes widget views.
- Widgets launch the app when their main surface is tapped.
- Widget updates are manual/on-demand (no periodic polling) to avoid battery impact.

## Limitations / pending integration
- Added WebView integration: every minute and shortly after app startup, current prayer times, next-prayer name/countdown, daily ayah, and a selected/time-based azkar are sent to the native bridge. This refresh is on-demand and timer-based while the app is active; it does not promise background refresh when the app is closed.
- Tasbeeh counter is a persistent native widget-only counter for this phase; two-way synchronization with the in-app tasbeeh total remains pending.
- Widget visual/launcher placement and behavior are not device-tested. No APK build has been run in this environment.
- Lock-screen widgets are not declared; availability depends on Android versions/launcher support and is not assumed.

## Verification
- Added `tests/widgets.test.js` source-structure checks.
- Existing native tests remain part of CI.

## Final checks for Phase 3 package
- `npm test`: 75/75 JavaScript checks passed (prior suites + 28 widget source/bridge checks).
- `tests/run-native-tests.sh`: passed; 14 generated Java sources syntax-parsed, manifest/service permissions checks, and 10 download scenarios.
- `bash -n .github/native-android.sh`: passed.
- Inline script blocks from `index.html`: Node syntax check passed.
- Generated manifest, widget XML metadata (5 providers), and shared layout were tested with an XML parser after running the native generation script: valid XML.
- ZIP integrity checked after packaging.


## Scope note
The native widget code is added to the Android generation script used by CI. The Android folder is generated during CI and is not committed as a prebuilt project folder. No local APK or physical-device verification is claimed.
