import 'package:flutter/foundation.dart';

import 'notification_enums.dart';

/// An action button attached to a notification.
@immutable
class NotificationOption {
  /// Creates an option with an [actionId], a [label] and an [actionType].
  const NotificationOption({
    required this.actionId,
    required this.label,
    required this.actionType,
  });

  /// Unique identifier sent back when the button is pressed.
  final String actionId;

  /// Text shown on the button.
  final String label;

  /// What happens when the button is pressed.
  final OptionActionType actionType;

  /// Returns a copy with the given fields replaced.
  NotificationOption copyWith({
    String? actionId,
    String? label,
    OptionActionType? actionType,
  }) {
    return NotificationOption(
      actionId: actionId ?? this.actionId,
      label: label ?? this.label,
      actionType: actionType ?? this.actionType,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NotificationOption &&
      other.actionId == actionId &&
      other.label == label &&
      other.actionType == actionType;

  @override
  int get hashCode => Object.hash(actionId, label, actionType);

  @override
  String toString() =>
      'NotificationOption($actionId, "$label", ${actionType.id})';
}
