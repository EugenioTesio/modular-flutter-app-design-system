// Feature: DsLoadingIndicator announces what is loading.
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/ds_a11y_harness.dart';
import '../support/ds_component_cases.dart';

void main() {
  group('Given a DsLoadingIndicator', () {
    DsA11yHarness.describeRules(DsComponentCases.loadingIndicator.states);

    testWidgets('When it is built, Then it announces its label, has the '
        "given step's size, and uses actionPrimary", (tester) async {
      // Given
      final tokens = DsTheme.dark().extension<DsTokens>()!;
      final colors = tokens.colors;
      final large = tokens.iconSizes.lg;

      // When
      await DsA11yHarness.pump(
        tester,
        const Center(
          child: DsLoadingIndicator(
            semanticsLabel: 'Loading',
            size: DsIconSizeStep.lg,
          ),
        ),
        theme: DsTheme.dark(),
      );

      // Then
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      expect(
        tester.getSize(find.byType(DsLoadingIndicator)),
        Size(large, large),
      );
      final spinner = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(spinner.color, colors.actionPrimary);
    });

    testWidgets('When no size is given, '
        'Then it has the brand md icon size', (tester) async {
      // Given
      const indicator = Center(
        child: DsLoadingIndicator(semanticsLabel: 'Loading'),
      );

      // When
      await DsA11yHarness.pump(tester, indicator, theme: DsTheme.light());

      // Then
      final medium = DsBrand.whiteLabel.iconSizes.md;
      expect(
        tester.getSize(find.byType(DsLoadingIndicator)),
        Size(medium, medium),
      );
    });
  });
}
