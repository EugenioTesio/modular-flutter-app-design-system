/// @docImport '../molecules/ds_inline_message.dart';
/// @docImport 'ds_button.dart';
library;

import 'package:flutter/widgets.dart';

/// Inherited widget that gives the [DsButton]s below it a feedback tone's
/// colors in place of the action colors.
///
/// Use this inside the design system only: [DsInlineMessage] places one
/// around its action, so the button reads as part of the message.
///
/// This is **not** part of the public library, and not a way to restyle
/// buttons elsewhere.
///
/// Built-in: a primary button fills with [foreground] and writes in
/// [background]; secondary and tertiary buttons use [foreground] for their
/// text and outline. A disabled button keeps the disabled colors, and the
/// focus ring keeps the focus color. The pair passes
/// the contrast gate, because it is a tone's own foreground and background.
final class DsButtonToneScope extends InheritedWidget {
  /// Creates a tone scope.
  ///
  /// Parameters:
  /// * [foreground] - The tone's foreground color, which replaces the action
  ///   color.
  /// * [background] - The tone's background color, which replaces the
  ///   text-on-action color.
  /// * [child] - The subtree whose buttons take the tone.
  const DsButtonToneScope({
    super.key,
    required this.foreground,
    required this.background,
    required super.child,
  });

  /// Foreground color of the tone, which replaces the action color.
  final Color foreground;

  /// Background color of the tone, which replaces the text-on-action color.
  final Color background;

  /// Returns the nearest tone scope, or null when there is none.
  ///
  /// Parameters:
  /// * [context] - The button's build context.
  static DsButtonToneScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DsButtonToneScope>();

  @override
  bool updateShouldNotify(DsButtonToneScope oldWidget) =>
      foreground != oldWidget.foreground || background != oldWidget.background;
}
