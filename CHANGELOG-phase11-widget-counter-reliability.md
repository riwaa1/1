# Phase 11 — Tasbeeh widget counter reliability

- Added native `setWidgetTasbeeh` bridge method to update the widget's shared counter without overwriting other widget data.
- The in-app tasbeeh `draw()` routine now immediately pushes the current total to the native widget after local state is saved, including undo/reset/target and count actions.
- This prevents the app and widget from drifting for up to a minute after in-app changes.
- Source tests were expanded to assert both getter and setter bridge paths.
- Still requires real Android launcher/widget testing; this change is verified at source/test level only.
