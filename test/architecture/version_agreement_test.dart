// Feature: The package, the Widgetbook, the lint plugin, the README, and the
// changelog all name the same release version.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../support/ds_source_files.dart';

void main() {
  group('Given the version in pubspec.yaml', () {
    final version = DsSourceFiles.versionOf();

    test('When the Widgetbook and lint pubspecs are read, '
        'Then both have the same version', () {
      // Given
      const pubspecs = ['widgetbook/pubspec.yaml', 'lints/pubspec.yaml'];

      // When
      final versions = {
        for (final pubspec in pubspecs)
          pubspec: DsSourceFiles.versionOf(pubspec),
      };

      // Then
      expect(versions, {for (final pubspec in pubspecs) pubspec: version});
    });

    test('When the README names a release, Then it names this one', () {
      // Given
      final readme = File('README.md').readAsStringSync();

      // When
      final refs = RegExp(r'ref: v(\d+\.\d+\.\d+)')
          .allMatches(readme)
          .map((match) => match.group(1))
          .toSet();
      final schemaLine = RegExp(r'`(\d+\.\d+\.\d+)` reads version')
          .firstMatch(readme)
          ?.group(1);

      // Then
      expect(refs, {version});
      expect(schemaLine, version);
    });

    test('When the changelog is read, '
        'Then its latest release is this version', () {
      // Given
      final changelog = File('CHANGELOG.md').readAsStringSync();

      // When
      final latest = RegExp(
        r'^## \[(\d+\.\d+\.\d+)\]',
        multiLine: true,
      ).firstMatch(changelog)?.group(1);

      // Then
      expect(latest, version);
    });
  });
}
