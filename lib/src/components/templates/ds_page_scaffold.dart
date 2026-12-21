/// @docImport '../../qa/ds_qa_identifiers.dart';
/// @docImport '../../theme/ds_theme.dart';
/// @docImport '../../tokens/ds_colors.dart';
library;

import 'package:flutter/material.dart';

import '../../brand/ds_spacing.dart';
import '../../catalog/ds_component_info.dart';
import '../../guidelines/ds_guidelines_frame.dart';
import '../../qa/ds_qa_semantics.dart';
import '../../theme/ds_component_themes.dart';
import '../../theme/ds_theme_context.dart';
import '../atoms/ds_button.dart';

/// Widget that lays out a whole screen: a title bar, a padded body, and an
/// optional primary action at the bottom, kept above the on-screen keyboard.
///
/// Use this as the root widget of every app screen, so screens share
/// one structure, padding, and back behavior.
///
/// This is **not** a navigation shell: tabs or a side menu shared by several
/// screens belong in the app's own layout around those screens.
///
/// Built-in:
/// * The page uses [DsColors.background], and the title bar shows [title]
///   in [DsColors.textPrimary].
/// * The [body] sits inside the safe area, padded by [DsSpacing.md] on every
///   side. Make it scrollable when it can be taller than the screen.
/// * The [primaryAction] sits at the bottom, inside the safe area, and is
///   stretched to the full width, whatever its own [DsButton.expand].
/// * While the on-screen keyboard is open, the [primaryAction] sits right
///   above it, and the [body] ends above the action, so a focused field can
///   scroll into view. When the keyboard closes, the action goes back to the
///   bottom, inside the safe area.
/// * The title bar is flat, on [DsColors.background], with the title in the
///   brand's title type role, the same style [DsTheme] gives every app bar.
/// * Back: when [onBack] is set, the title bar shows a back button that calls
///   it. Otherwise the platform behavior applies: a back button appears when
///   the route can be popped.
///
/// **Status**: stable.
///
/// Usage:
/// ```dart
/// DsPageScaffold(
///   title: 'New transfer',
///   body: TransferForm(controller: controller),
///   primaryAction: DsButton(
///     label: 'Continue',
///     onPressed: controller.isValid ? submit : null,
///   ),
/// )
/// ```
final class DsPageScaffold extends StatelessWidget {
  /// Creates a page.
  ///
  /// Parameters:
  /// * [title] - The title shown in the title bar. Localize it.
  /// * [body] - The content of the page.
  /// * [primaryAction] - Optional main action, shown at the bottom, above the
  ///   on-screen keyboard while it is open, and stretched to the full width.
  /// * [onBack] - Optional callback of the back button. When null, the
  ///   platform back behavior applies.
  /// * [qaIdentifier] - Optional identifier that UI automation finds the
  ///   page by. It is exposed only in builds made with the QA switch
  ///   ([DsQaIdentifiers.enabled]), and never changes what screen readers
  ///   announce. Never put personal data in it.
  const DsPageScaffold({
    super.key,
    required this.title,
    required this.body,
    this.primaryAction,
    this.onBack,
    this.qaIdentifier,
  });

  /// Metadata of this component: template, stable since 0.1.0.
  static const DsComponentInfo info = DsComponentInfo(
    name: 'DsPageScaffold',
    level: DsComponentLevel.template,
    status: DsComponentStatus.stable,
    since: '0.1.0',
  );

  /// The title shown in the title bar.
  final String title;

  /// The content of the page.
  final Widget body;

  /// Optional main action, at the bottom and above the on-screen keyboard.
  final DsButton? primaryAction;

  /// Optional callback of the back button.
  final VoidCallback? onBack;

  /// Optional identifier that UI automation finds the page by; exposed
  /// only in builds made with the QA switch.
  final String? qaIdentifier;

  @override
  Widget build(BuildContext context) {
    final colors = context.dsColors;
    final spacing = context.dsSpacing;
    // The scaffold keeps its bottom bar at the bottom of the screen and only
    // shrinks the body for the keyboard. Padding the bar by the keyboard's
    // height lifts the action above it, and the scaffold then ends the body
    // at the bar's top. The safe area adds nothing while the keyboard is
    // open, because the bottom padding is zero then.
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    final onBack = this.onBack;
    final primaryAction = this.primaryAction;
    final appBar = DsComponentThemes.appBar(context.dsTokens);
    final page = Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(title),
        leading: onBack == null ? null : BackButton(onPressed: onBack),
        backgroundColor: appBar.backgroundColor,
        foregroundColor: appBar.foregroundColor,
        surfaceTintColor: appBar.surfaceTintColor,
        elevation: appBar.elevation,
        scrolledUnderElevation: appBar.scrolledUnderElevation,
        titleTextStyle: appBar.titleTextStyle,
      ),
      body: SafeArea(
        child: Padding(padding: spacing.all(DsSpacingStep.md), child: body),
      ),
      bottomNavigationBar: primaryAction == null
          ? null
          : Padding(
              padding: EdgeInsets.only(bottom: keyboardHeight),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: spacing.only(
                    left: DsSpacingStep.md,
                    right: DsSpacingStep.md,
                    bottom: DsSpacingStep.md,
                  ),
                  child: SizedBox(width: double.infinity, child: primaryAction),
                ),
              ),
            ),
    );
    return DsGuidelinesFrame(
      level: DsPageScaffold.info.level,
      // A page forms no node of its own: its title bar, body, and action
      // keep their nodes, and the identifier gets a group node.
      child: DsQaSemantics.group(identifier: qaIdentifier, child: page),
    );
  }
}
