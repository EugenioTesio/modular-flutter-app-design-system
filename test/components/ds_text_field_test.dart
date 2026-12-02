// Feature: DsTextField labels, guides, and reports errors accessibly.
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/ds_a11y_harness.dart';
import '../support/ds_component_cases.dart';

void main() {
  group('Given a DsTextField', () {
    DsA11yHarness.describeRules(DsComponentCases.textField.states);
  });

  group('Given a DsTextField with an error', () {
    testWidgets('When it is built, Then the error shows in errorForeground '
        'and is exposed to screen readers', (tester) async {
      // Given
      final colors = DsTheme.light().extension<DsTokens>()!.colors;
      const error = 'Enter an amount greater than zero.';

      // When
      await DsA11yHarness.pump(
        tester,
        const DsTextField(label: 'Amount', errorText: error),
        theme: DsTheme.light(),
      );

      // Then
      final text = tester.widget<Text>(find.text(error));
      final style = DefaultTextStyle.of(tester.element(find.text(error))).style
          .merge(text.style);
      expect(style.color, colors.errorForeground);
      expect(find.bySemanticsLabel(RegExp(error)), findsWidgets);
    });
  });

  group('Given a disabled DsTextField', () {
    testWidgets('When it is tapped, Then it takes no focus and uses the '
        'disabled roles', (tester) async {
      // Given
      final colors = DsTheme.light().extension<DsTokens>()!.colors;
      await DsA11yHarness.pump(
        tester,
        const DsTextField(label: 'Email', enabled: false),
        theme: DsTheme.light(),
      );

      // When
      await tester.tap(find.byType(DsTextField), warnIfMissed: false);
      await tester.pump();

      // Then
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.decoration!.fillColor, colors.actionDisabled);
      expect(field.style!.color, colors.textDisabled);
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isFalse,
      );
    });
  });

  group('Given an enabled DsTextField', () {
    testWidgets('When the user types, Then onChanged receives the text', (
      tester,
    ) async {
      // Given
      final changes = <String>[];
      await DsA11yHarness.pump(
        tester,
        DsTextField(label: 'Email', onChanged: changes.add),
        theme: DsTheme.light(),
      );

      // When
      await tester.enterText(find.byType(DsTextField), 'a@b.co');

      // Then
      expect(changes, ['a@b.co']);
      expect(find.bySemanticsLabel('Email'), findsOneWidget);
    });
  });

  group('Given a DsTextField with the keyboard and autofill options', () {
    testWidgets('When it is built, Then each option reaches the input', (
      tester,
    ) async {
      // Given
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      final formatter = FilteringTextInputFormatter.digitsOnly;

      // When
      await DsA11yHarness.pump(
        tester,
        DsTextField(
          label: 'Postal code',
          focusNode: focusNode,
          autofillHints: const [AutofillHints.postalCode],
          inputFormatters: [formatter],
          maxLength: 5,
          textCapitalization: TextCapitalization.characters,
        ),
        theme: DsTheme.light(),
      );

      // Then
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.focusNode, same(focusNode));
      expect(field.autofillHints, [AutofillHints.postalCode]);
      expect(field.inputFormatters, [formatter]);
      expect(field.maxLength, 5);
      expect(field.textCapitalization, TextCapitalization.characters);
      expect(find.text('0/5'), findsOneWidget);
    });

    testWidgets('When the user types letters into a digits-only field, '
        'Then only the digits stay', (tester) async {
      // Given
      await DsA11yHarness.pump(
        tester,
        DsTextField(
          label: 'Postal code',
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        theme: DsTheme.light(),
      );

      // When
      await tester.enterText(find.byType(DsTextField), 'a1b2');

      // Then
      expect(find.text('12'), findsOneWidget);
    });
  });

  group('Given an obscured DsTextField', () {
    for (final (name, field, autocorrect, suggestions) in [
      (
        'with no keyboard choices',
        const DsTextField(label: 'Password', obscureText: true),
        false,
        false,
      ),
      (
        'with suggestions turned back on',
        const DsTextField(
          label: 'Password',
          obscureText: true,
          enableSuggestions: true,
        ),
        false,
        true,
      ),
    ]) {
      testWidgets('When it is built $name, '
          'Then autocorrect is $autocorrect and suggestions are '
          '$suggestions', (tester) async {
        // Given
        final widget = field;

        // When
        await DsA11yHarness.pump(tester, widget, theme: DsTheme.light());

        // Then
        final input = tester.widget<TextField>(find.byType(TextField));
        expect(input.autocorrect, autocorrect);
        expect(input.enableSuggestions, suggestions);
      });
    }
  });

  group('Given a DsTextField that is not obscured', () {
    testWidgets('When it is built with no keyboard choices, '
        'Then autocorrect and suggestions are on', (tester) async {
      // Given
      const widget = DsTextField(label: 'Name');

      // When
      await DsA11yHarness.pump(tester, widget, theme: DsTheme.light());

      // Then
      final input = tester.widget<TextField>(find.byType(TextField));
      expect(input.autocorrect, isTrue);
      expect(input.enableSuggestions, isTrue);
    });
  });

  group('Given a DsTextField with a maximum length', () {
    testWidgets('When the user types, '
        'Then the counter counts up in the helper style', (tester) async {
      // Given
      final colors = DsTheme.light().extension<DsTokens>()!.colors;
      await DsA11yHarness.pump(
        tester,
        const DsTextField(label: 'Reference', maxLength: 20),
        theme: DsTheme.light(),
      );

      // When
      await tester.enterText(find.byType(DsTextField), 'Rent');
      await tester.pump();

      // Then
      final counter = find.text('4/20');
      expect(counter, findsOneWidget);
      final style = DefaultTextStyle.of(tester.element(counter)).style
          .merge(tester.widget<Text>(counter).style);
      expect(style.color, colors.textSecondary);
    });
  });

  group('Given a DsTextField built with the deprecated hint', () {
    testWidgets('When it is built, '
        'Then the hint shows and hintText and hint both return it', (
      tester,
    ) async {
      // Given
      // ignore: deprecated_member_use_from_same_package
      const field = DsTextField(label: 'Email', hint: 'name@example.com');

      // When
      await DsA11yHarness.pump(tester, field, theme: DsTheme.light());

      // Then
      expect(find.text('name@example.com'), findsOneWidget);
      expect(field.hintText, 'name@example.com');
      // ignore: deprecated_member_use_from_same_package
      expect(field.hint, 'name@example.com');
    });
  });
}
