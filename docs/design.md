# Design notes

The screens follow the "Limit — onboarding and main screen" canvas, and the tokens, components and driving rules follow the "Limit" design system.

## Mapping

| Design | Code |
| --- | --- |
| `tokens.json` colours, spacing, radii | `DesignTokens` (core), `Palette` (app). Contrast promises are unit tested. |
| SpeedSign | `SpeedSignView`, state in `SignState`, proportions in `SignMetrics` |
| SpeedReadout | `SpeedReadoutView`, hysteresis in `OverLimitEvaluator` |
| SyncStatus | `SyncStatusRow`, state and copy in `SyncState` / `FreshnessText` |
| LiveActivity | `iOS/Widgets/DriveLiveActivity.swift`, state in `DriveActivityAttributes` |
| CarPlayWidget | The same Live Activity: CarPlay shows it as a card on the dashboard (iOS 26 and later). No separate widget, and no CarPlay entitlement |
| Onboarding 1–3 | `OnboardingWelcomeView`, `OnboardingLocationView`, `OnboardingReadyView` |
| Driving: light, dark, over, finding location, landscape | `DriveView` (one view; state and size class choose the variant) |

### Android (`android/`, `design/Android`)

| Design | Code |
| --- | --- |
| `design/Android/tokens.json` colours | `LimitTheme` / `Color.kt`. Dynamic colour for chrome. Sign, caution, and unknown stay fixed. |
| SpeedSign | `SignPainter` + Compose canvas. Sizes 200 / 72 / 40 dp, ring 11%. |
| SpeedReadout | Drive screen readout. Hysteresis still `OverLimitEvaluator` in `:core`. |
| SetupStep | `SetupScreen` cards: Location, Notifications 13+, download. |
| DriveFab | Drive screen FAB. Sentence case: "Start drive". |
| DriveNotification | `DriveNotification` + `DriveForegroundService`. Channel "Drive in progress", `IMPORTANCE_LOW`. |
| HomeWidget | Glance `DriveWidget`, 2×2 and 4×1. |
| QuickSettingsTile | `DriveTileService`. Incomplete setup opens Setup. |
| In-car | Landscape phone is the in-car surface. Android Auto is not shipped: Play's Navigation category requires turn-by-turn, and Limit is a speed-limit display. |
| Driving: portrait / landscape / over | `DriveScreen`. Over-limit uses the caution container, not red. |

## Rules enforced in code

- Sign, then speed, on the phone screen. The Lock Screen card shows the zone name beside the sign unless Settings asks for the speed (`LimitSettings.showSpeedOnLockScreen`, off by default).
- Where the register only has its default area, the sign shows a circle with a diagonal and "Open road", not 100 (`SignState.openRoad`). Checked in the simulator on the drive screen and the Lock Screen card, not the Dynamic Island.
- When the card shows speed, the speed carries its unit, including in the Dynamic Island's compact view. By default the card shows the zone name instead, on the Lock Screen, in the compact Island, and on the small layout. On iOS 18 and later the activity also declares a small layout for surfaces too small for the Lock Screen card. CarPlay does show the Live Activity: it was seen on a car's dashboard on 23 October 2026 (sign and speed, from photos taken before the zone-name default). The CarPlay simulator hasn't been run.
- A drive that looks over doesn't keep location running (`DriveStopDetector`). CoreMotion reports when the phone goes from driving to walking, running or cycling; a minute of that sends a notification asking whether to end the drive (End drive / Keep driving), and ten minutes unanswered ends it. With or without motion data, 15 minutes of near-zero GPS speed ends it silently. "Keep driving" stops the pings until the phone is seen driving again. All of it follows the "Suggest ending my drive" setting (on by default). Motion & Fitness and notification access are asked for when the person taps Done in onboarding, or when they turn the setting on; a "no" to either just leaves the other signals to do the work. CoreMotion doesn't run in the simulator, so the motion path has only been checked by unit tests of the detector.
- Outside New Zealand (`Coverage`: boxes round the main islands and the Chathams), no zone matching shows "Outside New Zealand" and "Limit only has New Zealand speed limits. Your speed is still shown.", not "Finding your road…" forever. The sign stays a dash. Without usable location access the screen says "Location needed" and what to do, even before any drive has started.
- Never a frozen number: a location sample older than 5 s, or with accuracy worse than 100 m, shows as no speed and an unknown limit (`DriveEngine`), and the app sends that to the Live Activity at once.
- A speed dims by itself 15 s after it was sent (`DimmingText`, `LiveActivityRefresh.dimAfter`), and only when the card is showing speed. A Live Activity can't change at a set time, but a `ProgressView(timerInterval:)` keeps moving on its own, so the number is drawn through one that empties at 15 s. The app re-sends every 12 s while the speed is unchanged (`heartbeat`), so a live number stays solid across the ~10 s gap the system uses when the app is not active or the screen is asleep. The zone name does not dim, and that card is not re-sent while only the speed changes. Checked in the simulator on the Lock Screen by freezing the app, for the earlier 5 s dim; not on a device, and not yet for 15 s.
- Late is not the same as no GPS. "No GPS" is sent by the app within 5 s of the last fix. A speed that has stopped arriving (the system throttles updates, or the app was suspended or killed) is only dimmed, by the rule above. There is no age shown.
- The sign never shows the last known limit when data is too old (`FreshnessPolicy`).
- Over the limit is never colour alone: pill, "+N over", and an arrow in the compact Island when the card shows speed. The zone-name card does not show it.
- Calm motion: only numeric transitions and a short fade, removed under Reduce Motion.
- Location permission is requested in onboarding, parked. The only alert while driving is the optional, default-off chime or buzz when the limit drops and you are over the new one (`LimitDropDetector`, `LimitAlerts`). It follows the confirmed zone, so `ZoneConfirmer` is its debounce. A buzz is felt only while the app is on screen; the chime needs the `audio` background mode. Unit-tested in the core; the sound, the buzz and the background chime are not yet checked on a device.
- `sign-ring` red appears only on the sign.

