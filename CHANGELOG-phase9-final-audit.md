# RIWAA — Phase 9: Pre-release audit and CI build expansion

## Work in this pass
- Re-extracted and reviewed the consolidated Phase 9 archive as the current project base.
- Ran the full JavaScript test chain: **136 checks passed**.
- Ran native Java/manifest/download tests: **14 Java source files syntax-checked**, native manifest/service permissions passed, and **10 download scenarios passed**.
- Expanded GitHub Actions Android build step to request both `assembleDebug` and `assembleRelease`.
- Kept separate artifacts: installable debug APK and release APK explicitly labelled unsigned unless signing is configured.

## Not yet a Release
- No local Android SDK or Gradle executable was found in this environment, so APK builds were not executed locally.
- GitHub Actions has not been run/observed in this pass; artifact creation is not claimed.
- Release signing configuration and device installation/behavior checks remain outstanding.
- Known partial areas from earlier phases remain: widget-to-app tasbeeh sync, widget visual/device testing, scheduled Quran/Friday reminders, and real-world audio/device background behavior.

## Commands/results
- `npm test`: pass, all 136 JS checks.
- `npm run test:native`: pass, Java syntax and manifest checks; 10 download scenarios pass.
- ZIP integrity: checked after packaging.
