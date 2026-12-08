import 'package:flutter_test/flutter_test.dart';
import 'package:push_notification_simulator/core/strings.dart';
import 'package:push_notification_simulator/features/notification_form/domain/models/notification_enums.dart';
import 'package:push_notification_simulator/features/notification_form/domain/notification_draft.dart';
import 'package:push_notification_simulator/features/notification_form/domain/notification_request_factory.dart';

void main() {
  final now = DateTime(2026, 6, 1, 12);
  final factory = NotificationRequestFactory(
    now: () => now,
    idGenerator: () => 'fixed-id',
  );

  test('creates a normal request with trimmed text', () {
    final request = factory.create(
      const NotificationDraft(
        title: '  Hello ',
        subtitle: ' ',
        body: ' World ',
        imageUrl: 'https://a.com/i.png',
        priority: NotificationPriority.high,
        soundEnabled: false,
      ),
      schedule: false,
    );
    expect(request.id, 'fixed-id');
    expect(request.title, 'Hello');
    expect(request.subtitle, isNull);
    expect(request.body, 'World');
    expect(request.imageUrl, 'https://a.com/i.png');
    expect(request.priority, NotificationPriority.high);
    expect(request.soundEnabled, isFalse);
    expect(request.createdAt, now);
    expect(request.scheduledAt, isNull);
  });

  test('resolves additional info from pairs and JSON', () {
    final pairs = factory.create(
      const NotificationDraft(
        title: 't',
        body: 'b',
        additionalInfoPairs: [
          KeyValueDraft(uid: 1, key: ' order ', value: '42'),
          KeyValueDraft(uid: 2),
        ],
      ),
      schedule: false,
    );
    expect(pairs.additionalInfo, {'order': '42'});

    final json = factory.create(
      const NotificationDraft(
        title: 't',
        body: 'b',
        additionalInfoMode: AdditionalInfoMode.json,
        additionalInfoJson: '{"n": 1, "nested": {"a": true}}',
      ),
      schedule: false,
    );
    expect(json.additionalInfo['n'], 1);
    expect(json.additionalInfo['nested'], {'a': true});
  });

  test('uses the delay only when scheduling', () {
    const draft = NotificationDraft(title: 't', body: 'b', delaySeconds: '30');
    expect(factory.create(draft, schedule: false).scheduledAt, isNull);
    expect(
      factory.create(draft, schedule: true).scheduledAt,
      now.add(const Duration(seconds: 30)),
    );
  });

  test('prefers the picked date for the scheduled sub-type', () {
    final at = now.add(const Duration(hours: 1));
    final request = factory.create(
      NotificationDraft(
        type: NotificationType.advanced,
        title: 't',
        body: 'b',
        delaySeconds: '30',
        subTypes: const {AdvancedSubType.scheduled},
        scheduledAt: at,
      ),
      schedule: true,
    );
    expect(request.scheduledAt, at);
  });

  test('builds options only for with_options', () {
    const option = OptionDraft(
      uid: 1,
      label: ' Accept ',
      actionId: 'accept',
      actionType: OptionActionType.custom,
    );
    final withOptions = factory.create(
      const NotificationDraft(
        type: NotificationType.withOptions,
        title: 't',
        body: 'b',
        options: [option],
      ),
      schedule: false,
    );
    expect(withOptions.options.single.label, 'Accept');
    expect(withOptions.options.single.actionType, OptionActionType.custom);

    final normal = factory.create(
      const NotificationDraft(title: 't', body: 'b', options: [option]),
      schedule: false,
    );
    expect(normal.options, isEmpty);
  });

  test('builds the progress config with defaults', () {
    final request = factory.create(
      const NotificationDraft(
        type: NotificationType.withProgress,
        title: 't',
        body: 'b',
        durationSeconds: '20',
        updateIntervalMs: '',
        progressMode: ProgressMode.indeterminate,
      ),
      schedule: false,
    );
    final config = request.progressConfig!;
    expect(config.estimatedDurationSeconds, 20);
    expect(config.updateIntervalMs, 500);
    expect(config.mode, ProgressMode.indeterminate);
    expect(config.completionText, Strings.defaultCompletionText);
  });

  test('builds the advanced config for the selected sub-types only', () {
    final request = factory.create(
      const NotificationDraft(
        type: NotificationType.advanced,
        title: 't',
        body: 'b',
        imageUrl: 'https://a.com/big.png',
        subTypes: {AdvancedSubType.grouped, AdvancedSubType.customPayload},
        groupKey: ' team ',
        groupCount: '4',
        customPayloadJson: '{"deeplink": "app://x"}',
      ),
      schedule: false,
    );
    final config = request.advancedConfig!;
    expect(config.imageUrl, isNull, reason: 'big_picture is not selected');
    expect(config.groupKey, 'team');
    expect(config.groupCount, 4);
    expect(config.customPayload, {'deeplink': 'app://x'});
    expect(request.imageUrl, isNull);
  });
}
