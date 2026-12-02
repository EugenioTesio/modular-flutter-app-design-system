// Feature: The design system derives the semantic color roles of light and
// dark mode from a brand's primitive tokens, with one mapping it owns, and
// never adjusts a primitive.
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/ds_test_brands.dart';

void main() {
  group('Given the white-label brand', () {
    const brand = DsBrand.whiteLabel;
    final neutral = brand.colors.neutral;
    final brandScale = brand.colors.brand;
    final success = brand.colors.success;
    final warning = brand.colors.warning;
    final error = brand.colors.error;
    final info = brand.colors.info;

    final expected = <DsColorRole, (Color, Color)>{
      DsColorRole.background: (neutral.shade50, neutral.shade900),
      DsColorRole.surface: (neutral.shade0, neutral.shade800),
      DsColorRole.surfaceVariant: (neutral.shade100, neutral.shade700),
      DsColorRole.border: (neutral.shade300, neutral.shade600),
      DsColorRole.textPrimary: (neutral.shade900, neutral.shade50),
      DsColorRole.textSecondary: (neutral.shade600, neutral.shade300),
      DsColorRole.textDisabled: (neutral.shade400, neutral.shade500),
      DsColorRole.actionPrimary: (brandScale.shade600, brandScale.shade300),
      DsColorRole.actionPrimaryPressed: (
        brandScale.shade700,
        brandScale.shade200,
      ),
      DsColorRole.actionDisabled: (neutral.shade200, neutral.shade700),
      DsColorRole.focus: (brandScale.shade600, brandScale.shade300),
      DsColorRole.infoBackground: (info.shade100, info.shade700),
      DsColorRole.infoForeground: (info.shade700, info.shade100),
      DsColorRole.successBackground: (success.shade100, success.shade700),
      DsColorRole.successForeground: (success.shade700, success.shade100),
      DsColorRole.warningBackground: (warning.shade100, warning.shade700),
      DsColorRole.warningForeground: (warning.shade700, warning.shade100),
      DsColorRole.errorBackground: (error.shade100, error.shade700),
      DsColorRole.errorForeground: (error.shade700, error.shade100),
    };

    for (final MapEntry(key: role, value: (light, dark)) in expected.entries) {
      test('When the $role role is resolved, '
          'Then light and dark use the mapped primitive steps', () {
        // Given
        final lightColors = DsTokens.fromBrand(brand, Brightness.light).colors;
        final darkColors = DsTokens.fromBrand(brand, Brightness.dark).colors;

        // When / Then
        expect(lightColors[role], light);
        expect(darkColors[role], dark);
      });
    }

    test(
      'When textOnAction is resolved, '
      'Then it is the neutral end with more contrast on the action color',
      () {
        // Given / When
        final light = DsTokens.fromBrand(brand, Brightness.light).colors;
        final dark = DsTokens.fromBrand(brand, Brightness.dark).colors;

        // Then
        expect(light.textOnAction, neutral.shade0);
        expect(dark.textOnAction, neutral.shade900);
      },
    );

    test('When every role is listed, Then there are 20 roles', () {
      // Given / When
      final roles = DsColorRole.values;

      // Then
      expect(roles, hasLength(20));
    });
  });

  group('Given a brand whose action color is very light', () {
    const pale = Color(0xFFB3CDF9);
    final brand = DsTestBrands.variant(
      id: 'pale',
      brandScale: const DsBrandScale(
        shade50: pale,
        shade100: pale,
        shade200: pale,
        shade300: pale,
        shade400: pale,
        shade500: pale,
        shade600: pale,
        shade700: pale,
        shade800: pale,
        shade900: pale,
      ),
    );

    test('When the light roles are resolved, '
        'Then the action color is used unchanged and text on it is dark', () {
      // Given / When
      final colors = DsTokens.fromBrand(brand, Brightness.light).colors;

      // Then
      expect(colors.actionPrimary, pale);
      expect(colors.textOnAction, brand.colors.neutral.shade900);
    });
  });
}
