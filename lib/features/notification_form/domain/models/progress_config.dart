import 'package:flutter/foundation.dart';

import '../../../../core/constants.dart';
import 'notification_enums.dart';

/// Settings of a progress notification.
@immutable
class ProgressConfig {
  /// Creates a progress configuration.
  ///
  /// [estimatedDurationSeconds] is the time from 0 to 100%. [updateIntervalMs]
  /// is how often the notification is refreshed. [completionText] replaces
  /// the body at 100%.
  const ProgressConfig({
    required this.estimatedDurationSeconds,
    this.mode = ProgressMode.determinate,
    this.updateIntervalMs = AppConstants.progressDefaultIntervalMs,
    required this.completionText,
  });

  /// Time from 0 to 100%, in seconds.
  final int estimatedDurationSeconds;

  /// Whether a percentage is shown.
  final ProgressMode mode;

  /// Refresh interval, in milliseconds.
  final int updateIntervalMs;

  /// Body shown when progress completes.
  final String completionText;

  /// [estimatedDurationSeconds] as a [Duration].
  Duration get estimatedDuration => Duration(seconds: estimatedDurationSeconds);

  /// [updateIntervalMs] as a [Duration].
  Duration get updateInterval => Duration(milliseconds: updateIntervalMs);

  /// Returns a copy with the given fields replaced.
  ProgressConfig copyWith({
    int? estimatedDurationSeconds,
    ProgressMode? mode,
    int? updateIntervalMs,
    String? completionText,
  }) {
    return ProgressConfig(
      estimatedDurationSeconds:
          estimatedDurationSeconds ?? this.estimatedDurationSeconds,
      mode: mode ?? this.mode,
      updateIntervalMs: updateIntervalMs ?? this.updateIntervalMs,
      completionText: completionText ?? this.completionText,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ProgressConfig &&
      other.estimatedDurationSeconds == estimatedDurationSeconds &&
      other.mode == mode &&
      other.updateIntervalMs == updateIntervalMs &&
      other.completionText == completionText;

  @override
  int get hashCode => Object.hash(
    estimatedDurationSeconds,
    mode,
    updateIntervalMs,
    completionText,
  );

  @override
  String toString() =>
      'ProgressConfig(${estimatedDurationSeconds}s, ${mode.id}, '
      '${updateIntervalMs}ms, "$completionText")';
}
