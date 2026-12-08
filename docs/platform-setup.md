# Platform Setup

This repository is already configured for both platforms. This page explains
what was changed and why, so you can reproduce it in another project or fix a
broken setup.

## Android

### Minimum requirements

- `minSdk` 24 (Android 7.0), required by `flutter_local_notifications` 21+.
- `compileSdk` 37, required by `flutter_local_notifications` 23 and
  `permission_handler_android` 14.
- Android Gradle Plugin 9.5.3 (see `android/settings.gradle.kts`) with Gradle
  9.9.3 and JDK 17 or newer.

### Built-in Kotlin (AGP 9)

AGP 9 compiles Kotlin itself, so the project does not apply the
`kotlin-android` (`org.jetbrains.kotlin.android`) plugin anywhere.
`android/gradle.properties` turns built-in Kotlin on and keeps the legacy DSL
that Flutter's Gradle plugin still uses:

```properties
android.newDsl=false
android.builtInKotlin=true
```

The Kotlin JVM target is set with the top-level `kotlin` block in
`android/app/build.gradle.kts` instead of `android.kotlinOptions`:

```kotlin
kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}
```

`android.builtInKotlin=true` needs Flutter 3.47 or newer, and every Android
plugin the app uses must already be on built-in Kotlin. If you add a plugin
that still applies `kotlin-android`, set `android.builtInKotlin=false` until
it is updated. See Flutter's
[migrate to built-in Kotlin](https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin)
guide.

### Core library desugaring

`flutter_local_notifications` uses Java 8+ time APIs for scheduling.
`android/app/build.gradle.kts` enables desugaring:

```kotlin
android {
    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
```

### Android 13+ (API 33): `POST_NOTIFICATIONS`

From Android 13, apps must ask for a **runtime permission** before posting
notifications.

1. The manifest declares it:

   ```xml
   <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
   ```

2. At startup the app calls `NotificationService.requestPermission()`, which
   uses `permission_handler` (`Permission.notification.request()`).
3. If the user denies it, the Compose tab shows a banner with a button that
   asks again or opens the system settings.

On Android 12 and lower, the permission is granted at install time.

### Notification channels

Since Android 8 (API 26), every notification belongs to a **channel**. A
channel's importance and sound are **locked after creation**, and only the user
can change them later. The simulator creates one channel for each combination
of priority and sound:

| Channel ID | Importance | Sound |
| --- | --- | --- |
| `pns_low_sound` / `pns_low_silent` | Low | Never plays (Android rule) |
| `pns_default_sound` / `pns_default_silent` | Default | On / off |
| `pns_high_sound` / `pns_high_silent` | High (heads-up) | On / off |
| `pns_max_sound` / `pns_max_silent` | Max (heads-up) | On / off |

To reset channel settings while developing, uninstall the app or clear its
data.

### Scheduling (exact alarms)

```xml
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />

<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED" />
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED" />
        <action android:name="android.intent.action.QUICKBOOT_POWERON" />
        <action android:name="com.htc.intent.action.QUICKBOOT_POWERON" />
    </intent-filter>
</receiver>
```

From Android 14, `SCHEDULE_EXACT_ALARM` is **denied by default** for newly
installed apps. When you schedule, the simulator checks whether exact alarms
are allowed:

- **Allowed:** `AndroidScheduleMode.exactAllowWhileIdle`.
- **Not allowed:** the app asks once through `permission_handler`
  (`Permission.scheduleExactAlarm`), which opens *Alarms and reminders*. If it
  is still not allowed, it falls back to `inexactAllowWhileIdle` and logs that
  delivery may be late.

### Action buttons

```xml
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ActionBroadcastReceiver" />
```

Without this receiver, buttons that do not open the app (`dismiss`, `custom`,
inline reply, progress **Cancel**) do nothing.

### Other permissions

- `VIBRATE`: vibration for default and higher importance.
- `INTERNET`: downloading notification images (already present in debug
  builds; declared for release).

### Notification icon

The app uses `@mipmap/ic_launcher` as the small icon. For production, add a
white, transparent icon (for example `res/drawable/ic_stat_notification.png`)
and pass it to `AndroidInitializationSettings`. Android renders the small icon
as a single-color silhouette.

## iOS

### Minimum requirements

- iOS 13.0 (`ios/Podfile` sets `platform :ios, '13.0'`).
- Xcode 16+, CocoaPods.

### AppDelegate

`ios/Runner/AppDelegate.swift`:

```swift
import Flutter
import UIKit
import flutter_local_notifications

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Lets the background isolate (used by non-foreground actions) access plugins.
    FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    // Lets the app show and respond to notifications while in the foreground.
    UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

### Permission request

iOS asks the user once. The app initializes the plugin **without**
requesting permissions, then calls `requestPermissions(alert: true, badge:
true, sound: true)` when the app starts. If the user declines, iOS never asks
again. The user must enable notifications in **Settings → Push Notification
Simulator → Notifications**. The in-app banner links there.

`permission_handler` is configured in `ios/Podfile` so it can also check
notification status:

```ruby
post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    target.build_configurations.each do |config|
      config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] ||= [
        '$(inherited)',
        'PERMISSION_NOTIFICATIONS=1',
      ]
    end
  end
end
```

### Capabilities

| Capability | Needed? | Why |
| --- | --- | --- |
| Push Notifications | **No** | Only needed for *remote* pushes (APNs/FCM). Local notifications work without it. Add it if you implement an FCM `NotificationService`. |
| Background Modes → Remote notifications | No | Same reason. |
| Time Sensitive Notifications | Optional | Used by the `max` priority (`InterruptionLevel.timeSensitive`). Without it, iOS treats the notification as *active*. |

### Info.plist

Local notifications need no usage-description keys. The display name is set
with `CFBundleDisplayName = Push Notification Simulator`.

## Troubleshooting

| Symptom | Cause and fix |
| --- | --- |
| Nothing appears on Android 13+ | Permission denied. Grant it in **Settings → Apps → Push Notification Simulator → Notifications**, or tap the banner in the app. |
| No heads-up banner on Android | Priority is `low` or `default`. Use `high` or `max`. The user may also have lowered the channel importance; clear app data to reset channels. |
| No sound | The sound switch is off, priority is `low`, or the device is in silent or Do Not Disturb mode. |
| Scheduled notification is late on Android | Exact alarms are not allowed. Enable **Alarms and reminders** for the app. Battery optimization can also delay it. |
| Action buttons do nothing on Android | `ActionBroadcastReceiver` is missing from the manifest. |
| Background action not logged | The app process was killed. History is in memory, so only events while the app is alive are logged. |
| No buttons on iOS | Long-press or swipe down on the notification. Buttons are hidden in the collapsed banner. |
| Notifications not shown in the iOS foreground | The `UNUserNotificationCenter` delegate line is missing from `AppDelegate.swift`. |
| Image missing | The URL is not https, is unreachable, or is larger than 5 MB. Check the `failed`/warning entry in History. |
| `flutter_local_notifications` build error about desugaring | Desugaring is not enabled. See above. |
| `MissingPluginException` in a background action on iOS | `setPluginRegistrantCallback` is missing from `AppDelegate.swift`. |
| iOS build fails after changing the Podfile | Run `cd ios && pod install --repo-update`. |
