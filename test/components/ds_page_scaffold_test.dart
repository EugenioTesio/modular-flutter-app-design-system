// Feature: DsPageScaffold lays out every screen the same way.
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/ds_a11y_harness.dart';
import '../support/ds_component_cases.dart';

void main() {
  group('Given a DsPageScaffold', () {
    DsA11yHarness.describeRules(
      DsComponentCases.pageScaffold.states,
      scrollable: false,
    );

    testWidgets('When it is built, Then it shows the title and pads the body '
        'by DsBrand.whiteLabel.spacing.md', (tester) async {
      // Given
      const page = DsPageScaffold(
        title: 'Accounts',
        body: SizedBox.expand(key: Key('body')),
      );

      // When
      await tester.pumpWidget(_PageApp.of(page));

      // Then
      expect(find.text('Accounts'), findsOneWidget);
      final body = tester.getRect(find.byKey(const Key('body')));
      final scaffold = tester.getRect(find.byType(DsPageScaffold));
      expect(body.left - scaffold.left, DsBrand.whiteLabel.spacing.md);
      expect(scaffold.right - body.right, DsBrand.whiteLabel.spacing.md);
    });

    testWidgets('When it has a primary action, '
        'Then the action is pinned at the bottom at full width', (
      tester,
    ) async {
      // Given
      final page = DsPageScaffold(
        title: 'Transfer',
        body: const SizedBox.shrink(),
        primaryAction: DsButton(label: 'Continue', onPressed: () {}),
      );

      // When
      await tester.pumpWidget(_PageApp.of(page));

      // Then
      final scaffold = tester.getRect(find.byType(DsPageScaffold));
      final action = tester.getRect(find.byType(DsButton));
      expect(action.width, scaffold.width - 2 * DsBrand.whiteLabel.spacing.md);
      expect(scaffold.bottom - action.bottom, DsBrand.whiteLabel.spacing.md);
    });

    testWidgets('When onBack is set and back is tapped, Then onBack runs', (
      tester,
    ) async {
      // Given
      var backs = 0;
      await tester.pumpWidget(
        _PageApp.of(
          DsPageScaffold(
            title: 'Details',
            body: const SizedBox(),
            onBack: () => backs++,
          ),
        ),
      );

      // When
      await tester.tap(find.byType(BackButton));
      await tester.pump();

      // Then
      expect(backs, 1);
    });

    testWidgets('When onBack is null on a pushed route, '
        'Then the platform back button pops it', (tester) async {
      // Given
      await tester.pumpWidget(
        _PageApp.of(const DsPageScaffold(title: 'Home', body: SizedBox())),
      );
      expect(find.byType(BackButton), findsNothing);
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) =>
              const DsPageScaffold(title: 'Details', body: SizedBox()),
        ),
      );
      await tester.pumpAndSettle();

      // When
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Then
      expect(find.text('Details'), findsNothing);
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('When it is built in dark mode, Then its title bar is flat '
        'on the background, with the title type role in textPrimary', (
      tester,
    ) async {
      // Given
      final tokens = DsTheme.dark().extension<DsTokens>()!;
      const page = DsPageScaffold(title: 'Accounts', body: SizedBox());

      // When
      await tester.pumpWidget(MaterialApp(theme: DsTheme.dark(), home: page));

      // Then
      final bar = tester.widget<AppBar>(find.byType(AppBar));
      expect(bar.backgroundColor, tokens.colors.background);
      expect(bar.foregroundColor, tokens.colors.textPrimary);
      expect(bar.elevation, 0);
      expect(bar.scrolledUnderElevation, 0);
      final title = tester.widget<Text>(find.text('Accounts'));
      final style = DefaultTextStyle.of(tester.element(find.text('Accounts')))
          .style
          .merge(title.style);
      expect(style.fontSize, tokens.typography.title.fontSize);
      expect(style.fontWeight, tokens.typography.title.fontWeight);
      expect(style.color, tokens.colors.textPrimary);
    });
  });
}

/// Apps the page-scaffold tests pump a page into.
abstract final class _PageApp {
  /// Returns an app with the white label in light mode, showing [home].
  static Widget of(Widget home) =>
      MaterialApp(theme: DsTheme.light(), home: home);
}
