// Feature: DsInlineMessage shows each tone in its own roles.
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/ds_a11y_harness.dart';
import '../support/ds_component_cases.dart';

void main() {
  group('Given a DsInlineMessage', () {
    DsA11yHarness.describeRules(DsComponentCases.inlineMessage.states);

    for (final (name, theme) in DsA11yHarness.themes) {
      testWidgets('When each tone is built in the $name theme, '
          'Then it uses its matching background and foreground roles', (
        tester,
      ) async {
        // Given
        final colors = theme.extension<DsTokens>()!.colors;

        for (final tone in DsFeedbackTone.values) {
          // When
          await DsA11yHarness.pump(
            tester,
            DsInlineMessage(tone: tone, message: 'Message ${tone.name}'),
            theme: theme,
          );

          // Then
          final (background, foreground) = _ToneRoles.of(tone, colors);
          final box = tester.widget<DecoratedBox>(
            find.descendant(
              of: find.byType(DsInlineMessage),
              matching: find.byType(DecoratedBox),
            ),
          );
          expect((box.decoration as BoxDecoration).color, background);
          expect(
            tester.widget<Text>(find.text('Message ${tone.name}')).style!.color,
            foreground,
          );
          expect(tester.widget<Icon>(find.byType(Icon)).color, foreground);
        }
      });
    }

    testWidgets('When its action is tapped, Then the action runs', (
      tester,
    ) async {
      // Given
      var taps = 0;
      await DsA11yHarness.pump(
        tester,
        DsInlineMessage(
          message: 'Offline',
          action: DsButton(
            label: 'Retry',
            variant: DsButtonVariant.tertiary,
            onPressed: () => taps++,
          ),
        ),
        theme: DsTheme.light(),
      );

      // When
      await tester.tap(find.text('Retry'));
      await tester.pump();

      // Then
      expect(taps, 1);
    });
  });

  group('Given an error message whose action is a DsButton', () {
    for (final variant in DsButtonVariant.values) {
      testWidgets('When the ${variant.name} action renders, '
          'Then it uses the error roles instead of the action colors', (
        tester,
      ) async {
        // Given
        final colors = DsColors.fromBrand(DsBrand.whiteLabel, Brightness.light);
        final (background, foreground) = _ToneRoles.of(
          DsFeedbackTone.error,
          colors,
        );

        // When
        await DsA11yHarness.pump(
          tester,
          DsInlineMessage(
            tone: DsFeedbackTone.error,
            message: 'Offline',
            action: DsButton(
              label: 'Retry',
              variant: variant,
              onPressed: () {},
            ),
          ),
          theme: DsTheme.light(),
        );

        // Then
        final style = tester.widget<TextButton>(find.byType(TextButton)).style!;
        final label = variant == DsButtonVariant.primary
            ? background
            : foreground;
        expect(style.foregroundColor!.resolve({}), label);
        expect(
          style.backgroundColor!.resolve({}),
          variant == DsButtonVariant.primary ? foreground : Colors.transparent,
        );
      });
    }

    testWidgets('When the same button renders outside a message, '
        'Then it keeps the action colors', (tester) async {
      // Given
      final colors = DsColors.fromBrand(DsBrand.whiteLabel, Brightness.light);

      // When
      await DsA11yHarness.pump(
        tester,
        DsButton(
          label: 'Retry',
          variant: DsButtonVariant.tertiary,
          onPressed: () {},
        ),
        theme: DsTheme.light(),
      );

      // Then
      final style = tester.widget<TextButton>(find.byType(TextButton)).style!;
      expect(style.foregroundColor!.resolve({}), colors.actionPrimary);
    });
  });

  group('Given a DsInlineMessage built with the deprecated action label', () {
    testWidgets('When its action is tapped, '
        'Then a tertiary button in the tone runs onAction', (tester) async {
      // Given
      var taps = 0;
      final colors = DsColors.fromBrand(DsBrand.whiteLabel, Brightness.light);
      await DsA11yHarness.pump(
        tester,
        DsInlineMessage(
          tone: DsFeedbackTone.error,
          message: 'Offline',
          // ignore: deprecated_member_use_from_same_package
          actionLabel: 'Retry',
          // ignore: deprecated_member_use_from_same_package
          onAction: () => taps++,
        ),
        theme: DsTheme.light(),
      );

      // When
      await tester.tap(find.text('Retry'));
      await tester.pump();

      // Then
      expect(taps, 1);
      final button = tester.widget<DsButton>(find.byType(DsButton));
      expect(button.variant, DsButtonVariant.tertiary);
      final style = tester.widget<TextButton>(find.byType(TextButton)).style!;
      expect(style.foregroundColor!.resolve({}), colors.errorForeground);
    });
  });
}

/// Color roles of each feedback tone, for the inline-message tests.
abstract final class _ToneRoles {
  /// Returns the background and foreground roles of [tone] in [c].
  static (Color, Color) of(DsFeedbackTone tone, DsColors c) => switch (tone) {
    DsFeedbackTone.info => (c.infoBackground, c.infoForeground),
    DsFeedbackTone.success => (c.successBackground, c.successForeground),
    DsFeedbackTone.warning => (c.warningBackground, c.warningForeground),
    DsFeedbackTone.error => (c.errorBackground, c.errorForeground),
  };
}
