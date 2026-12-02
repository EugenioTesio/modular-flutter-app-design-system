// Feature: The brand schema is one list of required tokens, and the README
// and the brand-file guide describe that same list.
import 'dart:io';

import 'package:design_system/src/brand/ds_brand_schema.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Given the brand schema', () {
    final tokens = DsBrandSchema.tokens;

    test('When its paths are listed, Then none repeats', () {
      // Given
      final paths = [for (final token in tokens) token.path];

      // When
      final unique = paths.toSet();

      // Then
      expect(unique, hasLength(paths.length));
    });

    test('When the README is read, '
        'Then it states the number of required token paths', () {
      // Given
      final readme = File('README.md').readAsStringSync();

      // When
      final statement =
          'Brand-schema version ${DsBrandSchema.version} requires '
          '${tokens.length} token paths.';

      // Then
      expect(readme, contains(statement));
    });

    test('When the brand-file guide is read, '
        'Then its table names every token group with its type', () {
      // Given
      final guide = File('doc/brand-files.md').readAsStringSync();
      final rows = guide
          .split('\n')
          .where((line) => line.startsWith('| '))
          .toList();

      // When
      final missing = <String>{
        for (final token in tokens)
          if (!rows.any(
            (row) =>
                row.contains('`${_GuideGroups.of(token.path)}') &&
                row.endsWith('| `${token.type.name}` |'),
          ))
            token.path,
      };

      // Then
      expect(missing, isEmpty);
    });

    test('When an opacity is checked, Then only 0 to 1 is allowed', () {
      // Given
      final opacity = tokens.firstWhere(
        (token) => token.path == 'opacity.hovered',
      );

      // When / Then
      expect(opacity.allows(0), isTrue);
      expect(opacity.allows(1), isTrue);
      expect(opacity.allows(1.01), isFalse);
      expect(opacity.allows(-0.01), isFalse);
    });
  });
}

/// Group names as the brand-file guide's table writes them.
abstract final class _GuideGroups {
  /// Returns the group of [path] as the guide's table starts it, such as
  /// `color.brand` for `color.brand.600` and `spacing` for `spacing.md`.
  ///
  /// Parameters:
  /// * [path] - A token's dot path.
  static String of(String path) {
    final segments = path.split('.');
    return segments.first == 'color'
        ? '${segments[0]}.${segments[1]}'
        : segments.first;
  }
}
