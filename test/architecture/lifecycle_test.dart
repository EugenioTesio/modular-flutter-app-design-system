// Feature: Every component documents its lifecycle status, and every
// deprecated element names its replacement and the release that removes it,
// at least one minor release away.
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/ds_source_files.dart';

void main() {
  final libraryFiles = DsSourceFiles.dartFiles('lib');
  final componentFiles = libraryFiles
      .where((file) => file.path.startsWith('lib/src/components/'))
      .toList();
  final infoByName = {
    for (final info in DsComponentCatalog.all) info.name: info,
  };

  group('Given the documentation of every component', () {
    test('When its **Status** line is read, Then it matches info.status', () {
      // Given
      final mismatches = <String>[];
      var checked = 0;

      // When
      for (final file in componentFiles) {
        final source = file.readAsStringSync();
        for (final match in DsSourceFiles.componentClass.allMatches(source)) {
          final name = match.group(1)!;
          final status = _LifecycleSource.documentedStatus(
            source.substring(0, match.start),
          );
          final info = infoByName[name];
          checked++;
          if (info == null || status != info.status.name) {
            mismatches.add('$name: documented $status, info ${info?.status}');
          }
        }
      }

      // Then
      expect(checked, DsComponentCatalog.all.length);
      expect(mismatches, isEmpty);
    });

    test('When a component is deprecated, Then its @Deprecated message names '
        'the same removal release as its info', () {
      // Given
      final deprecated = DsComponentCatalog.all.where(
        (info) => info.status == DsComponentStatus.deprecated,
      );
      final mismatches = <String>[];

      // When
      for (final info in deprecated) {
        final file = componentFiles.singleWhere(
          (file) =>
              file.readAsStringSync().contains('final class ${info.name} '),
        );
        final declaration = RegExp(
          "@Deprecated\\('Use [^']+\\. Removed in "
          '${RegExp.escape(info.removedIn ?? '?')}'
          r"\.'\)\s*final class "
          '${info.name} ',
        );
        if (!declaration.hasMatch(file.readAsStringSync())) {
          mismatches.add(info.name);
        }
      }

      // Then
      expect(mismatches, isEmpty);
    });
  });

  group('Given every deprecated element in lib/', () {
    test('When its @Deprecated message is read, Then it reads "Use <X>. '
        'Removed in <version>." and the version is a later minor release', () {
      // Given
      final current = DsSourceFiles.packageVersion();
      final problems = <String>[];

      // When
      for (final file in libraryFiles) {
        final source = file.readAsStringSync();
        for (final annotation
            in _LifecycleSource.deprecatedAnnotation.allMatches(source)) {
          final message = _LifecycleSource.deprecationMessage.firstMatch(
            annotation.group(0)!,
          );
          if (message == null) {
            problems.add('${file.path}: ${annotation.group(0)}');
            continue;
          }
          final removedIn = message.group(2)!.split('.').map(int.parse);
          final (major, minor) = (removedIn.first, removedIn.elementAt(1));
          final isLaterMinor =
              major > current.$1 || (major == current.$1 && minor > current.$2);
          if (!isLaterMinor) {
            problems.add(
              '${file.path}: removed too soon (${message.group(2)})',
            );
          }
        }
      }

      // Then
      expect(problems, isEmpty);
    });
  });
}

/// Source patterns the lifecycle tests read.
abstract final class _LifecycleSource {
  /// A whole `@Deprecated(...)` annotation, possibly over several lines.
  static final RegExp deprecatedAnnotation = RegExp(
    r'@Deprecated\((?:[^()]|\([^()]*\))*\)',
  );

  /// The required message; group 1 is the replacement, group 2 the version.
  static final RegExp deprecationMessage = RegExp(
    r"^@Deprecated\(\s*'Use ([^']+)\. Removed in (\d+\.\d+\.\d+)\.'\s*\)$",
  );

  /// Returns the status named by the `**Status**:` line of the doc comment
  /// that ends [before], or null when there is none.
  static String? documentedStatus(String before) {
    final docLines = before
        .trimRight()
        .split('\n')
        .reversed
        .takeWhile((line) => line.trimLeft().startsWith('///'))
        .toList();
    for (final line in docLines) {
      final match = RegExp(r'\*\*Status\*\*: (\w+)\.').firstMatch(line);
      if (match != null) return match.group(1);
    }
    return null;
  }
}
