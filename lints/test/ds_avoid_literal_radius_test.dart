// Feature: ds_avoid_literal_radius reports literal corner radii in lib/ code
// and suggests the radius tokens instead.
import 'package:design_system_lints/src/rules/ds_avoid_literal_radius.dart';
import 'package:test/test.dart';

import 'support/ds_rule_fixture.dart';

void main() {
  group('Given the ds_avoid_literal_radius rule', () {
    late DsRuleFixture t;

    setUp(() => t = DsRuleFixture(DsAvoidLiteralRadius.new)..setUp());

    tearDown(() => t.tearDown());

    test('When lib/ code rounds corners with literals, '
        'Then each literal is reported with the radius fix', () async {
      // Given
      const code = r'''
import 'package:flutter/painting.dart';

final a = BorderRadius.circular(41);
final b = Radius.circular(42);
''';

      // When / Then
      await t.assertDiagnostics(code, [
        t.lint(
          code.indexOf('41'),
          2,
          correctionContains: 'context.dsRadius.<step>',
        ),
        t.at(code, '42'),
      ]);
    });

    test('When lib/ code uses zero or a token read, '
        'Then nothing is reported', () async {
      // Given
      const code = r'''
import 'package:flutter/painting.dart';

BorderRadius round(double radius) => BorderRadius.circular(radius);
final square = BorderRadius.circular(0);
''';

      // When / Then
      await t.assertNoDiagnostics(code);
    });

    test('When the same literals are in a test/ file, '
        'Then nothing is reported', () async {
      // Given
      final path = t.pathOf('test/widget_test.dart');
      t.newFile(path, r'''
import 'package:flutter/painting.dart';

final a = BorderRadius.circular(41);
''');

      // When / Then
      await t.assertNoDiagnosticsInFile(path);
    });
  });
}
