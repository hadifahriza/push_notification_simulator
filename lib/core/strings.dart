import 'constants.dart';

/// Every user-facing string in the app.
///
/// Keeping text in one place makes it easy to review copy and to add
/// localization later. Functions are used for strings with parameters.
abstract final class Strings {
  // ---------------------------------------------------------------------------
  // App and navigation
  // ---------------------------------------------------------------------------

  /// Application name.
  static const String appName = 'Push Notification Simulator';

  /// Bottom navigation label of the form tab.
  static const String navCompose = 'Compose';

  /// Bottom navigation label of the preview tab.
  static const String navPreview = 'Preview';

  /// Bottom navigation label of the history tab.
  static const String navHistory = 'History';

  /// Bottom navigation label of the settings tab.
  static const String navSettings = 'Settings';

  // ---------------------------------------------------------------------------
  // Notification types and enums
  // ---------------------------------------------------------------------------

  /// Display name of the normal type.
  static const String typeNormal = 'Normal';

  /// Display name of the with-options type.
  static const String typeWithOptions = 'With options';

  /// Display name of the with-progress type.
  static const String typeWithProgress = 'With progress';

  /// Display name of the advanced type.
  static const String typeAdvanced = 'Advanced';

  /// Description of the normal type.
  static const String typeNormalDescription =
      'Title, optional subtitle, body and image.';

  /// Description of the with-options type.
  static const String typeWithOptionsDescription =
      'Adds 1 to 3 action buttons.';

  /// Description of the with-progress type.
  static const String typeWithProgressDescription =
      'Progress bar from 0 to 100% over an estimated duration.';

  /// Description of the advanced type.
  static const String typeAdvancedDescription =
      'Big picture, inline reply, expandable text, scheduling, grouping and '
      'custom payloads.';

  /// Priority label: low.
  static const String priorityLow = 'Low';

  /// Priority label: default.
  static const String priorityDefault = 'Default';

  /// Priority label: high.
  static const String priorityHigh = 'High';

  /// Priority label: max.
  static const String priorityMax = 'Max';

  /// Action type label: open app.
  static const String actionOpenApp = 'Open app';

  /// Action type label: dismiss.
  static const String actionDismiss = 'Dismiss';

  /// Action type label: custom.
  static const String actionCustom = 'Custom';

  /// Progress mode label: determinate.
  static const String progressDeterminate = 'Determinate';

  /// Progress mode label: indeterminate.
  static const String progressIndeterminate = 'Indeterminate';

  /// Advanced sub-type label: big picture.
  static const String subTypeBigPicture = 'Big picture';

  /// Advanced sub-type label: inline reply.
  static const String subTypeInlineReply = 'Inline reply';

  /// Advanced sub-type label: expandable text.
  static const String subTypeExpandableText = 'Expandable text';

  /// Advanced sub-type label: scheduled.
  static const String subTypeScheduled = 'Scheduled';

  /// Advanced sub-type label: grouped.
  static const String subTypeGrouped = 'Grouped';

  /// Advanced sub-type label: custom payload.
  static const String subTypeCustomPayload = 'Custom payload';

  // ---------------------------------------------------------------------------
  // Form
  // ---------------------------------------------------------------------------

  /// Title of the compose screen.
  static const String formTitle = 'Compose notification';

  /// Label of the type dropdown.
  static const String fieldType = 'Notification type';

  /// Label of the title field.
  static const String fieldTitle = 'Title';

  /// Label of the subtitle field.
  static const String fieldSubtitle = 'Subtitle (optional)';

  /// Label of the body field.
  static const String fieldBody = 'Body';

  /// Label of the image URL field.
  static const String fieldImageUrl = 'Image URL (https)';

  /// Optional image URL label for normal notifications.
  static const String fieldImageUrlOptional = 'Image URL (https, optional)';

  /// Label of the delay field.
  static const String fieldDelay = 'Delay (seconds)';

  /// Helper text of the delay field.
  static const String fieldDelayHelper =
      '${AppConstants.delayMinSeconds} to ${AppConstants.delayMaxSeconds}. '
      'Above 0 shows the Schedule button.';

  /// Label of the sound switch.
  static const String fieldSound = 'Sound';

  /// Subtitle of the sound switch.
  static const String fieldSoundHelper = 'Play the default notification sound';

  /// Label of the priority dropdown.
  static const String fieldPriority = 'Priority';

