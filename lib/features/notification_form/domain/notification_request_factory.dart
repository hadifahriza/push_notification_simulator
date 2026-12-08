import 'package:uuid/uuid.dart';

import '../../../core/constants.dart';
import '../../../core/json_utils.dart';
import '../../../core/strings.dart';
import 'models/advanced_config.dart';
import 'models/notification_enums.dart';
import 'models/notification_option.dart';
import 'models/notification_request.dart';
import 'models/progress_config.dart';
import 'notification_draft.dart';

/// Builds immutable [NotificationRequest]s from valid [NotificationDraft]s.
class NotificationRequestFactory {
  /// Creates a factory. [now] and [idGenerator] can be replaced in tests.
  NotificationRequestFactory({
    DateTime Function()? now,
    String Function()? idGenerator,
  }) : _now = now ?? DateTime.now,
       _idGenerator = idGenerator ?? const Uuid().v4;

  final DateTime Function() _now;
  final String Function() _idGenerator;

  /// Resolves the additional info of [draft] into a map.
  ///
  /// In key/value mode, pairs with an empty key are skipped. In JSON mode,
  /// invalid JSON yields an empty map.
  static Map<String, dynamic> resolveAdditionalInfo(NotificationDraft draft) {
    switch (draft.additionalInfoMode) {
      case AdditionalInfoMode.json:
        if (draft.additionalInfoJson.trim().isEmpty) return const {};
        return JsonUtils.tryParseObject(draft.additionalInfoJson) ?? const {};
      case AdditionalInfoMode.keyValue:
        return <String, dynamic>{
          for (final pair in draft.additionalInfoPairs)
            if (pair.key.trim().isNotEmpty) pair.key.trim(): pair.value,
        };
    }
  }

  /// Creates a request from a draft that passed `DraftValidator`.
  ///
  /// When [schedule] is `true`, the request is scheduled at the picked date
  /// (scheduled sub-type) or after the delay. When `false`, it is delivered
  /// immediately and the delay is ignored. Returns the new request.
  NotificationRequest create(
    NotificationDraft draft, {
    required bool schedule,
  }) {
    final now = _now();
    final subtitle = draft.subtitle.trim();
    return NotificationRequest(
      id: _idGenerator(),
      type: draft.type,
      title: draft.title.trim(),
      subtitle: subtitle.isEmpty ? null : subtitle,
      body: draft.body.trim(),
      imageUrl: draft.type == NotificationType.normal
          ? _nullIfEmpty(draft.imageUrl)
          : null,
      additionalInfo: resolveAdditionalInfo(draft),
      options: draft.type == NotificationType.withOptions
          ? [
              for (final option in draft.options)
                NotificationOption(
                  actionId: option.actionId,
                  label: option.label.trim(),
                  actionType: option.actionType,
                ),
            ]
          : const [],
      progressConfig: draft.type == NotificationType.withProgress
          ? _progressConfig(draft)
          : null,
      advancedConfig: draft.type == NotificationType.advanced
          ? _advancedConfig(draft)
          : null,
      soundEnabled: draft.soundEnabled,
      priority: draft.priority,
      scheduledAt: schedule ? _scheduledAt(draft, now) : null,
      createdAt: now,
    );
  }

  DateTime? _scheduledAt(NotificationDraft draft, DateTime now) {
    final picked = draft.scheduledAt;
    if (draft.hasSubType(AdvancedSubType.scheduled) && picked != null) {
      return picked;
    }
    final delay = draft.parsedDelaySeconds;
    return delay > 0 ? now.add(Duration(seconds: delay)) : null;
  }

  ProgressConfig _progressConfig(NotificationDraft draft) {
    final completion = draft.completionText.trim();
    return ProgressConfig(
      estimatedDurationSeconds: int.parse(draft.durationSeconds.trim()),
      mode: draft.progressMode,
      updateIntervalMs:
          int.tryParse(draft.updateIntervalMs.trim()) ??
          AppConstants.progressDefaultIntervalMs,
      completionText: completion.isEmpty
          ? Strings.defaultCompletionText
          : completion,
    );
  }

  AdvancedConfig _advancedConfig(NotificationDraft draft) {
    final subTypes = Set<AdvancedSubType>.unmodifiable(draft.subTypes);
    bool has(AdvancedSubType subType) => subTypes.contains(subType);
    return AdvancedConfig(
      subTypes: subTypes,
      imageUrl: has(AdvancedSubType.bigPicture)
          ? _nullIfEmpty(draft.imageUrl)
          : null,
      expandedText: has(AdvancedSubType.expandableText)
          ? _nullIfEmpty(draft.expandedText)
          : null,
      groupKey: has(AdvancedSubType.grouped) ? draft.groupKey.trim() : null,
      groupCount: has(AdvancedSubType.grouped)
          ? int.tryParse(draft.groupCount.trim()) ??
                AppConstants.groupDefaultCount
          : AppConstants.groupDefaultCount,
      customPayload: has(AdvancedSubType.customPayload)
          ? JsonUtils.tryParseObject(draft.customPayloadJson)
          : null,
    );
  }

  static String? _nullIfEmpty(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
