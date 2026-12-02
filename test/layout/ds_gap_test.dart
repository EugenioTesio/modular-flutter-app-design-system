// Feature: DsGap leaves a gap of one spacing step of the nearest brand,
// along the main axis of its Row or Column and square elsewhere, so screens
// never need literal spacing values.
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/ds_test_brands.dart';

void main() {
  group('Given a gap of the md step', () {
    testWidgets('When it is shown under the white label, '
        'Then it is 16 by 16', (tester) async {
      // Given
      const gap = DsGap(DsSpacingStep.md);

      // When
      await tester.pumpWidget(
        MaterialApp(
          theme: DsTheme.light(),
          home: const Center(child: gap),
        ),
      );

      // Then
      expect(tester.getSize(find.byType(DsGap)), const Size(16, 16));
    });

    testWidgets('When it is shown under a nested brand with wider spacing, '
        'Then it follows that brand', (tester) async {
      // Given
      final brand = DsTestBrands.variant(spacing: DsTestBrands.wideSpacing);

      // When
      await tester.pumpWidget(
        MaterialApp(
          theme: DsTheme.light(),
          home: Theme(
            data: DsTheme.light(brand: brand),
            child: const Center(child: DsGap(DsSpacingStep.md)),
          ),
        ),
      );

      // Then
      expect(tester.getSize(find.byType(DsGap)), const Size(20, 20));
    });
  });

  group('Given a gap of the md step inside a Flex', () {
    for (final (name, flex, expected) in <(String, Widget, Size)>[
      (
        'a Row',
        const Row(mainAxisSize: MainAxisSize.min, children: [_gap]),
        const Size(16, 0),
      ),
      (
        'a Column',
        const Column(mainAxisSize: MainAxisSize.min, children: [_gap]),
        const Size(0, 16),
      ),
    ]) {
      testWidgets('When it is a direct child of $name, '
          'Then it takes space on the main axis only', (tester) async {
        // Given
        final app = MaterialApp(
          theme: DsTheme.light(),
          home: Center(child: flex),
        );

        // When
        await tester.pumpWidget(app);

        // Then
        expect(tester.getSize(find.byType(DsGap)), expected);
      });
    }

    testWidgets('When a Row stretches its children, '
        'Then the gap fills the cross axis and keeps its width', (
      tester,
    ) async {
      // Given
      final app = MaterialApp(
        theme: DsTheme.light(),
        home: const Center(
          child: SizedBox(
            height: 40,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [_gap],
            ),
          ),
        ),
      );

      // When
      await tester.pumpWidget(app);

      // Then
      expect(tester.getSize(find.byType(DsGap)), const Size(16, 40));
    });
  });
}

const DsGap _gap = DsGap(DsSpacingStep.md);
