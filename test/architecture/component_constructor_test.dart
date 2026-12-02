// Feature: No component takes a brand or tokens through its constructor;
// every component reads them from the nearest brand.
import 'package:flutter_test/flutter_test.dart';

import '../support/ds_source_files.dart';

void main() {
  group('Given the component source files', () {
    test('When their fields are scanned, '
        'Then none holds a brand, tokens, or a token group', () {
      // Given
      final field = RegExp(
        r'^\s*final\s+(DsBrand|DsTokens|DsColors|DsTypography|DsSpacing|'
        r'DsRadius|DsBorderWidths|DsStateOpacities|DsIconSizes|DsBrandColors|'
        r'DsBrandTypography|DsBrandScale|DsNeutralScale|DsFeedbackScale|'
        r'DsTypeStyle)\??\s+\w+;',
        multiLine: true,
      );
      final files = DsSourceFiles.dartFiles('lib/src/components');

      // When
      final offenders = [
        for (final file in files)
          for (final match in field.allMatches(file.readAsStringSync()))
            '${file.path}: ${match.group(0)!.trim()}',
      ];

      // Then
      expect(offenders, isEmpty);
    });
  });
}
