import 'package:flutter/widgets.dart';

import '../brand/ds_brand.dart';
import '../contrast/ds_contrast.dart';
import 'ds_colors.dart';

/// Helper that maps a brand's primitive colors to the semantic roles of one
/// mode.
///
/// This is internal to the design system and is not exported. Brands can't
/// override it, and it never adjusts a primitive value: [DsColors.textOnAction]
/// is chosen between two existing neutrals.
abstract final class DsSemanticMapping {
  /// Returns the color roles of [brand] in [brightness].
  ///
  /// Parameters:
  /// * [brand] - The brand whose primitive scales are mapped.
  /// * [brightness] - The mode to map for.
  static DsColors colorsFor(DsBrand brand, Brightness brightness) {
    final neutral = brand.colors.neutral;
    final brandScale = brand.colors.brand;
    final success = brand.colors.success;
    final warning = brand.colors.warning;
    final error = brand.colors.error;
    final info = brand.colors.info;
    final isLight = brightness == Brightness.light;
    final action = isLight ? brandScale.shade600 : brandScale.shade300;
    return DsColors(
      background: isLight ? neutral.shade50 : neutral.shade900,
      surface: isLight ? neutral.shade0 : neutral.shade800,
      surfaceVariant: isLight ? neutral.shade100 : neutral.shade700,
      border: isLight ? neutral.shade300 : neutral.shade600,
      textPrimary: isLight ? neutral.shade900 : neutral.shade50,
      textSecondary: isLight ? neutral.shade600 : neutral.shade300,
      textDisabled: isLight ? neutral.shade400 : neutral.shade500,
      textOnAction: DsContrast.bestText(
        action,
        light: neutral.shade0,
        dark: neutral.shade900,
      ),
      actionPrimary: action,
      actionPrimaryPressed: isLight ? brandScale.shade700 : brandScale.shade200,
      actionDisabled: isLight ? neutral.shade200 : neutral.shade700,
      focus: action,
      infoBackground: isLight ? info.shade100 : info.shade700,
      infoForeground: isLight ? info.shade700 : info.shade100,
      successBackground: isLight ? success.shade100 : success.shade700,
      successForeground: isLight ? success.shade700 : success.shade100,
      warningBackground: isLight ? warning.shade100 : warning.shade700,
      warningForeground: isLight ? warning.shade700 : warning.shade100,
      errorBackground: isLight ? error.shade100 : error.shade700,
      errorForeground: isLight ? error.shade700 : error.shade100,
    );
  }
}