## Assumptions to confirm

- After "End drive" the main screen stays up, saying "Drive ended" and "Location and the Lock Screen card are off.", with a "Start again" button. It stays like that when the app is opened again, even after a relaunch, until the driver taps Start again; a drive ended for them (it looked over) starts again on the next open. While a drive is running "End drive" is a small button in the top bar. The design doesn't cover this state.
- Freshness thresholds (stale after 30 days, unknown after 180) are proposals.
- Over-limit shows from the tolerance upward (`delta >= tolerance`) and clears at `tolerance - 2` (minimum 0).
- App icon, launch screen and the About screen's licence wording are not designed yet.

## Design check

The build was checked against `design/limit-screens.pdf` in the simulator (portrait, dark, over the limit, searching, landscape, onboarding, Lock Screen). The store listing's screenshots are in `iOS/AppStore/` (see its README, and `iOS/Tools/store-screenshots.sh` to retake them). The earlier, larger set of check screenshots was removed once the layout moved on; it is in git history (`docs/screenshots`).

What differs from the design, as last checked:

- The copy is intentionally different now, so the design file's wording is no longer the source of truth.
- Landscape follows the design (sign left, speed right, End drive in the top bar) with one addition: the credit and "Speed limits checked…" lines sit under the content. The design has no footer in landscape.
- Onboarding 3 still differs from the design: the download card title, the tolerance sitting outside the − / + stepper, system-green toggles where the design uses blue, and "Done" not pinned to the bottom.
- The "No GPS" dash is a rounded pill where the design has a thin bar.
- The road-name line shows the register's zone name, so areas read "Wellington Central" and "Default Speed Limit" where the design shows roads ("State Highway 1"). `speedLimitZoneReasonName` could help tell areas from roads.

Landscape and the Lock Screen were checked by rotating with a throwaway UI test (`XCUIDevice.shared.orientation`), since the simulator's rotate shortcut can't be scripted. The Lock Screen check found and fixed a bug: unchanged content went stale after 10 s.

## Seasonal and temporary limit label (not in the original design)

When the limit is seasonal, temporary, or variable, a small pill sits between the sign and the road name: "Seasonal limit, obey the posted signs", "Temporary limit, obey the posted signs", or "Variable limit, obey the posted signs" (`LimitNote`, `LimitNoteView`). The Lock Screen card uses that same line under the zone name, and shows nothing there for a permanent limit. The Dynamic Island's expanded view shows the note underneath. VoiceOver reads a numbered sign as "Speed limit 30 kilometres per hour, seasonal". A permanent limit carries none.

A variable sign that lists several speeds draws an empty red circle. The register only stores the highest of those speeds, so the circle does not show it, and the app does not count "over" against it. VoiceOver reads "Variable speed limit, obey the posted signs". A school zone, or any variable record with one lower speed, still shows its number. The empty circle is not the open-road diagonal and not the grey dash.

The speed readout also lost the gap between the digits and "km/h" (the font's line box was far taller than its digits). Checked in the simulator on the drive screen and on the Lock Screen after a clean install.

A Live Activity survives the app being killed. The app now ends every activity it owns before starting one and when a drive ends, so relaunching mid-drive gives one card, not two. If the app relaunches and doesn't resume a drive (Lock Screen off, or no location access), a leftover card stays until the next drive.

## Where the register credit sits

On the drive screen the "Data from Waka Kotahi's National Speed Limit Register" line sits at the bottom, directly above "Speed limits checked today, 9:41 pm", in both orientations, so where the data comes from and how fresh it is read together. The road name under the sign stands on its own while a limit is showing. The Lock Screen card does not repeat the credit.

## Top bar

GPS status on the left; on the right, "End drive" (while driving) and the settings icon. The info icon is gone: "About the data" is a row in Settings, so About is two taps away rather than one. The register credit stays on screen at the bottom.
