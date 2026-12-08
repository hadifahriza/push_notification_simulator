# Push Notification Simulator

![Flutter](https://img.shields.io/badge/Flutter-3.50%2B-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.10%2B-0175C2?logo=dart)
![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20iOS-lightgrey)
![License](https://img.shields.io/badge/license-MIT-green)

A Flutter app that lets you compose push notifications and fire them on your
own Android or iOS device, so you can see exactly how they look and behave.
No server, no Firebase project and no API keys needed.

---

## Overview

**What it does:** you fill in a form (title, body, buttons, progress, images
and so on), preview the result in the app, then send it. The app shows it as a
real system notification on the device. Every interaction, such as a tap, a
button press, an inline reply, a completed or cancelled progress run, is
recorded in an in-app history log.

**Who it is for:**

- **Developers** who want to check how a payload will render before writing
  backend code.
- **Designers** who want to try copy length, images and button labels on a
  real device.
- **Product and QA teams** who need repeatable demos of notification flows.

## Project purpose

Testing push notifications usually means setting up Firebase Cloud Messaging
(FCM) or APNs, registering device tokens and sending messages from a server or
console. That is slow when all you want to see is how a notification looks.

This project **simulates** push notifications with *local* notifications
([`flutter_local_notifications`](https://pub.dev/packages/flutter_local_notifications)).
The device renders them with the same system UI a remote push would use. The
notification engine sits behind an abstract `NotificationService` interface, so
you can later swap it for an FCM-backed implementation without changing the UI.

## Main features

| Feature | Description |
| --- | --- |
| Normal notification | Title, optional subtitle, body and optional image. Taps are logged. |
| Notification with options | 1 to 3 action buttons (`open_app`, `dismiss`, `custom`). The pressed button is logged. |
| Progress notification | A progress bar that goes from 0 to 100% over an estimated duration, then shows a completion text. It can be cancelled. |
| Advanced notification | Big picture, inline reply, expandable text, scheduled, grouped and custom JSON payload. These sub-types can be combined. |
| Live preview | A preview that updates as you type, in Android or iOS style. |
| Scheduling | Delay of 0 to 300 seconds, or an exact date and time with the *scheduled* sub-type. |
| Additional info | Key/value pairs or a raw JSON editor with syntax validation, attached to the payload. |
| History and log | Every notification with its status and timestamped events. The log can be cleared. |
| Settings | Light, dark or system theme, history reset and app version. |
| Validation | Clear error messages under each invalid field. Nothing invalid is sent. |

## Screenshots

> Screenshots are stored in [`docs/screenshots`](docs/screenshots). Replace the
> placeholders with real captures from your device.

| Compose form | Live preview | History and log | Settings |
| --- | --- | --- | --- |
| ![Compose form](docs/screenshots/form.png) | ![Live preview](docs/screenshots/preview.png) | ![History](docs/screenshots/history.png) | ![Settings](docs/screenshots/settings.png) |
| *Choose a type and fill in the fields that apply to it.* | *See the notification before you send it.* | *Track sent, tapped, action and progress events.* | *Theme, history reset and version.* |

| Android progress notification | iOS action buttons |
| --- | --- |
| ![Android progress](docs/screenshots/android-progress.png) | ![iOS actions](docs/screenshots/ios-actions.png) |
| *Native progress bar with a Cancel action.* | *Long-press the notification to show its buttons.* |

## Prerequisites

| Requirement | Version |
| --- | --- |
| Flutter | 3.50.2 or newer (stable channel) |
| Dart | 3.14.2 or newer (ships with Flutter) |
| Android | Android Studio with SDK 37 and JDK 17 or newer, a device or emulator running Android 7.0 (API 24) or newer |
| iOS | macOS with Xcode 16 or newer, CocoaPods, a device or simulator running iOS 13 or newer |

Check your setup with:

```bash
flutter doctor
```

> The iOS Simulator shows local notifications. A physical device is still the
> best way to check sounds, images and inline replies.

## Installation and running

```bash
# 1. Clone the repository
git clone <your-fork-url> push_notification_simulator
cd push_notification_simulator

# 2. Fetch dependencies
flutter pub get

# 3. List available devices
flutter devices

# 4. Run on a device or emulator
flutter run              # picks the only device, or asks you to choose
flutter run -d <device>  # run on a specific device
```

On first launch the app asks for notification permission. If you deny it,
grant it later from the system settings. See
[docs/platform-setup.md](docs/platform-setup.md).

Run the checks:

```bash
dart format .
flutter analyze
flutter test
```

## Usage guide

The app has four tabs: **Compose**, **Preview**, **History** and **Settings**.

### Common fields (all types)

| Field | Required | Rules | What it does |
| --- | --- | --- | --- |
| Notification type | Yes | `normal`, `with_options`, `with_progress`, `advanced` | Chooses which extra fields appear. |
| Title | Yes | 1 to 60 characters, not only whitespace | Bold first line of the notification. |
| Subtitle | No | Up to 80 characters | Android: sub-text in the header. iOS: subtitle line. |
| Body | Yes | 1 to 240 characters | Main message text. |
| Additional info | No | Key/value pairs, or a JSON **object** in JSON mode | Added to the notification payload and logged when the notification is tapped. |
| Delay (seconds) | No | 0 to 300, default 0 | Above 0, the **Schedule** button appears and the notification is delivered after the delay. |
| Sound | No | On by default | Plays the default notification sound. |
| Priority | No | `low`, `default`, `high`, `max` | Android: channel importance (heads-up for high and max). iOS: interruption level. |

**Send Now** always delivers immediately and ignores the delay (it is hidden
when the *scheduled* sub-type is selected). **Schedule**
uses the delay (or the date picked for the *scheduled* sub-type).

### Notification types

**Normal**: a standard notification. You can add an optional `https` image
URL, which appears as a thumbnail on Android and an attachment on iOS. Tapping
the notification opens the app and logs a *tapped* event.

**With options**: adds 1 to 3 action buttons. Each button has:

- **Label**: up to 20 characters.
- **Action ID**: unique, lowercase letters and underscores only (for example
  `mark_read`). The `pns_` prefix is reserved.
- **Action type**:
  - `open_app`: brings the app to the foreground and logs the action.
  - `dismiss`: closes the notification and logs the action.
  - `custom`: runs a custom handler in the background without opening the
    app, and logs it.

**With progress**: shows a progress notification.

- **Estimated duration**: 1 to 3600 seconds. The time it takes to go from 0 to
  100%.
- **Progress mode**: `determinate` (shows a percentage) or `indeterminate`
  (shows an animated bar until the duration ends).
- **Update interval**: 200 to 10000 ms, default 500. How often the
  notification is refreshed.
- **Completion text**: the body shown at 100%. Default: *Completed*.

You can cancel a running progress notification from the History tab or with
the **Cancel** button in the notification. A cancelled notification shows a
*cancelled* state.

**Advanced**: pick one or more sub-types:

| Sub-type | Extra fields | Result |
| --- | --- | --- |
| `big_picture` | Image URL (https) | Large image when the notification is expanded. |
| `inline_reply` | None | A **Reply** action with a text box. The reply text is logged. |
| `expandable_text` | Expanded text (up to 1000 characters) | Long text shown when the notification is expanded. |
| `scheduled` | Date and time, or the delay | Delivered at the chosen time. |
| `grouped` | Group key, message count (2 to 5) | Several notifications stacked in one group or thread. |
| `custom_payload` | JSON object | Carried in the payload, shown in the expanded body and logged on tap. |

[docs/notification-types.md](docs/notification-types.md) has detailed examples
and a feature support table for Android and iOS.

### Preview

The **Preview** tab renders the current form in real time. Use the toggle to
switch between Android and iOS styling. Invalid fields are highlighted, so you
can see what still needs fixing.

### History

Each sent notification is listed with its latest status (`scheduled`, `sent`,
`tapped`, `action pressed`, `replied`, `completed`, `cancelled`, `failed`).
Expand an item to see every timestamped event. Running progress notifications
show a live bar and a **Cancel** button. Use **Clear** in the app bar to empty
the log.

## Permission setup

Both platforms are already configured in this repository.
[docs/platform-setup.md](docs/platform-setup.md) has the details.

### Android (`android/app/src/main/AndroidManifest.xml`)

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
<uses-permission android:name="android.permission.VIBRATE" />
<uses-permission android:name="android.permission.INTERNET" />

<application ...>
    <receiver android:exported="false"
        android:name="com.dexterous.flutterlocalnotifications.ActionBroadcastReceiver" />
    <receiver android:exported="false"
        android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
    <receiver android:exported="false"
        android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
        ...
    </receiver>
</application>
```

Core library desugaring is enabled in `android/app/build.gradle.kts`, as
`flutter_local_notifications` requires.

### iOS (`ios/Runner/AppDelegate.swift`, `ios/Podfile`)

- `AppDelegate.swift` sets the `UNUserNotificationCenter` delegate and
  registers plugins for the background action isolate.
- The `Podfile` enables `PERMISSION_NOTIFICATIONS=1` for `permission_handler`.
- No special capability is needed for local notifications. *Time Sensitive
  Notifications* is optional and only used by the `max` priority.

## Project structure

```
lib/
├── main.dart                     # Entry point: calls bootstrap()
├── app/                          # App widget, theme, navigation shell, bootstrap
├── core/                         # Constants, strings, validators, JSON helpers, errors
│   └── strings.dart              # Every UI string in one place
├── features/
│   ├── notification_form/        # Compose form
│   │   ├── domain/               # Models, draft, validator, request factory
│   │   ├── data/                 # Sample drafts ("Load example")
│   │   └── presentation/         # Form controller, screen and field widgets
│   ├── notification_preview/     # Live preview (domain view model and widgets)
│   ├── notification_history/     # Log entries, repository, history and progress controllers
│   └── settings/                 # Theme, reset history, version info
└── services/
    ├── notification_service.dart        # Abstract NotificationService interface
    ├── local_notification_service.dart  # flutter_local_notifications implementation
    ├── notification_simulator.dart      # Orchestrates sending, scheduling, progress and logging
    ├── image_loader.dart                # Downloads https images for notifications
    └── providers.dart                   # Riverpod providers for the services
test/                              # Unit tests (validators, models, simulator) and widget tests
docs/                              # Architecture, notification types, platform setup, screenshots
```

## Architecture

The app uses a **feature-first** layout. Each feature has `presentation`,
`domain` and (where needed) `data` layers. State is managed with
**Riverpod** (`Notifier` and `Provider`) only.

```mermaid
flowchart LR
    A[Form widgets] -- onChanged --> B[NotificationFormController]
    B -- draft --> P[Preview]
    B -- validate --> V[DraftValidator]
    B -- build --> F[NotificationRequestFactory]
    F -- NotificationRequest --> S[NotificationSimulator]
    S -- show / schedule / updateProgress --> N[[NotificationService]]
    N -. implements .- L[LocalNotificationService]
    L --> OS[(Android / iOS)]
    OS -- tap / action / reply --> L
    L -- interactions stream --> S
    S -- log entries --> H[HistoryController]
    H --> HS[History screen]
```

[docs/architecture.md](docs/architecture.md) covers each layer and the design
decisions.

## Platform limitations

- **iOS has no native progress bar.** The percentage is written into the body
  and the notification is replaced on each update.
- **iOS action buttons are hidden** until the user long-presses or expands the
  notification. Action categories are registered at runtime.
- **Android 13+** requires the `POST_NOTIFICATIONS` runtime permission. Without
  it, nothing appears.
- **Exact scheduling on Android 12+** needs the *Alarms and reminders*
  permission. Without it the app falls back to inexact scheduling, which may
  arrive a few minutes late.
- **Big picture and expandable text** both use the Android expanded style. If
  both are selected, the big picture wins on Android.
- **History is in memory.** It is cleared when the app process ends. Events
  that happen while the app is killed (for example a `custom` action) are not
  recorded.
- **Delayed progress notifications** rely on an in-app timer, so the app must
  keep running until the delay ends.
- **Low priority on Android** never plays a sound, whatever the sound switch
  says.

## Roadmap

- [ ] Persist history with a local database.
- [ ] Optional FCM implementation of `NotificationService` to receive real
      remote pushes.
- [ ] Import and export notification presets as JSON.
- [ ] Localization (all strings are already in `lib/core/strings.dart`).
- [ ] Rich media (video and audio attachments on iOS).
- [ ] Web and desktop targets.

## Contributing

Contributions are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) for
the fork, branch, commit and pull request workflow, and the code standards
(`dart format` and `flutter analyze` must pass).

## License

Released under the [MIT License](LICENSE).
