import 'package:flutter_test/flutter_test.dart';
import 'package:push_notification_simulator/features/notification_form/domain/models/advanced_config.dart';
import 'package:push_notification_simulator/features/notification_form/domain/models/notification_enums.dart';
import 'package:push_notification_simulator/features/notification_form/domain/models/notification_option.dart';
import 'package:push_notification_simulator/features/notification_form/domain/models/notification_request.dart';
import 'package:push_notification_simulator/features/notification_form/domain/models/progress_config.dart';
import 'package:push_notification_simulator/features/notification_form/domain/notification_draft.dart';
import 'package:push_notification_simulator/features/notification_history/domain/notification_log_entry.dart';

void main() {
  final createdAt = DateTime(2026, 1, 1);
  final request = NotificationRequest(
    id: 'id-1',
    type: NotificationType.withOptions,
    title: 'Title',
    subtitle: 'Subtitle',
    body: 'Body',
    options: const [
      NotificationOption(
        actionId: 'accept',
        label: 'Accept',
        actionType: OptionActionType.custom,
      ),
    ],
    createdAt: createdAt,
  );

  group('NotificationRequest', () {
    test('has value equality', () {
      expect(request, request.copyWith());
      expect(request.hashCode, request.copyWith().hashCode);
      expect(request == request.copyWith(title: 'Other'), isFalse);
    });

    test('copyWith keeps unspecified fields and can clear nullable ones', () {
      final copy = request.copyWith(title: 'New', subtitle: null);
      expect(copy.title, 'New');
      expect(copy.subtitle, isNull);
      expect(copy.body, request.body);
      expect(copy.options, request.options);
      expect(request.copyWith().subtitle, 'Subtitle');
    });

    test('optionById finds options', () {
      expect(request.optionById('accept')?.label, 'Accept');
      expect(request.optionById('missing'), isNull);
    });

    test('effectiveImageUrl depends on type and sub-types', () {
      final normal = request.copyWith(
        type: NotificationType.normal,
        imageUrl: 'https://a.com/n.png',
      );
      expect(normal.effectiveImageUrl, 'https://a.com/n.png');

      final advanced = request.copyWith(
        type: NotificationType.advanced,
        imageUrl: 'https://a.com/n.png',
        advancedConfig: const AdvancedConfig(
          subTypes: {AdvancedSubType.bigPicture},
          imageUrl: 'https://a.com/big.png',
        ),
      );
      expect(advanced.effectiveImageUrl, 'https://a.com/big.png');
      expect(
        advanced
            .copyWith(
              advancedConfig: const AdvancedConfig(
                subTypes: {AdvancedSubType.inlineReply},
              ),
            )
            .effectiveImageUrl,
        isNull,
      );
    });
  });

  test('NotificationOption copyWith and equality', () {
    const option = NotificationOption(
      actionId: 'a',
      label: 'A',
      actionType: OptionActionType.openApp,
    );
    expect(option.copyWith(label: 'B').label, 'B');
    expect(option.copyWith(), option);
  });

  test('ProgressConfig exposes durations', () {
    const config = ProgressConfig(
      estimatedDurationSeconds: 3,
      updateIntervalMs: 250,
      completionText: 'Done',
    );
    expect(config.estimatedDuration, const Duration(seconds: 3));
    expect(config.updateInterval, const Duration(milliseconds: 250));
    expect(config.mode, ProgressMode.determinate);
    expect(
      config.copyWith(mode: ProgressMode.indeterminate).mode,
      ProgressMode.indeterminate,
    );
    expect(config.copyWith(), config);
  });

  test('AdvancedConfig equality compares sets and payload maps', () {
    const a = AdvancedConfig(
      subTypes: {AdvancedSubType.grouped, AdvancedSubType.customPayload},
      groupKey: 'k',
      customPayload: {'x': 1},
    );
    const b = AdvancedConfig(
      subTypes: {AdvancedSubType.customPayload, AdvancedSubType.grouped},
      groupKey: 'k',
      customPayload: {'x': 1},
    );
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a.copyWith(groupKey: null).groupKey, isNull);
    expect(a.has(AdvancedSubType.grouped), isTrue);
  });

  test('NotificationLogEntry copyWith and equality', () {
    final entry = NotificationLogEntry(
      id: 'e1',
      notificationId: 'n1',
      status: NotificationStatus.sent,
      event: 'Shown',
      timestamp: createdAt,
    );
    expect(entry.copyWith(), entry);
    expect(
      entry.copyWith(status: NotificationStatus.tapped).status,
      NotificationStatus.tapped,
    );
  });

  group('NotificationDraft', () {
    test('canSchedule depends on delay and the scheduled sub-type', () {
      const draft = NotificationDraft();
      expect(draft.canSchedule, isFalse);
      expect(draft.copyWith(delaySeconds: '5').canSchedule, isTrue);
      expect(
        draft
            .copyWith(
              type: NotificationType.advanced,
              subTypes: {AdvancedSubType.scheduled},
            )
            .canSchedule,
        isTrue,
      );
      // The sub-type only counts for the advanced type.
      expect(
        draft.copyWith(subTypes: {AdvancedSubType.scheduled}).canSchedule,
        isFalse,
      );
    });

    test('copyWith can clear scheduledAt', () {
      final draft = NotificationDraft(scheduledAt: createdAt);
      expect(draft.copyWith().scheduledAt, createdAt);
      expect(draft.copyWith(scheduledAt: null).scheduledAt, isNull);
    });
  });
}
