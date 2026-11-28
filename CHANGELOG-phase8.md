# RIWAA — Phase 8: Notification preference wiring

## Implemented
- Connected the newer notification preference panel to existing prayer and azkar scheduling/foreground checks.
- Preference keys (`prayer`, `morning`, `evening`, `sleep`) now take effect; when not yet saved, they inherit the app's previous toggles to avoid unexpectedly disabling notifications after upgrade.
- Changes to supported toggles update legacy preferences and refresh native Android schedules.
- The custom-reminders toggle now gates the existing custom alarm list and refreshes schedules.
- Quran-portion and Friday notification switches are visibly disabled and marked not yet active until their scheduler is implemented, instead of appearing functional.
- Bumped service worker cache to `riwaa-v9`.

## Verification
- `npm test`: all existing JavaScript suites plus 8 Phase 8 checks passed.
- `bash tests/run-native-tests.sh`: native generated source/manifest and download scenarios passed.
- Extracted inline JavaScript syntax check: passed.
- ZIP integrity check: passed.

## Limitations
- This is source-level/automated validation. No APK build or device test was performed.
- Quran-portion and Friday notification schedules remain pending; their controls are disabled and labeled.
