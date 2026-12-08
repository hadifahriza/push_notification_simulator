# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- Requires Flutter 3.50.2 or newer (Dart 3.14.2).
- Android builds with Android Gradle Plugin 9.5.3 and Gradle 9.9.3, using
  built-in Kotlin instead of the `kotlin-android` plugin.
- `compileSdk` raised to 37.
- Upgraded `flutter_local_notifications` to 23.0.4, `permission_handler` to
  13.1.1 and `flutter_riverpod` to 3.5.0.
- Material widgets are imported from `package:material_ui` instead of the
  deprecated `package:flutter/material.dart`.

## [0.1.0] - 2026-12-08

### Added

- Compose form with a notification type selector and dynamic fields for
  `normal`, `with_options`, `with_progress` and `advanced` notifications.
- Field validation with inline error messages (title, body, https image URL,
  JSON additional info, action IDs, durations and sub-type fields).
- Additional info editor with key/value and JSON modes.
- Action buttons (`open_app`, `dismiss`, `custom`) with logging of the pressed
  action.
- Progress notifications with determinate and indeterminate modes, configurable
  update interval, completion text and cancellation.
- Advanced sub-types: big picture, inline reply, expandable text, scheduled,
  grouped and custom JSON payload.
- Send Now and Schedule (delay of 0 to 300 seconds or a picked date and time).
- Live preview in Android or iOS style.
- In-memory history and event log with statuses and timestamps, plus a live
  progress bar and cancel button.
- Settings for theme (system, light, dark), history reset and version info.
- `NotificationService` interface with a `flutter_local_notifications`
  implementation.
- Android 13+ notification permission, channels, exact alarm fallback and
  action receivers. iOS AppDelegate and Podfile setup.
- Unit tests for validators, models, the request factory and the simulator,
  and widget tests for the form.
- Documentation: README, architecture, notification types, platform setup,
  contributing guide and this changelog.

[Unreleased]: https://github.com/<owner>/push_notification_simulator/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/<owner>/push_notification_simulator/releases/tag/v0.1.0
