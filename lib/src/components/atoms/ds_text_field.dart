/// @docImport '../../qa/ds_qa_identifiers.dart';
/// @docImport '../../tokens/ds_colors.dart';
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../catalog/ds_component_info.dart';
import '../../guidelines/ds_guidelines_frame.dart';
import '../../qa/ds_qa_semantics.dart';
import '../../theme/ds_component_themes.dart';
import '../../theme/ds_theme_context.dart';

/// Widget that lets the user enter text: the design system's text field.
///
/// Use this for every text input, such as a sign-in form or a transfer
/// amount. Validate in your screen and pass the message in [errorText].
///
/// This is **not** a form: it holds no validation rules. Keep the rules and
/// the [TextEditingController] in the screen's state.
///
/// Built-in:
/// * [label] is shown above the input and is its accessible label.
/// * When [errorText] is not null, the field shows it in
///   [DsColors.errorForeground] with an error border, and screen readers
///   announce it.
/// * When [enabled] is false, the field ignores taps and uses
///   [DsColors.actionDisabled] and [DsColors.textDisabled].
/// * A focused field shows a border in [DsColors.focus].
/// * When [obscureText] is true, autocorrect and suggestions are off unless
///   [autocorrect] or [enableSuggestions] turns them back on, so the
///   keyboard doesn't learn the hidden text.
/// * With [maxLength], a counter below the field uses the helper style.
///
/// **Status**: stable.
///
/// Usage:
/// ```dart
/// DsTextField(
///   label: 'Amount',
///   controller: amountController,
///   keyboardType: const TextInputType.numberWithOptions(decimal: true),
///   errorText: amountError,
///   onChanged: (_) => setState(() => amountError = null),
/// )
/// ```
final class DsTextField extends StatelessWidget {
  /// Creates a text field.
  ///
  /// Parameters:
  /// * [label] - The visible label, which is also the accessible label.
  ///   Localize it.
  /// * [controller] - Optional controller that holds the text. When null,
  ///   the field keeps its own text.
  /// * [hintText] - Optional example shown while the field is empty.
  /// * [hint] - Former name of [hintText]; pass one or the other.
  /// * [helperText] - Optional guidance shown below the field.
  /// * [errorText] - Optional error message. When not null, it replaces
  ///   [helperText] and shows the error state.
  /// * [obscureText] - Whether to hide the text, as for a password. Defaults
  ///   to false.
  /// * [enabled] - Whether the field accepts input. Defaults to true.
  /// * [keyboardType] - Optional keyboard type, such as
  ///   [TextInputType.emailAddress].
  /// * [textInputAction] - Optional action button of the keyboard, such as
  ///   [TextInputAction.next].
  /// * [onChanged] - Optional callback with the text after each edit.
  /// * [onSubmitted] - Optional callback with the text when the user submits
  ///   from the keyboard.
  /// * [focusNode] - Optional focus node, to move focus to the field or
  ///   listen for it. When null, the field keeps its own.
  /// * [autofillHints] - Optional hints that let the platform fill the field,
  ///   such as [AutofillHints.email]. Set them on every field that asks for
  ///   the user's own data, so it can be filled for them.
  /// * [inputFormatters] - Optional formatters that limit or change what is
  ///   typed, such as [FilteringTextInputFormatter.digitsOnly].
  /// * [maxLength] - Optional largest number of characters. When set, the
  ///   field shows a counter below it.
  /// * [textCapitalization] - Which letters the keyboard capitalizes.
  ///   Defaults to [TextCapitalization.none].
  /// * [autocorrect] - Optional choice of whether the keyboard corrects
  ///   spelling. Null means on, except when [obscureText] is true.
  /// * [enableSuggestions] - Optional choice of whether the keyboard
  ///   suggests words. Null means on, except when [obscureText] is true.
  /// * [qaIdentifier] - Optional identifier that UI automation finds the
  ///   field by. It is exposed only in builds made with the QA switch
  ///   ([DsQaIdentifiers.enabled]), and never changes what screen readers
  ///   announce. Never put personal data in it.
  const DsTextField({
    super.key,
    required this.label,
    this.controller,
    String? hintText,
    @Deprecated('Use hintText. Removed in 0.5.0.') String? hint,
    this.helperText,
    this.errorText,
    this.obscureText = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.autofillHints,
    this.inputFormatters,
    this.maxLength,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect,
    this.enableSuggestions,
    this.qaIdentifier,
  }) : assert(
         hintText == null || hint == null,
         'Pass hintText or the deprecated hint, not both.',
       ),
       hintText = hintText ?? hint;

  /// Metadata of this component: atom, stable since 0.1.0.
  static const DsComponentInfo info = DsComponentInfo(
    name: 'DsTextField',
    level: DsComponentLevel.atom,
    status: DsComponentStatus.stable,
    since: '0.1.0',
  );

  /// The visible label, which is also the accessible label.
  final String label;

  /// Optional controller that holds the text.
  final TextEditingController? controller;

  /// Optional example shown while the field is empty.
  final String? hintText;

  /// Former name of [hintText].
  @Deprecated('Use hintText. Removed in 0.5.0.')
  String? get hint => hintText;

  /// Optional guidance shown below the field.
  final String? helperText;

  /// Optional error message; when set, the field shows the error state.
  final String? errorText;

  /// Whether the text is hidden, as for a password.
  final bool obscureText;

  /// Whether the field accepts input.
  final bool enabled;

  /// Optional keyboard type.
  final TextInputType? keyboardType;

  /// Optional action button of the keyboard.
  final TextInputAction? textInputAction;

  /// Optional callback with the text after each edit.
  final ValueChanged<String>? onChanged;

  /// Optional callback with the text when the user submits from the
  /// keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Optional focus node of the field.
  final FocusNode? focusNode;

  /// Optional hints that let the platform fill the field.
  final Iterable<String>? autofillHints;

  /// Optional formatters that limit or change what is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Optional largest number of characters, shown with a counter.
  final int? maxLength;

  /// Which letters the keyboard capitalizes.
  final TextCapitalization textCapitalization;

  /// Optional choice of whether the keyboard corrects spelling; null means
  /// on, except for obscured text.
  final bool? autocorrect;

  /// Optional choice of whether the keyboard suggests words; null means on,
  /// except for obscured text.
  final bool? enableSuggestions;

  /// Optional identifier that UI automation finds the field by; exposed
  /// only in builds made with the QA switch.
  final String? qaIdentifier;

  @override
  Widget build(BuildContext context) {
    final colors = context.dsColors;
    final textColor = enabled ? colors.textPrimary : colors.textDisabled;
    final decoration = DsComponentThemes.inputDecoration(
      context.dsTokens,
      enabled: enabled,
      hasError: errorText != null,
    );

    final field = TextField(
      controller: controller,
      obscureText: obscureText,
      enabled: enabled,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      focusNode: focusNode,
      autofillHints: autofillHints,
      inputFormatters: inputFormatters,
      maxLength: maxLength,
      textCapitalization: textCapitalization,
      autocorrect: autocorrect ?? !obscureText,
      enableSuggestions: enableSuggestions ?? !obscureText,
      cursorColor: colors.focus,
      style: context.dsTypography.body.copyWith(color: textColor),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        helperText: helperText,
        errorText: errorText,
        helperMaxLines: 3,
        errorMaxLines: 3,
      ).applyDefaults(decoration),
    );
    return DsGuidelinesFrame(
      level: DsTextField.info.level,
      child: DsQaSemantics(identifier: qaIdentifier, child: field),
    );
  }
}