  /// Section header: general.
  static const String sectionGeneral = 'Content';

  /// Section header: delivery.
  static const String sectionDelivery = 'Delivery';

  /// Section header: additional info.
  static const String sectionAdditionalInfo = 'Additional info';

  /// Section header: action buttons.
  static const String sectionOptions = 'Action buttons';

  /// Section header: progress.
  static const String sectionProgress = 'Progress';

  /// Section header: advanced.
  static const String sectionAdvanced = 'Advanced features';

  /// Label of an option's label field.
  static const String fieldOptionLabel = 'Label';

  /// Label of an option's action ID field.
  static const String fieldOptionActionId = 'Action ID';

  /// Helper of an option's action ID field.
  static const String fieldOptionActionIdHelper =
      'Lowercase letters and underscores';

  /// Label of an option's action type field.
  static const String fieldOptionActionType = 'Action type';

  /// Button that adds an option.
  static const String addOption = 'Add button';

  /// Tooltip of the remove option button.
  static const String removeOption = 'Remove button';

  /// Title of an option card.
  static String optionNumber(int number) => 'Button $number';

  /// Label of the estimated duration field.
  static const String fieldDuration = 'Estimated duration (seconds)';

  /// Label of the progress mode selector.
  static const String fieldProgressMode = 'Progress mode';

  /// Label of the update interval field.
  static const String fieldUpdateInterval = 'Update interval (ms)';

  /// Label of the completion text field.
  static const String fieldCompletionText = 'Completion text (optional)';

  /// Default completion text.
  static const String defaultCompletionText = 'Completed';

  /// Label of the sub-type selector.
  static const String fieldSubTypes = 'Sub-types (select one or more)';

  /// Label of the scheduled-at picker.
  static const String fieldScheduledAt = 'Scheduled date and time';

  /// Placeholder when no scheduled date is picked.
  static const String fieldScheduledAtEmpty =
      'Not set. Uses the delay instead.';

  /// Button that picks a scheduled date.
  static const String pickDateTime = 'Pick';

  /// Tooltip of the clear scheduled date button.
  static const String clearDateTime = 'Clear';

  /// Label of the group key field.
  static const String fieldGroupKey = 'Group key';

  /// Label of the group count field.
  static const String fieldGroupCount = 'Messages in group';

  /// Label of the expanded text field.
  static const String fieldExpandedText = 'Expanded text (optional)';

  /// Helper of the expanded text field.
  static const String fieldExpandedTextHelper =
      'Long content shown when expanded. Uses the body if empty.';

  /// Label of the custom payload field.
  static const String fieldCustomPayload = 'Custom payload (JSON object)';

  /// Note shown when big picture and expandable text are both selected.
  static const String bigPictureOverridesBigText =
      'On Android, big picture takes precedence over expandable text.';

  /// Key/value mode label.
  static const String additionalInfoKeyValue = 'Key / value';

  /// JSON mode label.
  static const String additionalInfoJson = 'JSON';

  /// Label of a key field.
  static const String fieldKey = 'Key';

  /// Label of a value field.
  static const String fieldValue = 'Value';

  /// Button that adds a key/value pair.
  static const String addPair = 'Add pair';

  /// Tooltip of the remove pair button.
  static const String removePair = 'Remove pair';

  /// Label of the JSON editor.
  static const String fieldJson = 'JSON object';

  /// Button that formats the JSON editor content.
  static const String formatJson = 'Format';

  /// Helper shown under a valid JSON editor.
  static const String jsonValid = 'Valid JSON';

  /// Error when switching to key/value mode with invalid JSON.
  static const String cannotSwitchInvalidJson =
      'Fix the JSON before switching to key/value mode.';

  /// Send now button.
  static const String sendNow = 'Send now';

  /// Schedule button.
  static const String schedule = 'Schedule';

  /// Menu: reset form.
  static const String resetForm = 'Reset form';

  /// Menu: load example.
  static const String loadExample = 'Load example';

  /// Snack bar shown when the form has errors.
  static const String formHasErrors = 'Please fix the highlighted fields.';

  /// Snack bar shown after sending.
  static const String notificationSent = 'Notification sent.';

  /// Snack bar shown after scheduling.
  static String notificationScheduled(String time) =>
      'Notification scheduled for $time.';

