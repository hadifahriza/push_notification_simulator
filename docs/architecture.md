# Architecture

This document explains how the Push Notification Simulator is organized, how
data moves from the form to the system notification, and why some technical
choices were made.

## Goals

1. **Keep business logic out of widgets.** Widgets render state and forward
   user input. Everything else lives in controllers, domain classes or
   services.
2. **Make the notification engine replaceable.** The app talks to an abstract
   `NotificationService`. Today it is backed by local notifications. Tomorrow
   it could be FCM, or a fake in tests.
3. **Use immutable models.** Every model is immutable, implements value
   equality and provides `copyWith`.

## Layers

The code is organized **feature first**. Each feature folder contains the
layers it needs:

```
features/<feature>/
├── domain/        # Pure Dart: models, rules, interfaces. No Flutter widgets.
├── data/          # Concrete data sources and repositories.
└── presentation/  # Riverpod controllers and widgets.
```

Shared code lives outside the features:

| Folder | Responsibility |
| --- | --- |
| `lib/app/` | Bootstrap (service initialization, provider overrides), `MaterialApp`, themes and the navigation shell. |
| `lib/core/` | Cross-cutting code: `strings.dart` (all UI text), `constants.dart` (limits and IDs), `validators.dart` (pure field validators), `json_utils.dart`, `errors.dart`. |
| `lib/services/` | The `NotificationService` interface, its local implementation, the `NotificationSimulator` orchestrator, the image loader and the service providers. |

### Domain layer

- `notification_form/domain/models/`: `NotificationRequest`,
  `NotificationOption`, `ProgressConfig`, `AdvancedConfig` and the enums
  `NotificationType`, `NotificationPriority`, `OptionActionType`,
  `ProgressMode` and `AdvancedSubType`. Notification types are an **enum**
  with a stable `id` (`normal`, `with_options`, …) that matches the spec.
- `NotificationDraft`: the raw, possibly invalid form state. Numeric fields
  are kept as strings, so the user can type freely and validation can report
  precise errors.
- `DraftValidator`: turns a draft into a map of `field key → error message`.
  It composes the single-field validators from `core/validators.dart` and adds
  cross-field rules (unique action IDs, required sub-type fields).
- `NotificationRequestFactory`: converts a **valid** draft into an immutable
  `NotificationRequest`, with a generated UUID, the timestamps and the
  resolved schedule.
- `notification_history/domain/`: `NotificationLogEntry`, `NotificationStatus`,
  `HistoryRecord`, `HistoryState`, and the `HistoryRepository`,
  `HistoryRecorder` and `ProgressTracker` interfaces.
- `notification_preview/domain/`: `NotificationPreviewData`, a view model
  derived from the draft.

### Data layer

- `notification_history/data/InMemoryHistoryRepository`: stores history for
  the lifetime of the process. Swapping in a persistent repository (for
  example `sqflite` or `drift`) only means implementing `HistoryRepository`.
- `notification_form/data/SampleDrafts`: ready-made example drafts for each
  type (the **Load example** menu).

### Presentation layer

All state uses **Riverpod `Notifier`s**. No other state management approach
is used.

| Provider | Type | Purpose |
| --- | --- | --- |
| `notificationFormControllerProvider` | `NotifierProvider<NotificationFormController, NotificationFormState>` | Draft, validation errors, submit state. |
| `historyControllerProvider` | `NotifierProvider<HistoryController, HistoryState>` | History records and log entries. Implements `HistoryRecorder`. |
| `activeProgressProvider` | `NotifierProvider<ActiveProgressController, Map<String, ProgressSnapshot>>` | Live progress of running notifications. Implements `ProgressTracker`. |
| `settingsControllerProvider` | `NotifierProvider<SettingsController, AppSettings>` | Theme mode. |
| `notificationServiceProvider` | `Provider<NotificationService>` | Overridden at bootstrap with the initialized `LocalNotificationService`. |
| `notificationSimulatorProvider` | `Provider<NotificationSimulator>` | The orchestrator. It is disposed with the provider container. |

Widgets use `ref.watch` to render and call controller methods in callbacks.
Simple UI-only state (such as the Android/iOS toggle in the preview) stays in
the widget.

## Data flow: from form input to the notification

```mermaid
sequenceDiagram
    participant U as User
    participant W as Form widgets
    participant C as NotificationFormController
    participant V as DraftValidator
    participant F as NotificationRequestFactory
    participant S as NotificationSimulator
    participant N as NotificationService
    participant H as HistoryController
    participant OS as Android / iOS

    U->>W: types into fields
    W->>C: updateDraft(...)
    C-->>W: new state (preview also re-renders)
    U->>W: taps Send Now / Schedule
    W->>C: submit(schedule: bool)
    C->>V: validate(draft)
    alt has errors
        V-->>C: errors
        C-->>W: errors shown below fields
    else valid
        C->>F: create(draft)
        F-->>C: NotificationRequest
        C->>S: send(request)
        S->>H: recordRequest + "sent"/"scheduled" entry
        S->>N: show / schedule / updateProgress
        N->>OS: flutter_local_notifications
    end
    OS-->>N: tap / action / reply
    N-->>S: NotificationInteraction (stream)
    S->>H: "tapped" / "action pressed" / "replied" entry
```

1. Every keystroke updates the immutable `NotificationDraft` in
   `NotificationFormController`. The Preview tab watches the same provider, so
   it updates in real time.
2. On submit, the controller runs `DraftValidator`. If there are errors, they
   are stored in state and each field shows its message in `errorText`.
3. A valid draft is converted by `NotificationRequestFactory` into a
   `NotificationRequest`.
