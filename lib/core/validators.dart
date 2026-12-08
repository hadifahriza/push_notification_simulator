import 'constants.dart';
import 'json_utils.dart';
import 'strings.dart';

/// Pure, reusable field validators.
///
/// Each validator returns `null` when the value is valid, or a user-facing
/// error message otherwise. They are free of Flutter dependencies so they can
/// be unit tested and reused by the domain layer.
abstract final class Validators {
  static final RegExp _actionIdPattern = RegExp(r'^[a-z_]+$');

  /// Validates a required text field.
  ///
  /// [value] must contain at least one non-whitespace character and be at
  /// most [maxLength] characters long.
  static String? requiredText(String value, {required int maxLength}) {
    if (value.isEmpty) return Strings.errorRequired;
    if (value.trim().isEmpty) return Strings.errorBlank;
    if (value.length > maxLength) return Strings.errorMaxLength(maxLength);
    return null;
  }

  /// Validates an optional text field: empty is allowed, otherwise [value]
  /// must be at most [maxLength] characters long.
  static String? optionalText(String value, {required int maxLength}) {
    if (value.length > maxLength) return Strings.errorMaxLength(maxLength);
    return null;
  }

  /// Validates that [value] is a whole number between [min] and [max]
  /// (inclusive).
  ///
  /// When [required] is `false`, an empty value is valid.
  static String? integerInRange(
    String value, {
    required int min,
    required int max,
    bool required = true,
  }) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return required ? Strings.errorRequired : null;
    final parsed = int.tryParse(trimmed);
    if (parsed == null) return Strings.errorNotInteger;
    if (parsed < min || parsed > max) return Strings.errorRange(min, max);
    return null;
  }

  /// Validates an https URL with a host.
  ///
  /// When [required] is `false`, an empty value is valid.
  static String? httpsUrl(String value, {bool required = false}) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return required ? Strings.errorRequired : null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        (!uri.host.contains('.') && uri.host != 'localhost')) {
      return Strings.errorHttpsUrl;
    }
    return null;
  }

  /// Validates that [value] is a JSON object.
  ///
  /// When [required] is `false`, an empty (or whitespace-only) value is
  /// valid.
  static String? jsonObject(String value, {bool required = false}) {
    if (value.trim().isEmpty) return required ? Strings.errorRequired : null;
    final error = JsonUtils.describeObjectError(value);
    return error == null ? null : Strings.errorJson(error);
  }

  /// Validates an action identifier: required, lowercase letters and
  /// underscores only, at most [AppConstants.actionIdMaxLength] characters,
  /// and not using the reserved prefix.
  static String? actionId(String value) {
    if (value.isEmpty) return Strings.errorRequired;
    if (value.length > AppConstants.actionIdMaxLength) {
      return Strings.errorMaxLength(AppConstants.actionIdMaxLength);
    }
    if (!_actionIdPattern.hasMatch(value)) return Strings.errorActionIdFormat;
    if (value.startsWith(AppConstants.reservedActionPrefix)) {
      return Strings.errorActionIdReserved;
    }
    return null;
  }

  /// Validates that [value] is strictly after [now].
  static String? futureDate(DateTime value, DateTime now) =>
      value.isAfter(now) ? null : Strings.errorScheduleInPast;
}
