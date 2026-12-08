import 'package:flutter_test/flutter_test.dart';
import 'package:push_notification_simulator/core/strings.dart';
import 'package:push_notification_simulator/features/notification_form/domain/draft_validator.dart';
import 'package:push_notification_simulator/features/notification_form/domain/models/notification_enums.dart';
import 'package:push_notification_simulator/features/notification_form/domain/notification_draft.dart';

void main() {
  final now = DateTime(2026, 6, 1, 12);
  final validator = DraftValidator(now: () => now);
  const valid = NotificationDraft(title: 'Hello', body: 'World');

  test('a minimal normal draft is valid', () {
    expect(validator.validate(valid), isEmpty);
  });

  test('title and body are required and cannot be blank', () {
    final errors = validator.validate(
      const NotificationDraft(title: '   ', body: ''),
    );
    expect(errors[FormFieldKeys.title], Strings.errorBlank);
    expect(errors[FormFieldKeys.body], Strings.errorRequired);
  });

  test('delay must be between 0 and 300', () {
    final errors = validator.validate(valid.copyWith(delaySeconds: '301'));
    expect(errors[FormFieldKeys.delay], Strings.errorRange(0, 300));
  });

  test('normal image URL must be https', () {
    final errors = validator.validate(
      valid.copyWith(imageUrl: 'http://example.com/a.png'),
    );
    expect(errors[FormFieldKeys.imageUrl], Strings.errorHttpsUrl);
  });

  test('additional info JSON must be a valid object in JSON mode', () {
    final errors = validator.validate(
      valid.copyWith(
        additionalInfoMode: AdditionalInfoMode.json,
        additionalInfoJson: '{"a": ',
      ),
    );
    expect(
      errors[FormFieldKeys.additionalInfoJson],
      startsWith('Invalid JSON'),
    );
  });

  test('additional info keys must be unique and present', () {
    final errors = validator.validate(
      valid.copyWith(
        additionalInfoPairs: const [
          KeyValueDraft(uid: 1, key: 'a', value: '1'),
          KeyValueDraft(uid: 2, key: 'a', value: '2'),
          KeyValueDraft(uid: 3, key: '', value: 'orphan'),
        ],
      ),
    );
    expect(errors[FormFieldKeys.pairKey(2)], Strings.errorDuplicateKey);
    expect(errors[FormFieldKeys.pairKey(3)], Strings.errorKeyRequired);
    expect(errors.containsKey(FormFieldKeys.pairKey(1)), isFalse);
  });

  group('with_options', () {
    final base = valid.copyWith(type: NotificationType.withOptions);

    test('requires 1 to 3 options', () {
      expect(
        validator.validate(base)[FormFieldKeys.options],
        Strings.errorOptionsCount,
      );
      final four = base.copyWith(
        options: [
          for (var i = 0; i < 4; i++)
            OptionDraft(uid: i, label: 'L$i', actionId: 'a${'b' * i}'),
        ],
      );
      expect(
        validator.validate(four)[FormFieldKeys.options],
        Strings.errorOptionsCount,
      );
    });

    test('validates labels and action IDs, including uniqueness', () {
      final errors = validator.validate(
        base.copyWith(
          options: const [
            OptionDraft(uid: 1, label: 'Accept', actionId: 'accept'),
            OptionDraft(uid: 2, label: 'Again', actionId: 'accept'),
            OptionDraft(uid: 3, label: '', actionId: 'Bad-ID'),
          ],
        ),
      );
      expect(errors[FormFieldKeys.optionActionId(1)], isNull);
      expect(
        errors[FormFieldKeys.optionActionId(2)],
        Strings.errorActionIdDuplicate,
      );
      expect(errors[FormFieldKeys.optionLabel(3)], Strings.errorRequired);
      expect(
        errors[FormFieldKeys.optionActionId(3)],
        Strings.errorActionIdFormat,
      );
    });

    test('label is limited to 20 characters', () {
      final errors = validator.validate(
        base.copyWith(
          options: [OptionDraft(uid: 1, label: 'x' * 21, actionId: 'ok')],
        ),
      );
      expect(errors[FormFieldKeys.optionLabel(1)], Strings.errorMaxLength(20));
    });
  });

  group('with_progress', () {
    final base = valid.copyWith(type: NotificationType.withProgress);

    test('duration must be between 1 and 3600', () {
      expect(validator.validate(base.copyWith(durationSeconds: '1')), isEmpty);
      expect(
        validator.validate(
          base.copyWith(durationSeconds: '0'),
        )[FormFieldKeys.duration],
        Strings.errorRange(1, 3600),
      );
      expect(
        validator.validate(
          base.copyWith(durationSeconds: '3601'),
        )[FormFieldKeys.duration],
        Strings.errorRange(1, 3600),
      );
    });

    test('update interval is optional but must be in range', () {
      expect(validator.validate(base.copyWith(updateIntervalMs: '')), isEmpty);
      expect(
        validator.validate(
          base.copyWith(updateIntervalMs: '50'),
        )[FormFieldKeys.updateInterval],
        isNotNull,
      );
    });
  });

  group('advanced', () {
    final base = valid.copyWith(type: NotificationType.advanced);

    test('requires at least one sub-type', () {
      expect(
        validator.validate(base)[FormFieldKeys.subTypes],
        Strings.errorSubTypesRequired,
      );
    });

    test('big picture requires an https image URL', () {
      final draft = base.copyWith(subTypes: {AdvancedSubType.bigPicture});
      expect(
        validator.validate(draft)[FormFieldKeys.imageUrl],
        Strings.errorRequired,
      );
      expect(
        validator.validate(draft.copyWith(imageUrl: 'https://a.com/b.png')),
        isEmpty,
      );
    });

    test('scheduled requires a future date or a delay', () {
      final draft = base.copyWith(subTypes: {AdvancedSubType.scheduled});
      expect(
        validator.validate(draft)[FormFieldKeys.scheduledAt],
        Strings.errorScheduleMissing,
      );
      expect(validator.validate(draft.copyWith(delaySeconds: '5')), isEmpty);
      expect(
        validator.validate(
          draft.copyWith(scheduledAt: now.subtract(const Duration(minutes: 1))),
        )[FormFieldKeys.scheduledAt],
        Strings.errorScheduleInPast,
      );
      expect(
        validator.validate(
          draft.copyWith(scheduledAt: now.add(const Duration(minutes: 1))),
        ),
        isEmpty,
      );
    });

    test('grouped requires a key and a count from 2 to 5', () {
      final draft = base.copyWith(
        subTypes: {AdvancedSubType.grouped},
        groupCount: '6',
      );
      final errors = validator.validate(draft);
      expect(errors[FormFieldKeys.groupKey], Strings.errorRequired);
      expect(errors[FormFieldKeys.groupCount], Strings.errorRange(2, 5));
    });

    test('custom payload requires a JSON object', () {
      final draft = base.copyWith(subTypes: {AdvancedSubType.customPayload});
      expect(
        validator.validate(draft)[FormFieldKeys.customPayload],
        Strings.errorRequired,
      );
      expect(
        validator.validate(draft.copyWith(customPayloadJson: '{"a": 1}')),
        isEmpty,
      );
    });

    test('inline reply and expandable text need no extra input', () {
      final draft = base.copyWith(
        subTypes: {AdvancedSubType.inlineReply, AdvancedSubType.expandableText},
      );
      expect(validator.validate(draft), isEmpty);
    });
  });

  test('fields of other types are ignored', () {
    final draft = valid.copyWith(
      type: NotificationType.normal,
      durationSeconds: 'oops',
      options: const [OptionDraft(uid: 1)],
    );
    expect(validator.validate(draft), isEmpty);
  });
}
