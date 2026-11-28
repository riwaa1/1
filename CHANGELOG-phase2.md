# RIWAA Phase 2 – Smart Home Screen

## Implemented
- Added a context card on the existing home screen, driven by local time and Friday detection.
- Morning context directs users to azkar; evening and nighttime context offers appropriate reminders; midday context points to Quran reading; Friday context opens the Friday section.
- Added settings controls to show/hide: prayer card, daily verse, daily reading card, shortcuts, and context card.
- Home card choices are stored locally under `riwaa.home.cards`.
- Reset control restores all five home cards to default-visible.
- Existing home components/IDs and navigation remain in place.


## Validation
- Added `tests/home-smart.test.js` with 12 structural checks.
- `npm test` passes all existing and new JavaScript test suites (47 checks across suites).
- Native fetch tests pass (10 cases); Java source syntax and manifest checks passed.
- No APK or physical-device test was produced in this phase.

## Limits
- Contextual content is local-time based, not a user-defined schedule.
- No widget implementation in this phase.
- Friday card uses the app's existing Friday page; does not claim to validate religious content externally.
