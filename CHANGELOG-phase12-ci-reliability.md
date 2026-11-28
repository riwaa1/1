# Phase 12 — CI Build Reliability

- Enabled npm and Gradle dependency caching in the GitHub Actions workflow.
- Added preflight checks for required project/build inputs.
- Added post-build checks requiring both debug and unsigned-release APK files to exist before upload.
- Added a CI workflow regression test to the main test command (9 checks).
- Kept artifact labels explicit: debug installable test APK and unsigned release APK.

## Validation
- `npm test`: all existing suites and the new 9 CI workflow checks pass.
- `npm run test:native`: passed; 14 generated Java files parsed, native manifest/service/permission checks passed, and 10 download scenarios passed.
- Archive integrity verified after packaging.

## Limitations
- CI has not been triggered from this environment.
- APK generation, install, physical-device behavior, and release signing are not yet verified.