  /// Snack bar shown after starting a progress notification.
  static const String progressStarted = 'Progress notification started.';

  /// Snack bar shown when sending fails.
  static String sendFailed(String reason) => 'Could not send: $reason';

  /// Snack bar action that opens the history tab.
  static const String viewHistory = 'History';

  /// Banner text when permission is missing.
  static const String permissionMissing =
      'Notifications are disabled. Nothing will appear on the device until '
      'you allow them.';

  /// Banner button that requests permission.
  static const String permissionGrant = 'Allow';

  /// Banner button that opens the app settings.
  static const String permissionOpenSettings = 'Open settings';

  // ---------------------------------------------------------------------------
  // Validation
  // ---------------------------------------------------------------------------

  /// Error: field is required.
  static const String errorRequired = 'This field is required.';

  /// Error: field contains only whitespace.
  static const String errorBlank = 'Cannot be empty or only spaces.';

  /// Error: field is too long.
  static String errorMaxLength(int max) => 'Must be at most $max characters.';

  /// Error: not a whole number.
  static const String errorNotInteger = 'Must be a whole number.';

  /// Error: number out of range.
  static String errorRange(int min, int max) =>
      'Must be between $min and $max.';

  /// Error: invalid https URL.
  static const String errorHttpsUrl =
      'Must be a valid https URL, for example https://example.com/image.png';

  /// Error: invalid JSON.
  static String errorJson(String detail) => 'Invalid JSON: $detail';

  /// Error: action ID format.
  static const String errorActionIdFormat =
      'Use only lowercase letters and underscores.';

  /// Error: reserved action ID prefix.
  static const String errorActionIdReserved =
      'IDs starting with "${AppConstants.reservedActionPrefix}" are reserved.';

  /// Error: duplicate action ID.
  static const String errorActionIdDuplicate = 'Action IDs must be unique.';

  /// Error: option count out of range.
  static const String errorOptionsCount =
      'Add between ${AppConstants.minOptions} and ${AppConstants.maxOptions} '
      'buttons.';

  /// Error: no advanced sub-type selected.
  static const String errorSubTypesRequired = 'Select at least one sub-type.';

  /// Error: scheduled time missing.
  static const String errorScheduleMissing =
      'Pick a date and time, or set a delay above 0.';

  /// Error: scheduled time is in the past.
  static const String errorScheduleInPast = 'The time must be in the future.';

  /// Error: duplicate key in key/value mode.
  static const String errorDuplicateKey = 'Keys must be unique.';

  /// Error: key/value value without a key.
  static const String errorKeyRequired = 'Enter a key or remove the pair.';

  // ---------------------------------------------------------------------------
  // Preview
  // ---------------------------------------------------------------------------

  /// Title of the preview screen.
  static const String previewTitle = 'Preview';

  /// Label of the Android preview style.
  static const String previewAndroid = 'Android';

  /// Label of the iOS preview style.
  static const String previewIos = 'iOS';

  /// Placeholder title when the title is empty.
  static const String previewTitlePlaceholder = 'Notification title';

  /// Placeholder body when the body is empty.
  static const String previewBodyPlaceholder = 'Notification body';

  /// Label shown as the "time" of the preview notification.
  static const String previewNow = 'now';

  /// Hint about form errors on the preview screen.
  static String previewErrorCount(int count) => count == 1
      ? '1 field needs attention before sending.'
      : '$count fields need attention before sending.';

  /// Hint shown when the draft is valid.
  static const String previewReady = 'Ready to send.';

  /// Hint about iOS action buttons in preview.
  static const String previewIosActionsHint =
      'On iOS, buttons appear when the notification is long-pressed.';

  /// Hint about iOS progress in preview.
  static const String previewIosProgressHint =
      'iOS has no progress bar. The percentage is shown in the body.';

  /// Label of the preview "details" section.
  static const String previewDetails = 'Details';

  /// Text when the preview image cannot load.
  static const String previewImageError = 'Image could not be loaded';

  /// Preview detail: delivery.
  static String previewDelivery(String value) => 'Delivery: $value';

  /// Preview delivery value for immediate delivery.
  static const String previewDeliveryNow = 'immediately';

  /// Preview delivery value for a delay.
  static String previewDeliveryDelay(int seconds) => 'after $seconds s';

  /// Preview detail: priority and sound.
  static String previewPrioritySound(String priority, bool sound) =>
      'Priority: $priority · Sound: ${sound ? 'on' : 'off'}';

