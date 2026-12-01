// Feature: Every public component declares its metadata, and the catalog
// lists all of them, so the Widgetbook, the overlay, and the agent read one
// source. A component lives in its level's folder, and a new one starts
// experimental in the next minor release.
import 'dart:io';

import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final componentFiles = Directory('lib/src/components')
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'))
      .toList();
  final classPattern = RegExp(
    r'^final class (Ds\w+) extends (?:StatelessWidget|StatefulWidget)',
    multiLine: true,
  );

  group('Given the component source files', () {
    test('When each public component class is read, '
        'Then it declares static const info named after itself', () {
      // Given
      final missing = <String>[];

      // When
      for (final file in componentFiles) {
        final source = file.readAsStringSync();
        for (final match in classPattern.allMatches(source)) {
          final name = match.group(1)!;
          final declaresInfo = RegExp(
            r'static const DsComponentInfo info = DsComponentInfo\(\s*'
            "name: '$name'",
          ).hasMatch(source);
          if (!declaresInfo) missing.add('${file.path}: $name');
        }
      }

      // Then
      expect(missing, isEmpty);
    });

    test('When the public components are listed, '
        'Then each one is exported and in the catalog', () {
      // Given
      final library = File('lib/design_system.dart').readAsStringSync();
      final catalogNames = DsComponentCatalog.all.map((info) => info.name);

      // When
      final names = [
        for (final file in componentFiles)
          for (final match in classPattern.allMatches(file.readAsStringSync()))
            (match.group(1)!, file.path.replaceFirst('lib/', '')),
      ];

      // Then
      expect(names.map((entry) => entry.$1), unorderedEquals(catalogNames));
      for (final (_, path) in names) {
        expect(library, contains("export '$path';"));
      }
    });

    test('When each public widget class is read, Then it is final', () {
      // Given
      final anyClass = RegExp(
        r'^((?:\w+ )*)class (Ds\w+) extends (?:StatelessWidget|StatefulWidget)',
        multiLine: true,
      );

      // When
      final notFinal = [
        for (final file in componentFiles)
          for (final match in anyClass.allMatches(file.readAsStringSync()))
            if (match.group(1)!.trim() != 'final')
              '${file.path}: ${match.group(1)}class ${match.group(2)}',
      ];

      // Then
      expect(notFinal, isEmpty);
    });

    test('When each component file is located, '
        "Then it sits in its level's folder and is named after its class", () {
      // Given
      final infoByName = {
        for (final info in DsComponentCatalog.all) info.name: info,
      };

      // When
      final misplaced = [
        for (final file in componentFiles)
          for (final match in classPattern.allMatches(file.readAsStringSync()))
            if (infoByName[match.group(1)!] case final info?)
              if (file.path != _ComponentSource.expectedPath(info))
                '${file.path}: expected ${_ComponentSource.expectedPath(info)}',
      ];

      // Then
      expect(misplaced, isEmpty);
    });
  });

  group('Given the catalog of the carried-over components', () {
    test('When it is read, Then it still lists each of them at its level, '
        'stable since 0.1.0', () {
      // Given
      const expected = {
        'DsButton': DsComponentLevel.atom,
        'DsTextField': DsComponentLevel.atom,
        'DsLoadingIndicator': DsComponentLevel.atom,
        'DsCard': DsComponentLevel.molecule,
        'DsListTile': DsComponentLevel.molecule,
        'DsInlineMessage': DsComponentLevel.molecule,
        'DsEmptyState': DsComponentLevel.molecule,
        'DsPageScaffold': DsComponentLevel.template,
      };

      // When
      final infoByName = {
        for (final info in DsComponentCatalog.all) info.name: info,
      };

      // Then
      for (final MapEntry(key: name, value: level) in expected.entries) {
        final info = infoByName[name];
        expect(info?.level, level, reason: name);
        expect(info?.status, DsComponentStatus.stable, reason: name);
        expect(info?.since, '0.1.0', reason: name);
      }
    });
  });

  group('Given the whole catalog', () {
    test(
      'When its levels are read, Then it is in level order, atoms first',
      () {
        // Given
        const all = DsComponentCatalog.all;

        // When
        final levels = all.map((info) => info.level.index).toList();

        // Then
        expect(levels, [...levels]..sort());
      },
    );

    test('When a component added after the released version is read, '
        'Then it is experimental and dated the next minor release', () {
      // Given
      final released = _ComponentSource.packageVersion();
      final nextMinor = '${released.$1}.${released.$2 + 1}.0';

      // When
      final problems = [
        for (final info in DsComponentCatalog.all)
          if (_ComponentSource.isAfter(info.since, released) &&
              (info.status != DsComponentStatus.experimental ||
                  info.since != nextMinor))
            '${info.name}: ${info.status.name} since ${info.since}, '
                'expected experimental since $nextMinor',
      ];

      // Then
      expect(problems, isEmpty);
    });
  });

  group('Given component metadata', () {
    test('When a deprecated component names no removal version, '
        'Then an assertion fails', () {
      // Given
      const status = DsComponentStatus.deprecated;

      // When / Then
      expect(
        () => DsComponentInfo(
          name: 'DsOld',
          level: DsComponentLevel.atom,
          status: status,
          since: '0.1.0',
        ),
        throwsAssertionError,
      );
    });
  });
}

/// Source locations and versions the catalog tests read.
abstract final class _ComponentSource {
  /// Returns where a component's file must be, such as
  /// `lib/src/components/atoms/ds_button.dart` for `DsButton`.
  static String expectedPath(DsComponentInfo info) {
    final fileName = info.name
        .replaceAllMapped(
          RegExp('(?<=[a-z0-9])([A-Z])'),
          (match) => '_${match[1]}',
        )
        .toLowerCase();
    return 'lib/src/components/${info.level.name}s/$fileName.dart';
  }

  /// Returns the major, minor, and patch parts of the version in
  /// `pubspec.yaml`, the last version released.
  static (int, int, int) packageVersion() {
    final match = RegExp(
      r'^version: (\d+\.\d+\.\d+)',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync())!;
    return _ComponentSource.parse(match.group(1)!);
  }

  /// Whether [version] is later than [released].
  static bool isAfter(String version, (int, int, int) released) {
    final (major, minor, patch) = _ComponentSource.parse(version);
    final (releasedMajor, releasedMinor, releasedPatch) = released;
    if (major != releasedMajor) return major > releasedMajor;
    if (minor != releasedMinor) return minor > releasedMinor;
    return patch > releasedPatch;
  }

  /// Returns the parts of a `major.minor.patch` version.
  static (int, int, int) parse(String version) {
    final parts = version.split('.').map(int.parse).toList();
    return (parts[0], parts[1], parts[2]);
  }
}
