// Feature: DsEmptyState explains an empty area, with or without an action.
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/ds_a11y_harness.dart';
import '../support/ds_component_cases.dart';

void main() {
  group('Given a DsEmptyState', () {
    DsA11yHarness.describeRules(DsComponentCases.emptyState.states);

    testWidgets('When it has no action, Then it shows no button', (
      tester,
    ) async {
      // Given
      const state = DsEmptyState(title: 'No transfers yet');

      // When
      await DsA11yHarness.pump(tester, state, theme: DsTheme.light());

      // Then
      expect(find.byType(DsButton), findsNothing);
      expect(find.text('No transfers yet'), findsOneWidget);
    });

    testWidgets('When its action is tapped, '
        'Then the action runs and the title is a heading', (tester) async {
      // Given
      var taps = 0;
      await DsA11yHarness.pump(
        tester,
        DsEmptyState(
          title: 'No transfers yet',
          icon: Icons.receipt_long,
          action: DsButton(label: 'New transfer', onPressed: () => taps++),
        ),
        theme: DsTheme.light(),
      );
      final semantics = tester.ensureSemantics();

      // When
      await tester.tap(find.text('New transfer'));
      await tester.pump();

      // Then
      expect(taps, 1);
      expect(
        tester
            .getSemantics(find.text('No transfers yet'))
            .flagsCollection
            .isHeader,
        isTrue,
      );
      semantics.dispose();
    });
  });

  group('Given a DsEmptyState built with the deprecated action label', () {
    testWidgets('When its action is tapped, '
        'Then a primary button runs onAction', (tester) async {
      // Given
      var taps = 0;
      await DsA11yHarness.pump(
        tester,
        DsEmptyState(
          title: 'No transfers yet',
          // ignore: deprecated_member_use_from_same_package
          actionLabel: 'New transfer',
          // ignore: deprecated_member_use_from_same_package
          onAction: () => taps++,
        ),
        theme: DsTheme.light(),
      );

      // When
      await tester.tap(find.text('New transfer'));
      await tester.pump();

      // Then
      expect(taps, 1);
      final button = tester.widget<DsButton>(find.byType(DsButton));
      expect(button.variant, DsButtonVariant.primary);
    });
  });
}
