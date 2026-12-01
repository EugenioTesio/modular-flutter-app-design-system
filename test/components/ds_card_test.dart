// Feature: DsCard groups padded content and, when tappable, is one labeled
// target
// (contracts/design-system.md, D1–D4; data-model.md Design System row
// "Molecules").
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/ds_a11y_harness.dart';
import '../support/ds_component_cases.dart';

void main() {
  group('Given a DsCard', () {
    DsA11yHarness.describeRules(DsComponentCases.card.states);

    testWidgets('When a tappable card is tapped, '
        'Then onTap runs and screen readers see one labeled button', (
      tester,
    ) async {
      // Given
      var taps = 0;
      await DsA11yHarness.pump(
        tester,
        DsCard(
          onTap: () => taps++,
          semanticsLabel: 'Open checking',
          child: const Column(children: [Text('Checking'), Text('1,250')]),
        ),
        theme: DsTheme.light(),
      );

      // When
      await tester.tap(find.byType(DsCard));
      await tester.pump();

      // Then
      expect(taps, 1);
      expect(find.bySemanticsLabel('Open checking'), findsOneWidget);
      expect(find.bySemanticsLabel('1,250'), findsNothing);
      expect(
        tester.getSize(find.byType(DsCard)).height,
        greaterThanOrEqualTo(kMinInteractiveDimension),
      );
    });

    testWidgets('When a tappable card has no semanticsLabel, '
        'Then its text is the spoken label of one button', (tester) async {
      // Given
      final card = DsCard(onTap: () {}, child: const Text('Savings account'));

      // When
      await DsA11yHarness.pump(tester, card, theme: DsTheme.light());

      // Then
      expect(
        tester.getSemantics(find.byType(DsCard)),
        isSemantics(
          label: 'Savings account',
          isButton: true,
          hasTapAction: true,
        ),
      );
      expect(find.bySemanticsLabel('Savings account'), findsOneWidget);
    });

    testWidgets('When padding is null, '
        'Then the content is inset by the brand md spacing on every side', (
      tester,
    ) async {
      // Given
      const card = DsCard(child: Text('Checking account', key: _contentKey));

      // When
      await DsA11yHarness.pump(tester, card, theme: DsTheme.light());

      // Then
      final md = DsBrand.whiteLabel.spacing.md;
      _CardInsets.expectInsets(
        tester,
        left: md,
        top: md,
        right: md,
        bottom: md,
      );
    });

    testWidgets('When padding is set, '
        'Then the content is inset by that padding instead', (tester) async {
      // Given
      final spacing = DsBrand.whiteLabel.spacing;
      final card = DsCard(
        padding: spacing.symmetric(
          horizontal: DsSpacingStep.xl,
          vertical: DsSpacingStep.xs,
        ),
        child: const Text('Checking account', key: _contentKey),
      );

      // When
      await DsA11yHarness.pump(tester, card, theme: DsTheme.light());

      // Then
      _CardInsets.expectInsets(
        tester,
        left: spacing.xl,
        top: spacing.xs,
        right: spacing.xl,
        bottom: spacing.xs,
      );
    });

    testWidgets('When a card is built, '
        'Then it uses the surface and border roles', (tester) async {
      // Given
      final colors = DsTheme.dark().extension<DsTokens>()!.colors;

      // When
      await DsA11yHarness.pump(
        tester,
        const DsCard(child: Text('Checking')),
        theme: DsTheme.dark(),
      );

      // Then
      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(DsCard),
          matching: find.byType(Material),
        ),
      );
      expect(material.color, colors.surface);
      expect((material.shape! as OutlinedBorder).side.color, colors.border);
    });
  });
}

/// Key of the content inside the card in the padding tests.
const Key _contentKey = Key('content');

/// Checks for the space between a card's edges and its content.
abstract final class _CardInsets {
  /// Expects the content found by [_contentKey] to sit [left], [top],
  /// [right], and [bottom] logical pixels inside the card's edges.
  static void expectInsets(
    WidgetTester tester, {
    required double left,
    required double top,
    required double right,
    required double bottom,
  }) {
    final card = tester.getRect(find.byType(DsCard));
    final content = tester.getRect(find.byKey(_contentKey));
    expect(content.left - card.left, left, reason: 'left inset');
    expect(content.top - card.top, top, reason: 'top inset');
    expect(card.right - content.right, right, reason: 'right inset');
    expect(card.bottom - content.bottom, bottom, reason: 'bottom inset');
  }
}
