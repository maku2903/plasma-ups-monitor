# Configurable UPS icon behavior by state

## Goal

- Let users opt in to state-specific panel behavior for mains power, battery power, low battery, charging, alarm or battery replacement, and unavailable telemetry.
- Users can configure warning thresholds and visual cues, temporarily pin a relevant reading, and opt in to one desktop notification per alarm or battery replacement episode.
- Completion requires repeatable state and transition checks, a configuration and panel smoke test in Plasma, and a package that installs successfully.

## Scope and context

- The working tree already contains local changes to the battery icon, size controls, carousel, tooltip, and NUT telemetry. Build on that working tree and preserve these changes.
- Add the controls under **Battery icon** in `package/contents/ui/configBatteryIcon.qml`, with settings in `package/contents/config/main.xml`. Reuse the telemetry and text formatting in `package/contents/ui/main.qml` and the panel layout and animation in `package/contents/ui/CompactRepresentation.qml`.
- Use the existing General and Carousel settings for mains power. Proposed defaults when state behavior is enabled are amber and pulsing on battery, red and pulsing on low battery, green outline while charging, a red alarm indication, and the missing-battery symbol when telemetry is unavailable. The master switch and desktop notifications default to off.
- NUT defines the source flags in its [developer guide](https://networkupstools.org/docs/developer-guide.pdf#page=56). The local openSUSE installation has `kpackagetool6`, `upsc`, KDE's `org.kde.notification` QML module, and `/usr/lib64/qt6/bin/qmltestrunner`. Verify notification module compatibility with the project's Plasma 6 support before choosing the integration.

## Milestones

### 1. Classify UPS states from telemetry

- [x] Verified
- **Changes** — Keep one presentation state with this priority: unavailable telemetry → low battery → alarm or battery replacement → on battery → charging → mains power. Track alarm and replacement flags independently so a low-battery display cannot suppress their details or notifications. Treat NUT's `LB` as low battery. During battery operation, also classify as low when an enabled threshold is met at **20%** charge or **5 min** remaining by default. Let users disable either threshold independently. Use only reported numeric data for thresholds and treat zero charge as valid.
- **Acceptance** — A fixture covering online, charging, on battery, low battery, alarm, battery replacement, and missing telemetry resolves to the expected state. Verify simultaneous low battery and alarm, a threshold exactly at its limit, unavailable estimates, and return to mains. A short runtime estimate while on mains does not trigger a user threshold.
- **Verify** — Exercise the state-selection logic with simulated telemetry including `OL`, `OL CHRG`, `OB`, `OB LB`, and `RB`. Check the meanings against the NUT guide. Run `git diff --check`.

### 2. Add visual controls and warning thresholds

- [x] Verified
- **Changes** — Add a **Behavior by state** section. For on-battery and low-battery states, offer theme-based color choices, independent pulsation toggles, and a choice of pinned reading. Add controls for the charge and runtime thresholds. For charging, offer the green outline, a plug marker, or the ordinary icon. For alarm or replacement, offer emphasis and show the available details in the tooltip. For unavailable telemetry, keep the missing-battery marker and offer the last successful reading age. Use shapes or symbols for charging, alarm, and loss of telemetry so those cues do not depend solely on color.
- **Acceptance** — Settings round-trip per widget instance. The master switch restores the current behavior, including the user's existing icon size and carousel settings. Numeric bounds and disabled controls make sense, and the settings page remains usable in a small Plasma dialog.
- **Verify** — Use QML tests for defaults, setting aliases, and conditional controls. Open **UPS Monitor Settings → Battery icon** in Plasma. Change the settings, apply them, close the dialog, and reopen it to check persistence.

### 3. Pin readings and return to the carousel

- [x] Verified
- **Changes** — Let battery and low-battery profiles keep the normal readout, pin estimated runtime, or pin battery percentage. Default to the normal readout on battery and estimated runtime on low battery. While a reading is pinned, pause the carousel and show the chosen value inside the icon or as text if the icon is hidden. Fall back to the other available battery reading if a chosen value is unavailable. Restore the normal display on recovery. When enabled for unavailable telemetry, show the age beside the missing-battery symbol or as standalone text.
- **Acceptance** — Transitions into and out of warning states leave the carousel in a valid state and keep a fixed-size battery at the same dimensions. Recovery restarts the carousel with the saved interval and transition. Missing values and short or vertical panels have a readable fallback.
- **Verify** — Simulate mains → battery → low battery → mains, plus stale telemetry → recovery. Repeat with the icon hidden, a missing runtime estimate, a fixed-size battery, and one animated carousel mode. Check geometry and readable text in QML.

### 4. Add opt-in desktop notifications

- [x] Verified
- **Changes** — Add a switch for a one-time desktop notification on a new alarm or battery replacement event. Use a Plasma-compatible notification API. Deduplicate multiple instances watching the same UPS and rearm an event after a healthy reading clears it. Track each event independently from the displayed state. Keep panel behavior available if the notification backend is unavailable.
- **Acceptance** — A persistent event produces one notification across multiple instances. A later event after recovery produces a new notification. Initial loading, enabling the option during an existing alarm, and repeated polling do not replay that alarm. Simultaneous alarm and replacement conditions produce sensible notification text without duplicate popups.
- **Verify** — Test delivery through a stub notifier with two instances watching the same source. Test active → clear → active, source changes, disabled notifications, and unavailable backend. Trigger a notification from simulated data in Plasma to verify presentation and deduplication.

### 5. Verify the complete widget and package

- [x] Verified
- **Changes** — Document the state controls, threshold semantics, reading fallback, and notification behavior in `README.md`. Build the existing package and test that the new assets are included.
- **Acceptance** — Existing installs keep their previous behavior until the user enables the new controls. The installed widget handles the simulated scenarios and still reads the real local UPS. The package installs and includes the new settings.
- **Verify** — Run the targeted QML tests with `QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software /usr/lib64/qt6/bin/qmltestrunner -input <test-directory>`, `git diff --check`, and `bash scripts/build-release-archives.sh`. Run `unzip -tq dist/plasma-ups-monitor-latest.zip` and install the archive into a temporary package root with `kpackagetool6 -t Plasma/Applet -p <temporary-directory> -i dist/plasma-ups-monitor-latest.zip`. Smoke-test the panel on openSUSE using simulated state changes and confirm the live UPS still reports with `upsc eaton@localhost`.

## Progress

- Current milestone: complete.
- State classification passed the QML cases for NUT flags, threshold boundaries, missing readings, concurrent incidents, and recovery. The separate incident state retains both the alarm and battery replacement flags. The project has no `docs/INDEX.md`.
- The Battery icon settings passed round-trip and scrolling checks in a 360 × 340 QML viewport. A temporary widget's settings window opened in live Plasma. Closing it, applying a changed setting through Plasma's widget configuration API, and reopening it preserved the new setting.
- The compact QML tests verified a pinned reading, stopped carousel, fixed icon dimensions, text-only rendering, a vertical panel, last-reading age during loss of telemetry, and animated carousel recovery.
- The incident tests verified startup suppression, deduplication, separate alarm and replacement flags, recovery, source changes, and an unavailable or disabled notifier. The native KDE notification module is loaded only when notifications are enabled.
- The rebuilt widget ran on a temporary live Plasma panel with two instances connected to one simulated NUT source. The source sent mains, battery, low battery with an alarm and replacement, mains recovery, charging, and a new alarm. The Plasma notification watcher received exactly one combined notification and one later notification. The temporary panel and its instances were removed.
- The repository QtTest suite reported 23 passes. Shell syntax, whitespace, the generated ZIP, a temporary-root package installation, and an upgrade from the same ZIP were verified. The user's panel and desktop instances remained present, state behavior was still off on the existing panel widget, and the real Eaton continued to report successfully. The package was built and installed locally.
