/// Application-wide constants: limits, identifiers and defaults.
///
/// Validation limits live here so the validators, the form and the
/// documentation stay in sync.
abstract final class AppConstants {
  /// Current app version. Keep in sync with `version` in `pubspec.yaml`.
  static const String appVersion = '0.1.0';

  /// Maximum title length.
  static const int titleMaxLength = 60;

  /// Maximum subtitle length.
  static const int subtitleMaxLength = 80;

  /// Maximum body length.
  static const int bodyMaxLength = 240;

  /// Minimum delay before delivery, in seconds.
  static const int delayMinSeconds = 0;

  /// Maximum delay before delivery, in seconds.
  static const int delayMaxSeconds = 300;

  /// Minimum number of action buttons for a `with_options` notification.
  static const int minOptions = 1;

  /// Maximum number of action buttons for a `with_options` notification.
  static const int maxOptions = 3;

  /// Maximum length of an action button label.
  static const int optionLabelMaxLength = 20;

  /// Maximum length of an action identifier.
  static const int actionIdMaxLength = 30;

  /// Prefix reserved for action identifiers used internally by the app.
  static const String reservedActionPrefix = 'pns_';

  /// Minimum estimated progress duration, in seconds.
  static const int progressMinSeconds = 1;

  /// Maximum estimated progress duration, in seconds.
  static const int progressMaxSeconds = 3600;

  /// Default progress update interval, in milliseconds.
  static const int progressDefaultIntervalMs = 500;

  /// Minimum progress update interval, in milliseconds.
  static const int progressMinIntervalMs = 200;

  /// Maximum progress update interval, in milliseconds.
  static const int progressMaxIntervalMs = 10000;

  /// Maximum length of the progress completion text.
  static const int completionTextMaxLength = 120;

  /// Maximum length of the expanded (big text) content.
  static const int expandedTextMaxLength = 1000;

  /// Maximum length of a group key.
  static const int groupKeyMaxLength = 40;

  /// Minimum number of notifications posted for a grouped notification.
  static const int groupMinCount = 2;

  /// Maximum number of notifications posted for a grouped notification.
  static const int groupMaxCount = 5;

  /// Default number of notifications posted for a grouped notification.
  static const int groupDefaultCount = 3;

  /// Maximum size of a downloaded notification image, in bytes.
  static const int imageMaxBytes = 5 * 1024 * 1024;

  /// Timeout for downloading a notification image.
  static const Duration imageDownloadTimeout = Duration(seconds: 10);

  /// Maximum number of runtime iOS notification categories kept registered.
  static const int maxDarwinCategories = 30;
}

/// Identifiers used internally for notification actions and channels.
abstract final class NotificationIds {
  /// Action identifier of the inline reply action.
  static const String inlineReplyAction = 'pns_inline_reply';

  /// Action identifier of the cancel action on progress notifications.
  static const String cancelProgressAction = 'pns_cancel_progress';

  /// iOS category identifier used by running progress notifications.
  static const String progressCategory = 'pns_progress';

  /// Prefix of runtime iOS categories created per notification.
  static const String categoryPrefix = 'pns_cat_';

  /// Name under which the main isolate registers its action port.
  static const String actionPortName = 'pns_notification_action_port';

  /// Payload key holding the notification UUID.
  static const String payloadIdKey = 'notificationId';

  /// Payload key holding the additional info map.
  static const String payloadAdditionalInfoKey = 'additionalInfo';

  /// Payload key holding the custom JSON payload.
  static const String payloadCustomKey = 'customPayload';

  /// Payload key holding the notification type identifier.
  static const String payloadTypeKey = 'type';
}
