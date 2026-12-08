import 'package:flutter/foundation.dart';

import '../../../core/constants.dart';
import 'models/notification_enums.dart';

const Object _unset = Object();

/// How additional info is edited.
enum AdditionalInfoMode {
  /// A list of key/value text pairs.
  keyValue,

  /// A raw JSON object editor.
  json,
}

/// An editable action button in the form. Values are raw user input.
@immutable
class OptionDraft {
  /// Creates an option draft. [uid] is a stable identity for list widgets.
  const OptionDraft({
    required this.uid,
    this.label = '',
    this.actionId = '',
    this.actionType = OptionActionType.openApp,
  });

  /// Stable identity used as a widget key.
  final int uid;

  /// Raw label input.
  final String label;

  /// Raw action ID input.
  final String actionId;

  /// Selected action type.
  final OptionActionType actionType;

  /// Returns a copy with the given fields replaced.
  OptionDraft copyWith({
    String? label,
    String? actionId,
    OptionActionType? actionType,
  }) {
    return OptionDraft(
      uid: uid,
      label: label ?? this.label,
      actionId: actionId ?? this.actionId,
      actionType: actionType ?? this.actionType,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is OptionDraft &&
      other.uid == uid &&
      other.label == label &&
      other.actionId == actionId &&
      other.actionType == actionType;

  @override
  int get hashCode => Object.hash(uid, label, actionId, actionType);
}

/// An editable additional-info pair in the form. Values are raw user input.
@immutable
class KeyValueDraft {
  /// Creates a pair. [uid] is a stable identity for list widgets.
  const KeyValueDraft({required this.uid, this.key = '', this.value = ''});

  /// Stable identity used as a widget key.
  final int uid;

  /// Raw key input.
  final String key;

  /// Raw value input.
  final String value;

  /// Returns a copy with the given fields replaced.
  KeyValueDraft copyWith({String? key, String? value}) =>
      KeyValueDraft(uid: uid, key: key ?? this.key, value: value ?? this.value);

  @override
  bool operator ==(Object other) =>
      other is KeyValueDraft &&
      other.uid == uid &&
      other.key == key &&
      other.value == value;

  @override
  int get hashCode => Object.hash(uid, key, value);
}

/// The raw, possibly invalid state of the compose form.
///
/// Numeric fields are stored as strings so the user can type freely and the
/// validator can report precise errors. A valid draft is turned into a
/// `NotificationRequest` by `NotificationRequestFactory`.
@immutable
class NotificationDraft {
  /// Creates a draft. All fields have sensible defaults.
  const NotificationDraft({
    this.type = NotificationType.normal,
    this.title = '',
    this.subtitle = '',
    this.body = '',
    this.imageUrl = '',
    this.additionalInfoMode = AdditionalInfoMode.keyValue,
    this.additionalInfoPairs = const <KeyValueDraft>[],
    this.additionalInfoJson = '',
    this.delaySeconds = '0',
    this.soundEnabled = true,
    this.priority = NotificationPriority.normal,
    this.options = const <OptionDraft>[],
    this.durationSeconds = '10',
    this.progressMode = ProgressMode.determinate,
    this.updateIntervalMs = '${AppConstants.progressDefaultIntervalMs}',
    this.completionText = '',
    this.subTypes = const <AdvancedSubType>{},
    this.scheduledAt,
    this.groupKey = '',
    this.groupCount = '${AppConstants.groupDefaultCount}',
    this.expandedText = '',
    this.customPayloadJson = '',
  });

  /// Selected notification type.
  final NotificationType type;

  /// Raw title input.
  final String title;

  /// Raw subtitle input.
  final String subtitle;

  /// Raw body input.
  final String body;

  /// Raw image URL input (normal image or big picture).
  final String imageUrl;

  /// How additional info is edited.
  final AdditionalInfoMode additionalInfoMode;

  /// Additional info pairs (key/value mode).
  final List<KeyValueDraft> additionalInfoPairs;

  /// Additional info JSON text (JSON mode).
  final String additionalInfoJson;

  /// Raw delay input, in seconds.
  final String delaySeconds;

  /// Whether sound is enabled.
  final bool soundEnabled;

  /// Selected priority.
  final NotificationPriority priority;

  /// Action buttons (with-options type).
  final List<OptionDraft> options;

  /// Raw estimated duration input, in seconds (progress type).
  final String durationSeconds;

  /// Selected progress mode (progress type).
  final ProgressMode progressMode;

  /// Raw update interval input, in milliseconds (progress type).
  final String updateIntervalMs;

  /// Raw completion text input (progress type).
  final String completionText;

  /// Selected sub-types (advanced type).
  final Set<AdvancedSubType> subTypes;

  /// Picked schedule date (scheduled sub-type).
  final DateTime? scheduledAt;

  /// Raw group key input (grouped sub-type).
  final String groupKey;

  /// Raw group count input (grouped sub-type).
  final String groupCount;

  /// Raw expanded text input (expandable text sub-type).
  final String expandedText;

  /// Raw custom payload JSON (custom payload sub-type).
  final String customPayloadJson;

  /// The delay parsed as an integer, or 0 when it is not a number.
  int get parsedDelaySeconds => int.tryParse(delaySeconds.trim()) ?? 0;

  /// Returns `true` when [subType] is selected and the type is advanced.
  bool hasSubType(AdvancedSubType subType) =>
      type == NotificationType.advanced && subTypes.contains(subType);

  /// Whether the form can be scheduled: a positive delay, or the scheduled
  /// sub-type is selected.
  bool get canSchedule =>
      parsedDelaySeconds > 0 || hasSubType(AdvancedSubType.scheduled);

  /// Returns a copy with the given fields replaced.
  ///
  /// [scheduledAt] can be cleared by passing `null` explicitly.
  NotificationDraft copyWith({
    NotificationType? type,
    String? title,
    String? subtitle,
    String? body,
    String? imageUrl,
    AdditionalInfoMode? additionalInfoMode,
    List<KeyValueDraft>? additionalInfoPairs,
    String? additionalInfoJson,
    String? delaySeconds,
    bool? soundEnabled,
    NotificationPriority? priority,
    List<OptionDraft>? options,
    String? durationSeconds,
    ProgressMode? progressMode,
    String? updateIntervalMs,
    String? completionText,
    Set<AdvancedSubType>? subTypes,
    Object? scheduledAt = _unset,
    String? groupKey,
    String? groupCount,
    String? expandedText,
    String? customPayloadJson,
  }) {
    return NotificationDraft(
      type: type ?? this.type,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      body: body ?? this.body,
      imageUrl: imageUrl ?? this.imageUrl,
      additionalInfoMode: additionalInfoMode ?? this.additionalInfoMode,
      additionalInfoPairs: additionalInfoPairs ?? this.additionalInfoPairs,
      additionalInfoJson: additionalInfoJson ?? this.additionalInfoJson,
      delaySeconds: delaySeconds ?? this.delaySeconds,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      priority: priority ?? this.priority,
      options: options ?? this.options,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      progressMode: progressMode ?? this.progressMode,
      updateIntervalMs: updateIntervalMs ?? this.updateIntervalMs,
      completionText: completionText ?? this.completionText,
      subTypes: subTypes ?? this.subTypes,
      scheduledAt: identical(scheduledAt, _unset)
          ? this.scheduledAt
          : scheduledAt as DateTime?,
      groupKey: groupKey ?? this.groupKey,
      groupCount: groupCount ?? this.groupCount,
      expandedText: expandedText ?? this.expandedText,
      customPayloadJson: customPayloadJson ?? this.customPayloadJson,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NotificationDraft &&
      other.type == type &&
      other.title == title &&
      other.subtitle == subtitle &&
      other.body == body &&
      other.imageUrl == imageUrl &&
      other.additionalInfoMode == additionalInfoMode &&
      listEquals(other.additionalInfoPairs, additionalInfoPairs) &&
      other.additionalInfoJson == additionalInfoJson &&
      other.delaySeconds == delaySeconds &&
      other.soundEnabled == soundEnabled &&
      other.priority == priority &&
      listEquals(other.options, options) &&
      other.durationSeconds == durationSeconds &&
      other.progressMode == progressMode &&
      other.updateIntervalMs == updateIntervalMs &&
      other.completionText == completionText &&
      setEquals(other.subTypes, subTypes) &&
      other.scheduledAt == scheduledAt &&
      other.groupKey == groupKey &&
      other.groupCount == groupCount &&
      other.expandedText == expandedText &&
      other.customPayloadJson == customPayloadJson;

  @override
  int get hashCode => Object.hashAll(<Object?>[
    type,
    title,
    subtitle,
    body,
    imageUrl,
    additionalInfoMode,
    Object.hashAll(additionalInfoPairs),
    additionalInfoJson,
    delaySeconds,
    soundEnabled,
    priority,
    Object.hashAll(options),
    durationSeconds,
    progressMode,
    updateIntervalMs,
    completionText,
    Object.hashAllUnordered(subTypes),
    scheduledAt,
    groupKey,
    groupCount,
    expandedText,
    customPayloadJson,
  ]);
}
