import 'dart:convert';

/// Helpers for parsing and formatting JSON entered by the user.
abstract final class JsonUtils {
  /// Parses [source] as a JSON object.
  ///
  /// Returns the decoded map, or `null` when [source] is not valid JSON or
  /// is valid JSON but not an object.
  static Map<String, dynamic>? tryParseObject(String source) {
    try {
      final decoded = jsonDecode(source);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  /// Returns a short description of why [source] is not a valid JSON object,
  /// or `null` when it is valid.
  ///
  /// The description includes the parser message and offset when available.
  static String? describeObjectError(String source) {
    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map<String, dynamic>) {
        return 'expected a JSON object ({ ... })';
      }
      return null;
    } on FormatException catch (error) {
      final offset = error.offset;
      return offset == null ? error.message : '${error.message} at $offset';
    }
  }

  /// Encodes [value] as indented JSON for display in editors and logs.
  static String pretty(Object? value) =>
      const JsonEncoder.withIndent('  ').convert(value);

  /// Encodes [value] as compact single-line JSON.
  static String compact(Object? value) => jsonEncode(value);
}
