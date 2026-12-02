// Feature: Every brand parser shares how brand-file text is decoded: text
// that is not a JSON object is rejected as malformed, and anything else is
// handed to the format's parseMap.
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';

/// Parser for a made-up format that records what [parseMap] receives.
final class _RecordingBrandParser extends DsBrandParser {
  _RecordingBrandParser();

  /// Maps [parseMap] received, in order.
  final List<Map<String, Object?>> received = [];

  @override
  DsBrandParseResult parseMap(Map<String, Object?> map) {
    received.add(map);
    return const DsBrandParseSuccess(DsBrand.whiteLabel);
  }
}

void main() {
  group('Given a parser for another format', () {
    late _RecordingBrandParser parser;

    setUp(() => parser = _RecordingBrandParser());

    test('When the text is not JSON, Then there is one malformedFile '
        'problem for the whole file, and parseMap is not called', () {
      // Given
      const json = '{"color": ';

      // When
      final result = parser.parseJson(json);

      // Then
      final failure = result as DsBrandParseFailure;
      expect(failure.exceptions, hasLength(1));
      expect(failure.exceptions.single.path, '');
      expect(
        failure.exceptions.single.type,
        DsBrandParseExceptionType.malformedFile,
      );
      expect(failure.exceptions.single.message, contains('not valid JSON'));
      expect(parser.received, isEmpty);
    });

    for (final json in ['[]', '42', '"brand"', 'null']) {
      test('When the root is $json instead of an object, Then there is one '
          'malformedFile problem, and parseMap is not called', () {
        // Given / When
        final result = parser.parseJson(json);

        // Then
        final failure = result as DsBrandParseFailure;
        expect(failure.exceptions.single.path, '');
        expect(
          failure.exceptions.single.type,
          DsBrandParseExceptionType.malformedFile,
        );
        expect(
          failure.exceptions.single.message,
          'The root of the file must be a JSON object.',
        );
        expect(parser.received, isEmpty);
      });
    }

    test('When the text is a JSON object, Then parseMap receives the decoded '
        'map, and its result is returned unchanged', () {
      // Given
      const json = '{"name": "Partner", "spacing": {"md": 16}}';

      // When
      final result = parser.parseJson(json);

      // Then
      expect(parser.received, [
        {
          'name': 'Partner',
          'spacing': {'md': 16},
        },
      ]);
      expect(result, isA<DsBrandParseSuccess>());
      expect((result as DsBrandParseSuccess).brand, DsBrand.whiteLabel);
    });
  });
}