  /// Preview detail: grouped.
  static String previewGroup(String key, int count) =>
      'Group "$key": $count notifications';

  /// Preview detail: payload.
  static const String previewPayload = 'Payload';

  /// Preview reply field placeholder.
  static const String previewReplyPlaceholder = 'Reply…';

  // ---------------------------------------------------------------------------
  // Notification content generated by the app
  // ---------------------------------------------------------------------------

  /// Title of the inline reply action.
  static const String replyAction = 'Reply';

  /// Placeholder of the inline reply text field.
  static const String replyPlaceholder = 'Type a reply';

  /// Send button title of the iOS inline reply.
  static const String replySend = 'Send';

  /// Title of the cancel action on progress notifications.
  static const String cancelAction = 'Cancel';

  /// Body of a cancelled progress notification.
  static const String progressCancelledBody = 'Cancelled';

  /// iOS body of a running determinate progress notification.
  static String progressBodyPercent(String body, int percent) =>
      '$body\nProgress: $percent%';

  /// iOS body of a running indeterminate progress notification.
  static String progressBodyIndeterminate(String body) => '$body\nIn progress…';

  /// Android sub-text showing progress percentage.
  static String progressSubText(int percent) => '$percent%';

  /// Body suffix for grouped notifications.
  static String groupedBody(String body, int index, int count) =>
      '$body ($index/$count)';

  /// Summary text of an Android notification group.
  static String groupSummary(int count) => '$count new notifications';

  /// Name of an Android notification channel, shown in system settings.
  static String channelName(String priority, bool sound) =>
      '$priority priority${sound ? '' : ' (silent)'}';

  /// Description of an Android notification channel.
  static String channelDescription(String priority, bool sound) =>
      'Simulated notifications with $priority priority'
      '${sound ? ' and sound' : ' without sound'}.';

  /// Body section appended for custom payloads.
  static String customPayloadBody(String json) => 'Payload: $json';

  // ---------------------------------------------------------------------------
  // History
  // ---------------------------------------------------------------------------

  /// Title of the history screen.
  static const String historyTitle = 'History';

  /// Clear history button tooltip.
  static const String historyClear = 'Clear history';

  /// Clear history dialog title.
  static const String historyClearConfirmTitle = 'Clear history?';

  /// Clear history dialog body.
  static const String historyClearConfirmBody =
      'All notifications and events in the log will be removed. Running '
      'progress notifications are cancelled.';

  /// Confirm button.
  static const String confirmClear = 'Clear';

  /// Cancel button of dialogs.
  static const String dialogCancel = 'Cancel';

  /// Empty history title.
  static const String historyEmptyTitle = 'No notifications yet';

  /// Empty history body.
  static const String historyEmptyBody =
      'Notifications you send appear here with every event, such as taps and '
      'button presses.';

  /// Button that cancels a running progress notification.
  static const String historyCancelProgress = 'Cancel';

  /// History event count.
  static String historyEventCount(int count) =>
      count == 1 ? '1 event' : '$count events';

  /// Snack bar after clearing history.
  static const String historyCleared = 'History cleared.';

  /// Status label: scheduled.
  static const String statusScheduled = 'Scheduled';

  /// Status label: sent.
  static const String statusSent = 'Sent';

  /// Status label: tapped.
  static const String statusTapped = 'Tapped';

  /// Status label: action pressed.
  static const String statusActionPressed = 'Action pressed';

  /// Status label: replied.
  static const String statusReplied = 'Replied';

  /// Status label: progress.
  static const String statusInProgress = 'In progress';

  /// Status label: completed.
  static const String statusCompleted = 'Completed';

  /// Status label: cancelled.
  static const String statusCancelled = 'Cancelled';

  /// Status label: failed.
  static const String statusFailed = 'Failed';

  /// Status label: warning.
  static const String statusWarning = 'Warning';

  // ---------------------------------------------------------------------------
  // Log events
  // ---------------------------------------------------------------------------

  /// Event: notification shown.
  static const String eventSent = 'Notification shown on the device.';

  /// Event: grouped notifications shown.
  static String eventSentGroup(int count, String key) =>
      '$count notifications shown in group "$key".';

  /// Event: scheduled.
  static String eventScheduled(String time, bool exact) =>
      'Scheduled for $time (${exact ? 'exact' : 'inexact, may be late'}).';

