import '../../../core/constants.dart';
import '../../../core/strings.dart';
import '../../../core/validators.dart';
import 'models/notification_enums.dart';
import 'notification_draft.dart';

/// Keys that identify form fields in a validation error map.
abstract final class FormFieldKeys {
  /// Title field.
  static const String title = 'title';

  /// Subtitle field.
  static const String subtitle = 'subtitle';

  /// Body field.
  static const String body = 'body';

  /// Image URL field.
  static const String imageUrl = 'imageUrl';

  /// Additional info JSON editor.
  static const String additionalInfoJson = 'additionalInfoJson';

  /// Delay field.
  static const String delay = 'delay';

  /// The options list as a whole.
  static const String options = 'options';

  /// Estimated duration field.
  static const String duration = 'duration';

  /// Update interval field.
  static const String updateInterval = 'updateInterval';

  /// Completion text field.
  static const String completionText = 'completionText';

  /// Sub-type selector.
  static const String subTypes = 'subTypes';

  /// Scheduled date picker.
  static const String scheduledAt = 'scheduledAt';

  /// Group key field.
  static const String groupKey = 'groupKey';

  /// Group count field.
  static const String groupCount = 'groupCount';

  /// Expanded text field.
  static const String expandedText = 'expandedText';

  /// Custom payload JSON field.
  static const String customPayload = 'customPayload';

  /// Label field of the option with [uid].
  static String optionLabel(int uid) => 'option.$uid.label';

  /// Action ID field of the option with [uid].
  static String optionActionId(int uid) => 'option.$uid.actionId';

  /// Key field of the additional-info pair with [uid].
  static String pairKey(int uid) => 'pair.$uid.key';
}

/// Validates a [NotificationDraft] and reports errors per field.
///
/// Combines the single-field rules from [Validators] with cross-field rules
/// such as unique action IDs and sub-type requirements. Fields that do not
/// apply to the selected type are not validated.
class DraftValidator {
  /// Creates a validator. [now] supplies the current time and can be
  /// replaced in tests.
  const DraftValidator({DateTime Function()? now}) : _now = now;

  final DateTime Function()? _now;

  /// Validates [draft].
  ///
  /// Returns a map from [FormFieldKeys] to error messages. An empty map
  /// means the draft is valid.
  Map<String, String> validate(NotificationDraft draft) {
    final errors = <String, String>{};
    void check(String key, String? error) {
      if (error != null) errors[key] = error;
    }

    check(
      FormFieldKeys.title,
      Validators.requiredText(
        draft.title,
        maxLength: AppConstants.titleMaxLength,
      ),
    );
    check(
      FormFieldKeys.subtitle,
      Validators.optionalText(
        draft.subtitle,
        maxLength: AppConstants.subtitleMaxLength,
      ),
    );
    check(
      FormFieldKeys.body,
      Validators.requiredText(
        draft.body,
        maxLength: AppConstants.bodyMaxLength,
      ),
    );
    check(
      FormFieldKeys.delay,
      Validators.integerInRange(
        draft.delaySeconds,
        min: AppConstants.delayMinSeconds,
        max: AppConstants.delayMaxSeconds,
        required: false,
      ),
    );
    _validateAdditionalInfo(draft, errors);

    switch (draft.type) {
      case NotificationType.normal:
        check(FormFieldKeys.imageUrl, Validators.httpsUrl(draft.imageUrl));
      case NotificationType.withOptions:
        _validateOptions(draft, errors);
      case NotificationType.withProgress:
        _validateProgress(draft, errors);
      case NotificationType.advanced:
        _validateAdvanced(draft, errors);
    }
    return errors;
  }

  void _validateAdditionalInfo(
    NotificationDraft draft,
    Map<String, String> errors,
  ) {
    switch (draft.additionalInfoMode) {
      case AdditionalInfoMode.json:
        final error = Validators.jsonObject(draft.additionalInfoJson);
        if (error != null) errors[FormFieldKeys.additionalInfoJson] = error;
      case AdditionalInfoMode.keyValue:
        final seen = <String>{};
        for (final pair in draft.additionalInfoPairs) {
          final key = pair.key.trim();
          if (key.isEmpty) {
            if (pair.value.trim().isNotEmpty) {
              errors[FormFieldKeys.pairKey(pair.uid)] =
                  Strings.errorKeyRequired;
            }
          } else if (!seen.add(key)) {
            errors[FormFieldKeys.pairKey(pair.uid)] = Strings.errorDuplicateKey;
          }
        }
    }
  }

