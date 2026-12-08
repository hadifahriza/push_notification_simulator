import '../domain/models/notification_enums.dart';
import '../domain/notification_draft.dart';

/// Ready-made example drafts, one per notification type.
///
/// Used by the "Load example" menu so users can try each type quickly.
abstract final class SampleDrafts {
  /// Returns an example draft for [type].
  ///
  /// [nextUid] supplies unique identities for list items (options and
  /// key/value pairs) so they do not clash with items already in the form.
  static NotificationDraft forType(
    NotificationType type, {
    required int Function() nextUid,
  }) {
    switch (type) {
      case NotificationType.normal:
        return NotificationDraft(
          type: type,
          title: 'Order shipped',
          subtitle: 'Order #1042',
          body: 'Your package is on its way and should arrive Friday.',
          imageUrl: 'https://picsum.photos/id/1080/600/300',
          priority: NotificationPriority.high,
          additionalInfoPairs: [
            KeyValueDraft(uid: nextUid(), key: 'order_id', value: '1042'),
          ],
        );
      case NotificationType.withOptions:
        return NotificationDraft(
          type: type,
          title: 'New friend request',
          body: 'Alex wants to connect with you.',
          priority: NotificationPriority.high,
          options: [
            OptionDraft(
              uid: nextUid(),
              label: 'Accept',
              actionId: 'accept_request',
              actionType: OptionActionType.custom,
            ),
            OptionDraft(
              uid: nextUid(),
              label: 'Open',
              actionId: 'open_profile',
              actionType: OptionActionType.openApp,
            ),
            OptionDraft(
              uid: nextUid(),
              label: 'Ignore',
              actionId: 'ignore_request',
              actionType: OptionActionType.dismiss,
            ),
          ],
        );
      case NotificationType.withProgress:
        return const NotificationDraft(
          type: NotificationType.withProgress,
          title: 'Uploading video',
          body: 'holiday.mp4',
          durationSeconds: '20',
          completionText: 'Upload complete',
        );
      case NotificationType.advanced:
        return const NotificationDraft(
          type: NotificationType.advanced,
          title: 'Photo from Sam',
          body: 'Look at this view!',
          imageUrl: 'https://picsum.photos/id/1036/1200/600',
          priority: NotificationPriority.high,
          subTypes: {AdvancedSubType.bigPicture, AdvancedSubType.inlineReply},
          customPayloadJson: '{\n  "deeplink": "app://photos/42"\n}',
          groupKey: 'chat_team',
        );
    }
  }
}
