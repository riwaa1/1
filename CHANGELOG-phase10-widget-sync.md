# Phase 10 — Widget/app tasbeeh counter synchronization

- Added a native Capacitor bridge method `getWidgetTasbeeh` to expose the Android home-widget counter to the app.
- The app reads the widget counter during its widget-sync routine and reconciles a higher widget value into the app's stored tasbeeh total.
- App-to-widget sync now includes `tasbeehCount` so the native widget receives the app's total.
- This is source-level integration only; Android launcher/device behavior and concurrency edge cases still require a device test.
