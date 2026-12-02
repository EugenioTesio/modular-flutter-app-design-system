// Feature: The package depends at runtime on the Flutter SDK only, so an app
// that depends on design_system pulls in nothing else, and lib/ imports only
// Dart, Flutter, and its own files.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

void main() {
  group('Given the design system package', () {
    test('When its runtime dependencies are read, '
        'Then the only one is flutter', () {
      // Given
      final pubspec =
          loadYaml(File('pubspec.yaml').readAsStringSync()) as YamlMap;

      // When
      final runtime = (pubspec['dependencies'] as YamlMap).keys.toSet();

      // Then
      expect(runtime, {'flutter'});
    });

    test('When the files under lib/ are scanned for directives, '
        'Then every package import is flutter or design_system', () {
      // Given
      final directive = RegExp(
        r'''^\s*(?:import|export|part)\s+['"]package:(\w+)/''',
        multiLine: true,
      );
      final files = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'));

      // When
      final offenders = [
        for (final file in files)
          for (final match in directive.allMatches(file.readAsStringSync()))
            if (!const {'flutter', 'design_system'}.contains(match.group(1)))
              '${file.path}: package:${match.group(1)}',
      ];

      // Then
      expect(offenders, isEmpty);
    });
  });
}
