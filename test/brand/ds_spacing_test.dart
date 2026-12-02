// Feature: The spacing helpers turn steps of the nearest brand's scale into
// insets, and the directional helper follows the reading direction.
import 'package:design_system/design_system.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Given the white-label spacing scale', () {
    final spacing = DsBrand.whiteLabel.spacing;

    test('When all, symmetric, and only are called, '
        'Then each side gets its step and the rest get 0', () {
      // Given
      const md = 16.0;
      const sm = 12.0;

      // When
      final all = spacing.all(DsSpacingStep.md);
      final symmetric = spacing.symmetric(horizontal: DsSpacingStep.md);
      final only = spacing.only(top: DsSpacingStep.sm);

      // Then
      expect(all, const EdgeInsets.all(md));
      expect(symmetric, const EdgeInsets.symmetric(horizontal: md));
      expect(only, const EdgeInsets.only(top: sm));
    });

    test('When onlyDirectional is resolved left to right and right to left, '
        'Then start and end swap sides', () {
      // Given
      final insets = spacing.onlyDirectional(
        start: DsSpacingStep.md,
        end: DsSpacingStep.xs,
        bottom: DsSpacingStep.sm,
      );

      // When
      final leftToRight = insets.resolve(TextDirection.ltr);
      final rightToLeft = insets.resolve(TextDirection.rtl);

      // Then
      expect(
        leftToRight,
        const EdgeInsets.only(left: 16, right: 8, bottom: 12),
      );
      expect(
        rightToLeft,
        const EdgeInsets.only(left: 8, right: 16, bottom: 12),
      );
    });
  });
}
