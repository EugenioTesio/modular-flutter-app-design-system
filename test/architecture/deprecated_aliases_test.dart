// Feature: Every deprecated name still works until it is removed, and gives
// exactly what its replacement gives.
// ignore_for_file: deprecated_member_use_from_same_package
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Given the white-label brand in light mode', () {
    const brand = DsBrand.whiteLabel;
    const brightness = Brightness.light;

    test('When the deprecated factories are called, '
        'Then they equal fromBrand', () {
      // Given
      final tokens = DsTokens.fromBrand(brand, brightness);

      // When
      final resolved = DsTokens.resolve(brand, brightness);
      final theme = DsTheme.forBrightness(brand, brightness);

      // Then
      expect(resolved, tokens);
      expect(theme.extension<DsTokens>(), tokens);
      expect(DsColors.fromBrand(brand, brightness), tokens.colors);
    });

    test('When DsColors.role reads every role, '
        'Then it equals the index operator', () {
      // Given
      final colors = DsColors.fromBrand(brand, brightness);

      // When
      final viaRole = [
        for (final role in DsColorRole.values) colors.role(role),
      ];

      // Then
      expect(viaRole, [for (final role in DsColorRole.values) colors[role]]);
    });

    test('When the deprecated type names are used, '
        'Then they name the new types', () {
      // Given
      const DsStatusScale scale = DsFeedbackScale(
        shade100: Color(0xFFFFFFFF),
        shade500: Color(0xFF808080),
        shade700: Color(0xFF000000),
      );
      const DsOpacities opacities = DsStateOpacities(
        hovered: 0.1,
        focused: 0.1,
        pressed: 0.1,
      );

      // When
      const DsMessageTone tone = DsFeedbackTone.error;

      // Then
      expect(scale, isA<DsFeedbackScale>());
      expect(opacities, isA<DsStateOpacities>());
      expect(tone, DsFeedbackTone.error);
    });
  });

  group('Given a DsTextField built with the deprecated hint', () {
    test('When its hint is read, Then it is the hintText', () {
      // Given
      const field = DsTextField(label: 'Email', hint: 'name@example.com');

      // When
      final hint = field.hintText;

      // Then
      expect(hint, 'name@example.com');
      expect(field.hint, hint);
    });
  });

  group(
    'Given molecules built with the deprecated actionLabel and onAction',
    () {
      for (final (name, widget) in <(String, Widget Function(VoidCallback))>[
        (
          'DsInlineMessage',
          (onAction) => DsInlineMessage(
            message: 'Offline',
            actionLabel: 'Retry',
            onAction: onAction,
          ),
        ),
        (
          'DsEmptyState',
          (onAction) => DsEmptyState(
            title: 'No transfers yet',
            actionLabel: 'Retry',
            onAction: onAction,
          ),
        ),
      ]) {
        testWidgets('When the $name action is tapped, '
            'Then a DsButton runs the callback', (tester) async {
          // Given
          var taps = 0;
          await tester.pumpWidget(
            MaterialApp(
              theme: DsTheme.light(),
              home: Scaffold(body: widget(() => taps++)),
            ),
          );

          // When
          await tester.tap(find.widgetWithText(DsButton, 'Retry'));
          await tester.pump();

          // Then
          expect(taps, 1);
        });
      }
    },
  );
}
