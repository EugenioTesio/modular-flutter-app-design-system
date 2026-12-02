/// @docImport '../../qa/ds_qa_identifiers.dart';
/// @docImport '../../tokens/ds_colors.dart';
/// @docImport '../atoms/ds_text_field.dart';
library;

import 'package:flutter/material.dart';

import '../../brand/ds_spacing.dart';
import '../../catalog/ds_component_info.dart';
import '../../guidelines/ds_guidelines_frame.dart';
import '../../layout/ds_gap.dart';
import '../../qa/ds_qa_semantics.dart';
import '../../theme/ds_theme_context.dart';
import '../../tokens/ds_feedback_tone.dart';
import '../atoms/ds_button.dart';
import '../atoms/ds_button_tone_scope.dart';

/// Widget that shows a short message inside the page, with an optional
/// action.
///
/// Use this for feedback that belongs to a section of the screen: a failed
/// load with a "Retry" action, a warning above a form, or a confirmation
/// after saving.
///
/// This is **not** a field error: pass a field's validation message to
/// [DsTextField.errorText] instead, so it sits next to the input.
///
/// Built-in:
/// * Each [DsFeedbackTone] uses its own pair of [DsColors] roles, for example
///   [DsColors.errorBackground] with [DsColors.errorForeground], and its own
///   icon, so the tone is not shown by color alone.
/// * The message is one region for screen readers. Error and warning
///   messages are announced when they appear.
/// * The [action] button takes the tone's colors in place of the action
///   colors, whatever its variant, and keeps its 48 × 48 tap target. A
///   tertiary button suits most messages.
///
/// **Status**: stable.
///
/// Usage:
/// ```dart
/// DsInlineMessage(
///   tone: DsFeedbackTone.error,
///   title: 'Balance unavailable',
///   message: 'Check your connection and try again.',
///   action: DsButton(
///     label: 'Retry',
///     variant: DsButtonVariant.tertiary,
///     onPressed: reload,
///   ),
/// )
/// ```
final class DsInlineMessage extends StatelessWidget {
  /// Creates an inline message.
  ///
  /// Parameters:
  /// * [message] - The text of the message. Localize it.
  /// * [tone] - The meaning of the message. Defaults to
  ///   [DsFeedbackTone.info].
  /// * [title] - Optional short heading above [message].
  /// * [action] - Optional button below the message, such as "Retry". It
  ///   takes the tone's colors.
  /// * [actionLabel] - Former way to set the action's label, with
  ///   [onAction]; pass [action] instead.
  /// * [onAction] - Former way to set the action's callback, with
  ///   [actionLabel]; pass [action] instead.
  /// * [qaIdentifier] - Optional identifier that UI automation finds the
  ///   message by. It is exposed only in builds made with the QA switch
  ///   ([DsQaIdentifiers.enabled]), and never changes what screen readers
  ///   announce. Never put personal data in it.
  const DsInlineMessage({
    super.key,
    required this.message,
    this.tone = DsFeedbackTone.info,
    this.title,
    this.action,
    @Deprecated('Use action. Removed in 0.5.0.') this.actionLabel,
    @Deprecated('Use action. Removed in 0.5.0.') this.onAction,
    this.qaIdentifier,
  }) : assert(
         (actionLabel == null) == (onAction == null),
         'Set actionLabel and onAction together.',
       ),
       assert(
         action == null || actionLabel == null,
         'Pass action or the deprecated actionLabel, not both.',
       );

  /// Metadata of this component: molecule, stable since 0.1.0.
  static const DsComponentInfo info = DsComponentInfo(
    name: 'DsInlineMessage',
    level: DsComponentLevel.molecule,
    status: DsComponentStatus.stable,
    since: '0.1.0',
  );

  /// The text of the message.
  final String message;

  /// The meaning of the message.
  final DsFeedbackTone tone;

  /// Optional short heading above [message].
  final String? title;

  /// Optional button below the message.
  final DsButton? action;

  /// Optional label of the action button.
  @Deprecated('Use action. Removed in 0.5.0.')
  final String? actionLabel;

  /// Optional callback of the action button.
  @Deprecated('Use action. Removed in 0.5.0.')
  final VoidCallback? onAction;

  /// Optional identifier that UI automation finds the message by; exposed
  /// only in builds made with the QA switch.
  final String? qaIdentifier;

  @override
  Widget build(BuildContext context) {
    final colors = context.dsColors;
    final typography = context.dsTypography;
    final spacing = context.dsSpacing;
    final radius = BorderRadius.circular(context.dsRadius.md);
    final (background, foreground, icon) = switch (tone) {
      DsFeedbackTone.info => (
        colors.infoBackground,
        colors.infoForeground,
        Icons.info_outline,
      ),
      DsFeedbackTone.success => (
        colors.successBackground,
        colors.successForeground,
        Icons.check_circle_outline,
      ),
      DsFeedbackTone.warning => (
        colors.warningBackground,
        colors.warningForeground,
        Icons.warning_amber_outlined,
      ),
      DsFeedbackTone.error => (
        colors.errorBackground,
        colors.errorForeground,
        Icons.error_outline,
      ),
    };
    final title = this.title;
    // The deprecated label and callback build the tertiary button that the
    // message drew before it took a DsButton.
    // ignore: deprecated_member_use_from_same_package
    final legacyLabel = actionLabel;
    final action =
        this.action ??
        (legacyLabel == null
            ? null
            : DsButton(
                label: legacyLabel,
                variant: DsButtonVariant.tertiary,
                // ignore: deprecated_member_use_from_same_package
                onPressed: onAction,
              ));

    final messageBox = Semantics(
      container: true,
      identifier: DsQaSemantics.identifierOf(qaIdentifier),
      liveRegion:
          tone == DsFeedbackTone.error || tone == DsFeedbackTone.warning,
      child: DecoratedBox(
        decoration: BoxDecoration(color: background, borderRadius: radius),
        child: Padding(
          padding: spacing.all(DsSpacingStep.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Icon(
                  icon,
                  color: foreground,
                  size: context.dsIconSizes.sm,
                ),
              ),
              const DsGap(DsSpacingStep.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (title != null)
                      Text(
                        title,
                        style: typography.bodyStrong.copyWith(
                          color: foreground,
                        ),
                      ),
                    Text(
                      message,
                      style: typography.body.copyWith(color: foreground),
                    ),
                    if (action != null)
                      Padding(
                        padding: spacing.only(top: DsSpacingStep.xs),
                        child: DsButtonToneScope(
                          foreground: foreground,
                          background: background,
                          child: action,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return DsGuidelinesFrame(
      level: DsInlineMessage.info.level,
      child: messageBox,
    );
  }
}