  void _validateOptions(NotificationDraft draft, Map<String, String> errors) {
    final count = draft.options.length;
    if (count < AppConstants.minOptions || count > AppConstants.maxOptions) {
      errors[FormFieldKeys.options] = Strings.errorOptionsCount;
    }
    final seen = <String>{};
    for (final option in draft.options) {
      final labelError = Validators.requiredText(
        option.label,
        maxLength: AppConstants.optionLabelMaxLength,
      );
      if (labelError != null) {
        errors[FormFieldKeys.optionLabel(option.uid)] = labelError;
      }
      final idError = Validators.actionId(option.actionId);
      if (idError != null) {
        errors[FormFieldKeys.optionActionId(option.uid)] = idError;
      } else if (!seen.add(option.actionId)) {
        errors[FormFieldKeys.optionActionId(option.uid)] =
            Strings.errorActionIdDuplicate;
      }
    }
  }

  void _validateProgress(NotificationDraft draft, Map<String, String> errors) {
    final durationError = Validators.integerInRange(
      draft.durationSeconds,
      min: AppConstants.progressMinSeconds,
      max: AppConstants.progressMaxSeconds,
    );
    if (durationError != null) errors[FormFieldKeys.duration] = durationError;

    final intervalError = Validators.integerInRange(
      draft.updateIntervalMs,
      min: AppConstants.progressMinIntervalMs,
      max: AppConstants.progressMaxIntervalMs,
      required: false,
    );
    if (intervalError != null) {
      errors[FormFieldKeys.updateInterval] = intervalError;
    }

    final completionError = Validators.optionalText(
      draft.completionText,
      maxLength: AppConstants.completionTextMaxLength,
    );
    if (completionError != null) {
      errors[FormFieldKeys.completionText] = completionError;
    }
  }

  void _validateAdvanced(NotificationDraft draft, Map<String, String> errors) {
    if (draft.subTypes.isEmpty) {
      errors[FormFieldKeys.subTypes] = Strings.errorSubTypesRequired;
      return;
    }
    if (draft.subTypes.contains(AdvancedSubType.bigPicture)) {
      final error = Validators.httpsUrl(draft.imageUrl, required: true);
      if (error != null) errors[FormFieldKeys.imageUrl] = error;
    }
    if (draft.subTypes.contains(AdvancedSubType.expandableText)) {
      final error = Validators.optionalText(
        draft.expandedText,
        maxLength: AppConstants.expandedTextMaxLength,
      );
      if (error != null) errors[FormFieldKeys.expandedText] = error;
    }
    if (draft.subTypes.contains(AdvancedSubType.scheduled)) {
      final scheduledAt = draft.scheduledAt;
      if (scheduledAt != null) {
        final error = Validators.futureDate(
          scheduledAt,
          (_now ?? DateTime.now)(),
        );
        if (error != null) errors[FormFieldKeys.scheduledAt] = error;
      } else if (draft.parsedDelaySeconds <= 0) {
        errors[FormFieldKeys.scheduledAt] = Strings.errorScheduleMissing;
      }
    }
    if (draft.subTypes.contains(AdvancedSubType.grouped)) {
      final keyError = Validators.requiredText(
        draft.groupKey,
        maxLength: AppConstants.groupKeyMaxLength,
      );
      if (keyError != null) errors[FormFieldKeys.groupKey] = keyError;
      final countError = Validators.integerInRange(
        draft.groupCount,
        min: AppConstants.groupMinCount,
        max: AppConstants.groupMaxCount,
      );
      if (countError != null) errors[FormFieldKeys.groupCount] = countError;
    }
    if (draft.subTypes.contains(AdvancedSubType.customPayload)) {
      final error = Validators.jsonObject(
        draft.customPayloadJson,
        required: true,
      );
      if (error != null) errors[FormFieldKeys.customPayload] = error;
    }
  }
}