4. `NotificationSimulator.send` records the request in history and decides
   what to do:
   - **future `scheduledAt`**: `NotificationService.schedule`, or an in-app
     timer for progress notifications. A *scheduled* entry is logged.
   - **progress type**: starts a periodic timer that calls
     `NotificationService.updateProgress` until 100%, then logs *completed*.
   - **otherwise**: `NotificationService.show` and a *sent* entry is logged.
5. User interactions come back through `NotificationService.interactions`. The
   simulator maps them to log entries. For example, a `dismiss` action also
   cancels the notification, and the progress **Cancel** action stops the
   timer.

## NotificationService

```dart
abstract interface class NotificationService {
  Future<void> initialize();
  Future<bool> requestPermission();
  Future<bool> isPermissionGranted();
  Future<bool> openSettings();
  Stream<NotificationInteraction> get interactions;
  Future<NotificationInteraction?> getLaunchInteraction();
  Future<DeliveryReport> show(NotificationRequest request);
  Future<DeliveryReport> schedule(NotificationRequest request);
  Future<void> updateProgress(NotificationRequest request, ProgressUpdate update);
  Future<void> cancel(String notificationId);
  Future<void> cancelAll();
  Future<void> dispose();
}
```

- It works only with **domain types** (`NotificationRequest`,
  `ProgressUpdate`, `DeliveryReport`, `NotificationInteraction`). No plugin
  types leak out.
- Notification IDs are the request UUIDs. Each implementation maps them to
  whatever the platform needs (integers for `flutter_local_notifications`).
- `interactions` is a broadcast stream of a **sealed** class with four cases:
  `NotificationTapped`, `NotificationActionPressed`, `NotificationReplied` and
  `ProgressCancelRequested`. The simulator handles them with an exhaustive
  `switch`.
- `DeliveryReport` carries non-fatal warnings (for example a failed image
  download) and, for scheduled notifications, whether the schedule is exact.
  Fatal errors are thrown as `NotificationException`.

### LocalNotificationService

The default implementation, built on `flutter_local_notifications`.

- **Initialization**: loads the time zone database, registers a
  `ReceivePort` with `IsolateNameServer`, initializes the plugin with Android
  and Darwin settings, and creates the Android notification channels.
- **Channels (Android)**: importance and sound are fixed once a channel exists,
  so there is one channel per `priority × sound` combination
  (`pns_high_sound`, `pns_low_silent`, …).
- **Action buttons**: Android actions are built per notification. iOS needs
  *categories* registered before a notification uses them, so the service
  creates one category per notification (`pns_cat_<id>`) and re-registers the
  category set by calling `initialize` again. Only the 30 most recent
  categories are kept.
- **Background actions**: actions that do not open the app (`dismiss`,
  `custom`, inline reply, progress cancel) run in a background isolate. The
  top-level `onBackgroundNotificationResponse` forwards them to the main
  isolate through `IsolateNameServer`, so they reach the same `interactions`
  stream and get logged.
- **Images**: `ImageLoader` downloads the https image (10 second timeout, 5 MB
  limit). Android receives the bytes as a `ByteArrayAndroidBitmap`. iOS
  receives a temporary file used as an attachment. If the download fails, the
  notification is still sent without the image, and the failure is logged.
- **Scheduling**: `zonedSchedule` with a UTC `TZDateTime` (an absolute
  instant, so the device time zone name is not needed). On Android, exact
  alarms are used when allowed, otherwise `inexactAllowWhileIdle`. The result
  is reported back in the `DeliveryReport`, so the history can show it.
- **Progress**: Android uses `showProgress`, `maxProgress: 100`,
  `onlyAlertOnce` and an ongoing notification with a **Cancel** action. iOS
  writes the percentage into the body and only alerts on the first and last
  update.

### Replacing the engine (for example with FCM)

1. Create `FcmNotificationService implements NotificationService`.
2. Map FCM `RemoteMessage` events to `NotificationInteraction`.
3. Override `notificationServiceProvider` in `lib/app/bootstrap.dart`.

The form, preview, history and simulator do not change.

### Testing

`test/` contains a `FakeNotificationService` that records calls and lets
tests emit interactions. The simulator, form controller and widget tests use
it through a provider override.

## Technical decisions

| Decision | Reasoning |
| --- | --- |
| Riverpod `Notifier` (no code generation) | The spec requires Riverpod. The plain `Notifier` API avoids a `build_runner` step and keeps the project easy to clone and run. |
| Hand-written `==`, `hashCode` and `copyWith` | Avoids `freezed` and code generation for a small number of models. |
| Draft model with string numbers | Users can type freely, and the validator gives precise messages ("must be a whole number" vs "must be between 1 and 3600"). |
| `Send Now` ignores the delay | Lets users keep a delay configured but still fire immediately. `Schedule` appears only when a delay or schedule is set. With the *scheduled* sub-type only `Schedule` is shown, because sending a "scheduled" notification immediately would be confusing. |
| One `ScaffoldMessenger` per tab | Snack bars appear above the tab's own bottom bar (the send buttons) instead of covering it. |
| One Android channel per priority and sound | Channel importance and sound cannot change after creation on Android 8+. |
| Runtime iOS categories | Button labels are user-defined, so categories cannot be fixed at startup. |
| `IsolateNameServer` bridge | The only way to get background action callbacks into the in-memory log without a persistent store. |
| In-memory history | The spec asks for history while the app is running. The repository interface allows persistence later. |
| `permission_handler` on Android, plugin API on iOS | `permission_handler` covers `POST_NOTIFICATIONS` and the exact alarm permission on Android. On iOS the plugin's own `requestPermissions` asks for alert, badge and sound in one prompt. |
| UTC scheduling | Avoids an extra dependency to read the device time zone name. A `DateTime` instant is the same in any zone. |
| App version in `AppConstants` | Avoids adding `package_info_plus`. Keep it in sync with `pubspec.yaml`. |
