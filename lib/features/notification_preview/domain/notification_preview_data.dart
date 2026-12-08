import 'package:flutter/foundation.dart';

import '../../../core/json_utils.dart';
import '../../../core/strings.dart';
import '../../../core/validators.dart';
import '../../notification_form/domain/models/notification_enums.dart';
import '../../notification_form/domain/notification_draft.dart';
import '../../notification_form/domain/notification_request_factory.dart';

/// What the preview card shows, derived from a [NotificationDraft].
///
/// Keeps the mapping logic out of the preview widgets. Empty fields fall
/// back to placeholders so the preview always has something to render.
@immutable
class NotificationPreviewData {
  /// Creates preview data. Use [NotificationPreviewData.fromDraft] in app
  /// code.
  const NotificationPreviewData({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.body,
    required this.expandedBody,
    required this.imageUrl,
    required this.showImageAsThumbnail,
    required this.actionLabels,
    required this.showReply,
    required this.showProgress,
    required this.indeterminate,
    required this.delaySeconds,
    required this.scheduledAt,
    required this.groupKey,
    required this.groupCount,
    required this.priority,
    required this.soundEnabled,
    required this.payloadJson,
  });

  /// Builds preview data from [draft].
  factory NotificationPreviewData.fromDraft(NotificationDraft draft) {
    final title = draft.title.trim();
    final body = draft.body.trim();
    final subtitle = draft.subtitle.trim();
    final imageUrl = draft.imageUrl.trim();
    final hasValidImage =
        imageUrl.isNotEmpty && Validators.httpsUrl(imageUrl) == null;
    final showImage = switch (draft.type) {
      NotificationType.normal => hasValidImage,
      NotificationType.advanced =>
        hasValidImage && draft.subTypes.contains(AdvancedSubType.bigPicture),
      _ => false,
    };

    final resolvedBody = body.isEmpty ? Strings.previewBodyPlaceholder : body;
    var expanded =
        draft.hasSubType(AdvancedSubType.expandableText) &&
            draft.expandedText.trim().isNotEmpty
        ? draft.expandedText.trim()
        : resolvedBody;
    final custom = draft.hasSubType(AdvancedSubType.customPayload)
        ? JsonUtils.tryParseObject(draft.customPayloadJson)
        : null;
    if (custom != null) {
      expanded =
          '$expanded\n\n'
          '${Strings.customPayloadBody(JsonUtils.compact(custom))}';
    }

    final additional = NotificationRequestFactory.resolveAdditionalInfo(draft);
    final payload = <String, dynamic>{
      if (additional.isNotEmpty) 'additionalInfo': additional,
      'customPayload': ?custom,
    };

    return NotificationPreviewData(
      type: draft.type,
      title: title.isEmpty ? Strings.previewTitlePlaceholder : title,
      subtitle: subtitle.isEmpty ? null : subtitle,
      body: resolvedBody,
      expandedBody: expanded,
      imageUrl: showImage ? imageUrl : null,
      showImageAsThumbnail: draft.type == NotificationType.normal,
      actionLabels: draft.type == NotificationType.withOptions
          ? [
              for (final option in draft.options)
                option.label.trim().isEmpty
                    ? Strings.optionNumber(draft.options.indexOf(option) + 1)
                    : option.label.trim(),
            ]
          : const [],
      showReply: draft.hasSubType(AdvancedSubType.inlineReply),
      showProgress: draft.type == NotificationType.withProgress,
      indeterminate: draft.progressMode == ProgressMode.indeterminate,
      delaySeconds: draft.parsedDelaySeconds,
      scheduledAt: draft.hasSubType(AdvancedSubType.scheduled)
          ? draft.scheduledAt
          : null,
      groupKey: draft.hasSubType(AdvancedSubType.grouped)
          ? draft.groupKey.trim()
          : null,
      groupCount: int.tryParse(draft.groupCount.trim()) ?? 0,
      priority: draft.priority,
      soundEnabled: draft.soundEnabled,
      payloadJson: payload.isEmpty ? null : JsonUtils.pretty(payload),
    );
  }

  /// The notification type.
  final NotificationType type;

  /// Title, or a placeholder.
  final String title;

  /// Subtitle, or `null`.
  final String? subtitle;

  /// Body, or a placeholder.
  final String body;

  /// Text shown when expanded (expanded text and custom payload).
  final String expandedBody;

  /// A valid https image URL to show, or `null`.
  final String? imageUrl;

  /// Whether the image is a thumbnail (normal) rather than a big picture.
  final bool showImageAsThumbnail;

  /// Labels of the action buttons.
  final List<String> actionLabels;

  /// Whether an inline reply action is shown.
  final bool showReply;

  /// Whether a progress bar is shown.
  final bool showProgress;

  /// Whether the progress bar is indeterminate.
  final bool indeterminate;

  /// Delay before delivery, in seconds.
  final int delaySeconds;

  /// Picked schedule time, or `null`.
  final DateTime? scheduledAt;

  /// Group key, or `null` when not grouped.
  final String? groupKey;

  /// Number of notifications in the group.
  final int groupCount;

  /// Selected priority.
  final NotificationPriority priority;

  /// Whether sound is enabled.
  final bool soundEnabled;

  /// The user-defined payload as pretty JSON, or `null`.
  final String? payloadJson;

  /// Whether the expanded text differs from the body.
  bool get hasExpandedText => expandedBody != body;
}
