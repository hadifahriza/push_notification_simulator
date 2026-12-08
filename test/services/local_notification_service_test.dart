import 'package:flutter_test/flutter_test.dart';
import 'package:push_notification_simulator/core/constants.dart';
import 'package:push_notification_simulator/services/local_notification_service.dart';
import 'package:push_notification_simulator/services/notification_service.dart';

void main() {
  const payload = '{"notificationId": "abc", "additionalInfo": {"k": "v"}}';

  NotificationInteraction? decode(Map<String, Object?> message) =>
      LocalNotificationService.decodeInteraction(message, launchedApp: false);

  test('a response without action is a tap', () {
    final interaction = decode({'payload': payload});
    expect(interaction, isA<NotificationTapped>());
    expect(interaction!.notificationId, 'abc');
    expect(interaction.payload['additionalInfo'], {'k': 'v'});
  });

  test('a user-defined action is an action press', () {
    final interaction = decode({'payload': payload, 'actionId': 'accept'});
    expect(
      interaction,
      isA<NotificationActionPressed>().having(
        (i) => i.actionId,
        'actionId',
        'accept',
      ),
    );
  });

  test('the inline reply action carries the input text', () {
    final interaction = decode({
      'payload': payload,
      'actionId': NotificationIds.inlineReplyAction,
      'input': 'Hi',
    });
    expect(
      interaction,
      isA<NotificationReplied>().having((i) => i.text, 'text', 'Hi'),
    );
  });

  test('the progress cancel action is a cancel request', () {
    final interaction = decode({
      'payload': payload,
      'actionId': NotificationIds.cancelProgressAction,
    });
    expect(interaction, isA<ProgressCancelRequested>());
  });

  test('foreign or missing payloads are ignored', () {
    expect(decode({'payload': null}), isNull);
    expect(decode({'payload': 'not json'}), isNull);
    expect(decode({'payload': '{"other": 1}'}), isNull);
  });

  test('launchedApp is passed through', () {
    final interaction = LocalNotificationService.decodeInteraction({
      'payload': payload,
    }, launchedApp: true);
    expect(interaction!.launchedApp, isTrue);
  });
}
