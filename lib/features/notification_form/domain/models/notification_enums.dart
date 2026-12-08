import '../../../../core/strings.dart';

/// The kind of notification being simulated.
enum NotificationType {
  /// A standard notification with title, optional subtitle and body.
  normal('normal', Strings.typeNormal, Strings.typeNormalDescription),

  /// A notification with 1 to 3 action buttons.
  withOptions(
    'with_options',
    Strings.typeWithOptions,
    Strings.typeWithOptionsDescription,
  ),

  /// A notification with a progress bar driven by an estimated duration.
  withProgress(
    'with_progress',
    Strings.typeWithProgress,
    Strings.typeWithProgressDescription,
  ),

  /// A notification that combines one or more [AdvancedSubType]s.
  advanced('advanced', Strings.typeAdvanced, Strings.typeAdvancedDescription);

  const NotificationType(this.id, this.label, this.description);

  /// Stable identifier, as used in payloads and documentation.
  final String id;

  /// Display name for the UI.
  final String label;

  /// Short description for the UI.
  final String description;

  /// Returns the type whose [id] equals [id], or `null` when none matches.
  static NotificationType? fromId(String? id) {
    for (final type in values) {
      if (type.id == id) return type;
    }
    return null;
  }
}

/// How intrusive a notification is.
///
/// Maps to channel importance on Android and to the interruption level on
/// iOS.
enum NotificationPriority {
  /// Shown silently in the shade.
  low('low', Strings.priorityLow),

  /// Standard behavior.
  normal('default', Strings.priorityDefault),

  /// Heads-up banner on Android.
  high('high', Strings.priorityHigh),

  /// Highest priority. Time-sensitive on iOS when the capability is enabled.
  max('max', Strings.priorityMax);

  const NotificationPriority(this.id, this.label);

  /// Stable identifier (`low`, `default`, `high`, `max`).
  final String id;

  /// Display name for the UI.
  final String label;
}

/// What an action button does when pressed.
enum OptionActionType {
  /// Opens the app in the foreground.
  openApp('open_app', Strings.actionOpenApp),

  /// Dismisses the notification without opening the app.
  dismiss('dismiss', Strings.actionDismiss),

  /// Runs a custom handler in the background without opening the app.
  custom('custom', Strings.actionCustom);

  const OptionActionType(this.id, this.label);

  /// Stable identifier (`open_app`, `dismiss`, `custom`).
  final String id;

  /// Display name for the UI.
  final String label;
}

/// How progress is displayed.
enum ProgressMode {
  /// A bar with a known percentage.
  determinate('determinate', Strings.progressDeterminate),

  /// An animated bar without a percentage.
  indeterminate('indeterminate', Strings.progressIndeterminate);

  const ProgressMode(this.id, this.label);

  /// Stable identifier (`determinate`, `indeterminate`).
  final String id;

  /// Display name for the UI.
  final String label;
}

/// Features that can be combined in an [NotificationType.advanced]
/// notification.
enum AdvancedSubType {
  /// A large image loaded from an https URL.
  bigPicture('big_picture', Strings.subTypeBigPicture),

  /// A reply action with a text input.
  inlineReply('inline_reply', Strings.subTypeInlineReply),

  /// Long text shown when the notification is expanded.
  expandableText('expandable_text', Strings.subTypeExpandableText),

  /// Delivered at a future date and time.
  scheduled('scheduled', Strings.subTypeScheduled),

  /// Several notifications grouped in one thread.
  grouped('grouped', Strings.subTypeGrouped),

  /// Carries an extra JSON payload that is shown and logged on tap.
  customPayload('custom_payload', Strings.subTypeCustomPayload);

  const AdvancedSubType(this.id, this.label);

  /// Stable identifier, for example `big_picture`.
  final String id;

  /// Display name for the UI.
  final String label;
}
