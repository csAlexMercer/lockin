# lockedin

LockedIn is a local-first Flutter productivity tracker that helps users review their day in fixed time slabs, build consistency, and monitor growth over time.

## Features

- Guided onboarding for name, waking hours, slab duration, and notification frequency.
- Waking-day aware slab tracking (supports schedules that cross midnight, such as 10:00 AM to 1:00 AM).
- Slab logging with productivity score and comments.
- Daily slab grid for both current and previous waking day.
- Growth analytics views for last 7 days and last 30 days.
- Local persistence with Isar for fast offline-first usage.
- Configurable local notifications with exact-alarm support on Android.

## Tech Stack

- Flutter + Dart
- Riverpod (state management)
- Isar (local database)
- flutter_local_notifications + timezone (scheduled reminders)
- permission_handler (notification and alarm permissions)
- fl_chart (growth charts)

## Project Structure

```text
lib/
	main.dart                      # app startup + routing gate
	models/                        # Isar data models
	providers/                     # Riverpod notifiers/providers
	screens/
		onboarding/                  # first-run setup flow
		home/                        # log/view slabs
		growth/                      # growth charts and trends
		settings/                    # profile and configuration
	services/
		notification_service.dart    # scheduling + permissions
	utils/                         # constants/time helpers/calculations
	widgets/                       # reusable UI widgets
```

## Getting Started

### Prerequisites

- Flutter SDK (stable)
- Dart SDK (comes with Flutter)
- Android Studio / VS Code
- Android SDK (for Android builds)

### Install Dependencies

```bash
flutter pub get
```

### Generate Isar Code

Run this after changing model files:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Run the App

```bash
flutter run
```

### Build APK (Debug)

```bash
flutter build apk --debug
```

## Notifications and Android Exact Alarms

This app supports exact notification scheduling for more reliable reminder timing on Android.

- If Alarms and reminders is granted, notifications are scheduled with exact alarms.
- If disabled by the user/device policy, Android falls back to inexact alarms and reminders may drift by a few minutes.

The app requests notification permission and exact alarm capability during scheduling.

## Development Notes

- The app routes users to onboarding until settings are created.
- Waking-day logic is used instead of midnight-based day boundaries to keep slab grouping correct for overnight schedules.
- Settings changes (waking hours, slab duration, notification frequency) can affect how slab views are interpreted.

## Troubleshooting

### Notifications are delayed

1. Check app notification permission is enabled.
2. On Android, enable Alarms and reminders for the app.
3. Disable aggressive battery optimization for the app on OEM ROMs.

### Build runner errors

```bash
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```
