import 'package:flutter_test/flutter_test.dart';
import 'package:push_notification_simulator/core/json_utils.dart';
import 'package:push_notification_simulator/core/strings.dart';
import 'package:push_notification_simulator/core/validators.dart';

void main() {
  group('Validators.requiredText', () {
    test('rejects empty and whitespace-only values', () {
      expect(Validators.requiredText('', maxLength: 10), Strings.errorRequired);
      expect(Validators.requiredText('   ', maxLength: 10), Strings.errorBlank);
    });

    test('enforces the maximum length', () {
      expect(
        Validators.requiredText('abcdef', maxLength: 5),
        Strings.errorMaxLength(5),
      );
      expect(Validators.requiredText('abcde', maxLength: 5), isNull);
    });
  });

  group('Validators.optionalText', () {
    test('accepts empty values but enforces the maximum length', () {
      expect(Validators.optionalText('', maxLength: 3), isNull);
      expect(Validators.optionalText('abcd', maxLength: 3), isNotNull);
    });
  });

  group('Validators.integerInRange', () {
    test('accepts values inside the range', () {
      expect(Validators.integerInRange('1', min: 1, max: 3600), isNull);
      expect(Validators.integerInRange('3600', min: 1, max: 3600), isNull);
    });

    test('rejects values outside the range', () {
      expect(
        Validators.integerInRange('0', min: 1, max: 3600),
        Strings.errorRange(1, 3600),
      );
      expect(
        Validators.integerInRange('3601', min: 1, max: 3600),
        Strings.errorRange(1, 3600),
      );
    });

    test('rejects non-integers', () {
      expect(
        Validators.integerInRange('1.5', min: 0, max: 10),
        Strings.errorNotInteger,
      );
      expect(
        Validators.integerInRange('abc', min: 0, max: 10),
        Strings.errorNotInteger,
      );
    });

    test('handles empty values according to required', () {
      expect(
        Validators.integerInRange('', min: 0, max: 10),
        Strings.errorRequired,
      );
      expect(
        Validators.integerInRange('', min: 0, max: 10, required: false),
        isNull,
      );
    });
  });

  group('Validators.httpsUrl', () {
    test('accepts https URLs with a host', () {
      expect(Validators.httpsUrl('https://example.com/a.png'), isNull);
    });

    test('rejects http, missing host and garbage', () {
      expect(Validators.httpsUrl('http://example.com'), Strings.errorHttpsUrl);
      expect(Validators.httpsUrl('https://'), Strings.errorHttpsUrl);
      expect(Validators.httpsUrl('not a url'), Strings.errorHttpsUrl);
      expect(Validators.httpsUrl('https://nohost'), Strings.errorHttpsUrl);
    });

    test('empty is valid unless required', () {
      expect(Validators.httpsUrl(''), isNull);
      expect(Validators.httpsUrl('', required: true), Strings.errorRequired);
    });
  });

  group('Validators.jsonObject', () {
    test('accepts JSON objects', () {
      expect(Validators.jsonObject('{"a": 1}'), isNull);
    });

    test('rejects invalid JSON and non-objects', () {
      expect(Validators.jsonObject('{"a": }'), startsWith('Invalid JSON'));
      expect(Validators.jsonObject('[1, 2]'), startsWith('Invalid JSON'));
    });

    test('empty is valid unless required', () {
      expect(Validators.jsonObject('  '), isNull);
      expect(Validators.jsonObject('', required: true), Strings.errorRequired);
    });
  });

  group('Validators.actionId', () {
    test('accepts lowercase letters and underscores', () {
      expect(Validators.actionId('mark_as_read'), isNull);
    });

    test('rejects other characters', () {
      expect(Validators.actionId('Mark'), Strings.errorActionIdFormat);
      expect(Validators.actionId('read1'), Strings.errorActionIdFormat);
      expect(Validators.actionId('mark-read'), Strings.errorActionIdFormat);
      expect(Validators.actionId(''), Strings.errorRequired);
    });

    test('rejects the reserved prefix', () {
      expect(Validators.actionId('pns_custom'), Strings.errorActionIdReserved);
    });
  });

  test('Validators.futureDate', () {
    final now = DateTime(2026, 1, 1, 12);
    expect(
      Validators.futureDate(now.add(const Duration(seconds: 1)), now),
      isNull,
    );
    expect(Validators.futureDate(now, now), Strings.errorScheduleInPast);
  });

  group('JsonUtils', () {
    test('tryParseObject returns maps only', () {
      expect(JsonUtils.tryParseObject('{"a": 1}'), {'a': 1});
      expect(JsonUtils.tryParseObject('[1]'), isNull);
      expect(JsonUtils.tryParseObject('{'), isNull);
    });

    test('pretty indents with two spaces', () {
      expect(JsonUtils.pretty({'a': 1}), '{\n  "a": 1\n}');
    });
  });
}