  /// Event: scheduled delivery time reached.
  static const String eventScheduledDelivered =
      'Scheduled time reached. Notification delivered.';

  /// Event: delayed progress notification waiting.
  static String eventProgressDelayed(String time) =>
      'Progress will start at $time (requires the app to keep running).';

  /// Event: progress started.
  static String eventProgressStarted(int seconds, String mode) =>
      'Progress started: $mode, about $seconds s.';

  /// Event: progress completed.
  static String eventProgressCompleted(String text) =>
      'Progress reached 100%. Shows "$text".';

  /// Event: progress cancelled.
  static const String eventProgressCancelled = 'Progress cancelled.';

  /// Event: progress cancelled from the notification.
  static const String eventProgressCancelledFromNotification =
      'Progress cancelled from the notification.';

  /// Event: tapped.
  static const String eventTapped = 'Notification tapped. App opened.';

  /// Event: tapped, with payload.
  static String eventTappedWithPayload(String payload) =>
      'Notification tapped. App opened. Payload: $payload';

  /// Event: tapped and the tap launched the app.
  static const String eventLaunchedApp = 'Notification launched the app.';

  /// Event: action pressed.
  static String eventAction(String label, String type, String result) =>
      'Action "$label" ($type) pressed. $result';

  /// Event: unknown action pressed.
  static String eventUnknownAction(String actionId) =>
      'Action "$actionId" pressed.';

  /// Action result: open app.
  static const String actionResultOpenApp = 'App opened.';

  /// Action result: dismiss.
  static const String actionResultDismiss = 'Notification dismissed.';

  /// Action result: custom.
  static const String actionResultCustom = 'Custom handler executed.';

  /// Event: reply received.
  static String eventReply(String text) => 'Reply received: "$text"';

  /// Event: empty reply received.
  static const String eventReplyEmpty = 'Reply action sent without text.';

  /// Event: image failed to load.
  static String eventImageFailed(String reason) =>
      'Image could not be loaded ($reason). Sent without the image.';

  /// Event: send failed.
  static String eventFailed(String reason) => 'Failed: $reason';

  /// Event: permission is missing.
  static const String eventPermissionMissing =
      'Notification permission is not granted. The system may not show it.';

  // ---------------------------------------------------------------------------
  // Settings
  // ---------------------------------------------------------------------------

  /// Title of the settings screen.
  static const String settingsTitle = 'Settings';

  /// Section header: appearance.
  static const String settingsAppearance = 'Appearance';

  /// Theme label.
  static const String settingsTheme = 'Theme';

  /// Theme option: system.
  static const String themeSystem = 'System';

  /// Theme option: light.
  static const String themeLight = 'Light';

  /// Theme option: dark.
  static const String themeDark = 'Dark';

  /// Section header: data.
  static const String settingsData = 'Data';

  /// Reset history tile.
  static const String settingsResetHistory = 'Reset history';

  /// Reset history tile subtitle.
  static const String settingsResetHistorySubtitle =
      'Remove all notifications and events from the log';

  /// Notification permission tile.
  static const String settingsPermission = 'Notification permission';

  /// Permission granted.
  static const String settingsPermissionGranted = 'Allowed';

  /// Permission denied.
  static const String settingsPermissionDenied = 'Not allowed. Tap to request.';

  /// Section header: about.
  static const String settingsAbout = 'About';

  /// Version tile.
  static const String settingsVersion = 'Version';

  /// About description.
  static const String settingsAboutDescription =
      'Simulates push notifications with local notifications. No server '
      'required.';

  /// License tile.
  static const String settingsLicenses = 'Open-source licenses';

  // ---------------------------------------------------------------------------
  // Errors
  // ---------------------------------------------------------------------------

  /// Error: image is not https.
  static const String errorImageNotHttps = 'URL is not https';

  /// Error: image download status.
  static String errorImageStatus(int code) => 'HTTP $code';

  /// Error: image too large.
  static const String errorImageTooLarge = 'image is larger than 5 MB';

  /// Error: image download timed out.
  static const String errorImageTimeout = 'download timed out';

  /// Error: notification service not initialized.
  static const String errorServiceNotInitialized =
      'Notification service is not initialized.';

  /// Error: unexpected error.
  static const String errorUnexpected = 'Unexpected error';
}
