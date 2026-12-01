// Feature: Every component in the catalog is covered by the shared test
// cases and by its own test files, so the accessibility harness, the golden
// matrix, the guidelines test, and the QA tests all check it.
import 'dart:io';

import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/ds_component_cases.dart';
import '../support/ds_golden_matrix.dart';
import '../support/ds_qa_cases.dart';

void main() {
  final catalogNames = [for (final info in DsComponentCatalog.all) info.name];

  group('Given the component catalog', () {
    test('When the shared component cases are listed, '
        'Then they hold every component in catalog order', () {
      // Given
      final expected = catalogNames;

      // When
      final listed = [
        for (final cases in DsComponentCases.all) cases.info.name,
      ];

      // Then
      expect(listed, expected);
    });

    test("When each component's shared cases are read, "
        'Then it has at least one state', () {
      // Given
      final all = DsComponentCases.all;

      // When
      final withoutStates = [
        for (final cases in all)
          if (cases.states.isEmpty) cases.info.name,
      ];

      // Then
      expect(withoutStates, isEmpty);
    });

    test('When the QA cases are listed, '
        'Then every component has at least one', () {
      // Given
      final covered = {for (final qaCase in DsQaCases.all) qaCase.info.name};

      // When
      final uncovered = catalogNames.where((name) => !covered.contains(name));

      // Then
      expect(uncovered, isEmpty);
    });

    test('When the component test files are read, Then each component has a '
        'behavior test that runs the accessibility harness and a golden test '
        'that runs the golden matrix', () {
      // Given
      final problems = <String>[];

      // When
      for (final info in DsComponentCatalog.all) {
        final base = 'test/components/${DsGoldenMatrix.componentFolder(info)}';
        problems.addAll([
          ?_ComponentCoverage.problemWith(
            '${base}_test.dart',
            'DsA11yHarness.describeRules(',
          ),
          ?_ComponentCoverage.problemWith(
            '${base}_golden_test.dart',
            'DsGoldenMatrix.describeGoldens(',
          ),
        ]);
      }

      // Then
      expect(problems, isEmpty);
    });
  });
}

/// Checks of the test files that cover a component.
abstract final class _ComponentCoverage {
  /// Returns what is wrong with the test file at [path], or null when it
  /// exists and calls [call].
  static String? problemWith(String path, String call) {
    final file = File(path);
    if (!file.existsSync()) return '$path: missing';
    if (!file.readAsStringSync().contains(call)) {
      return '$path: never calls $call…)';
    }
    return null;
  }
}
