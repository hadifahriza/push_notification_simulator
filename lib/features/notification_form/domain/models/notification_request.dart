import 'package:flutter/foundation.dart';

import 'advanced_config.dart';
import 'notification_enums.dart';
import 'notification_option.dart';
import 'progress_config.dart';

const Object _unset = Object();

/// A fully validated notification, ready to be handed to a
/// `NotificationService`.
///
/// Instances are created by `NotificationRequestFactory` from a valid draft.
@immutable
class NotificationRequest {
  /// Creates a notification request.
  ///
  /// [id] is a unique identifier (UUID). [options] is only used by
  /// [NotificationType.withOptions], [progressConfig] by
  /// [NotificationType.withProgress] and [advancedConfig] by
  /// [NotificationType.advanced]. A non-null [scheduledAt] delays delivery.
  const NotificationRequest({
    required this.id,
    required this.type,
    required this.title,
    this.subtitle,
    required this.body,
    this.imageUrl,
    this.additionalInfo = const <String, dynamic>{},
    this.options = const <NotificationOption>[],
    this.progressConfig,
    this.advancedConfig,
    this.soundEnabled = true,
    this.priority = NotificationPriority.normal,
    this.scheduledAt,
    required this.createdAt,
  });

  /// Unique identifier (UUID v4).
  final String id;

  /// The notification type.
  final NotificationType type;

  /// Title text.
  final String title;

  /// Optional subtitle.
  final String? subtitle;

  /// Body text.
  final String body;

  /// Optional https image URL for [NotificationType.normal].
  final String? imageUrl;

  /// Extra key/value data attached to the payload.
  final Map<String, dynamic> additionalInfo;

  /// Action buttons for [NotificationType.withOptions].
  final List<NotificationOption> options;

  /// Progress settings for [NotificationType.withProgress].
  final ProgressConfig? progressConfig;

  /// Advanced settings for [NotificationType.advanced].
  final AdvancedConfig? advancedConfig;

  /// Whether the default sound is played.
  final bool soundEnabled;

  /// How intrusive the notification is.
  final NotificationPriority priority;

  /// When to deliver the notification. `null` means immediately.
  final DateTime? scheduledAt;

  /// When the request was created.
  final DateTime createdAt;

  /// Returns `true` when [subType] is selected in [advancedConfig].
  bool hasSubType(AdvancedSubType subType) =>
      advancedConfig?.has(subType) ?? false;

  /// The image to download, if any: the big picture URL for advanced
  /// notifications, otherwise the optional normal image URL.
  String? get effectiveImageUrl {
    if (hasSubType(AdvancedSubType.bigPicture)) return advancedConfig?.imageUrl;
    if (type == NotificationType.normal) return imageUrl;
    return null;
  }

  /// Returns the option whose action ID equals [actionId], or `null`.
  NotificationOption? optionById(String actionId) {
    for (final option in options) {
      if (option.actionId == actionId) return option;
    }
    return null;
  }

  /// Returns a copy with the given fields replaced.
  ///
  /// Nullable fields can be cleared by passing `null` explicitly.
  NotificationRequest copyWith({
    String? id,
    NotificationType? type,
    String? title,
    Object? subtitle = _unset,
    String? body,
    Object? imageUrl = _unset,
    Map<String, dynamic>? additionalInfo,
    List<NotificationOption>? options,
    Object? progressConfig = _unset,
    Object? advancedConfig = _unset,
    bool? soundEnabled,
    NotificationPriority? priority,
    Object? scheduledAt = _unset,
    DateTime? createdAt,
  }) {
    return NotificationRequest(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      subtitle: identical(subtitle, _unset)
          ? this.subtitle
          : subtitle as String?,
      body: body ?? this.body,
      imageUrl: identical(imageUrl, _unset)
          ? this.imageUrl
          : imageUrl as String?,
      additionalInfo: additionalInfo ?? this.additionalInfo,
      options: options ?? this.options,
      progressConfig: identical(progressConfig, _unset)
          ? this.progressConfig
          : progressConfig as ProgressConfig?,
      advancedConfig: identical(advancedConfig, _unset)
          ? this.advancedConfig
          : advancedConfig as AdvancedConfig?,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      priority: priority ?? this.priority,
      scheduledAt: identical(scheduledAt, _unset)
          ? this.scheduledAt
          : scheduledAt as DateTime?,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NotificationRequest &&
      other.id == id &&
      other.type == type &&
      other.title == title &&
      other.subtitle == subtitle &&
      other.body == body &&
      other.imageUrl == imageUrl &&
      mapEquals(other.additionalInfo, additionalInfo) &&
      listEquals(other.options, options) &&
      other.progressConfig == progressConfig &&
      other.advancedConfig == advancedConfig &&
      other.soundEnabled == soundEnabled &&
      other.priority == priority &&
      other.scheduledAt == scheduledAt &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(
    id,
    type,
    title,
    subtitle,
    body,
    imageUrl,
    Object.hashAll(additionalInfo.keys),
    Object.hashAll(options),
    progressConfig,
    advancedConfig,
    soundEnabled,
    priority,
    scheduledAt,
    createdAt,
  );

  @override
  String toString() => 'NotificationRequest($id, ${type.id}, "$title")';
}
