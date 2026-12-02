/// @docImport '../components/atoms/ds_text_field.dart';
/// @docImport '../components/molecules/ds_card.dart';
/// @docImport '../components/templates/ds_page_scaffold.dart';
/// @docImport 'ds_theme.dart';
library;

import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';

/// Builders for the Material component styles that both [DsTheme] and the
/// design system's components use, so each style is defined once.
///
/// Use this inside the design system only: [DsTheme] puts these styles in
/// the theme, and a component that styles its Material widget directly,
/// such as [DsTextField], [DsCard], or [DsPageScaffold], reads the same
/// builder.
///
/// This is **not** part of the public library.
abstract final class DsComponentThemes {
  /// Returns the text-field decoration of [tokens].
  ///
  /// Parameters:
  /// * [tokens] - The nearest brand's tokens in the current mode.
  /// * [enabled] - Whether the field accepts input. A disabled field uses
  ///   the disabled fill and text colors. Defaults to true.
  /// * [hasError] - Whether the field shows an error, which colors its
  ///   floating label. Defaults to false.
  static InputDecorationTheme inputDecoration(
    DsTokens tokens, {
    bool enabled = true,
    bool hasError = false,
  }) {
    final colors = tokens.colors;
    final typography = tokens.typography;
    final textColor = enabled ? colors.textPrimary : colors.textDisabled;
    final supportColor = enabled ? colors.textSecondary : colors.textDisabled;
    final radius = BorderRadius.circular(tokens.radius.md);
    final thin = tokens.borderWidths.thin;
    final thick = tokens.borderWidths.thick;
    OutlineInputBorder outline(Color color, double width) => OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: color, width: width),
    );
    return InputDecorationTheme(
      filled: true,
      fillColor: enabled ? colors.surface : colors.actionDisabled,
      labelStyle: typography.body.copyWith(color: supportColor),
      floatingLabelStyle: typography.label.copyWith(
        color: hasError ? colors.errorForeground : textColor,
      ),
      hintStyle: typography.body.copyWith(color: supportColor),
      helperStyle: typography.caption.copyWith(color: supportColor),
      counterStyle: typography.caption.copyWith(color: supportColor),
      errorStyle: typography.caption.copyWith(color: colors.errorForeground),
      border: outline(colors.border, thin),
      enabledBorder: outline(colors.textSecondary, thin),
      focusedBorder: outline(colors.focus, thick),
      errorBorder: outline(colors.errorForeground, thin),
      focusedErrorBorder: outline(colors.errorForeground, thick),
      disabledBorder: outline(colors.actionDisabled, thin),
    );
  }

  /// Returns the app-bar style of [tokens]: flat, on the background color,
  /// with the title type role.
  ///
  /// Parameters:
  /// * [tokens] - The nearest brand's tokens in the current mode.
  static AppBarTheme appBar(DsTokens tokens) {
    final colors = tokens.colors;
    return AppBarTheme(
      backgroundColor: colors.background,
      foregroundColor: colors.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: tokens.typography.title.copyWith(
        color: colors.textPrimary,
      ),
    );
  }

  /// Returns the card outline of [tokens]: the medium radius with a thin
  /// border.
  ///
  /// Parameters:
  /// * [tokens] - The nearest brand's tokens in the current mode.
  static RoundedRectangleBorder cardShape(DsTokens tokens) =>
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radius.md),
        side: BorderSide(
          color: tokens.colors.border,
          width: tokens.borderWidths.thin,
        ),
      );
}
