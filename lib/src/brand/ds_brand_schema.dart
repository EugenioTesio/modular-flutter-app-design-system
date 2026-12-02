/// @docImport 'ds_brand.dart';
/// @docImport 'ds_brand_parser.dart';
library;

import 'package:flutter/foundation.dart';

/// Type of a brand-schema token's value.
///
/// Each value's `name` is the token's `$type` in a W3C Design Tokens
/// file.
enum DsBrandTokenType {
  /// A color.
  color,

  /// A composite type style: family, size, weight, line height, and letter
  /// spacing.
  typography,

  /// A length in logical pixels.
  dimension,

  /// A plain number, such as an opacity.
  number,
}

/// Value that describes one token a brand-schema version requires: its
/// path, its type, and the range its value must fall in.
@immutable
final class DsBrandSchemaToken {
  /// Creates a brand-schema token.
  ///
  /// Parameters:
  /// * [path] - Dot path of the token, such as `spacing.md`.
  /// * [type] - Type of its value.
  /// * [min] - Optional smallest allowed value, for numbers.
  /// * [max] - Optional largest allowed value, for numbers.
  const DsBrandSchemaToken(this.path, this.type, {this.min, this.max});

  /// Dot path of the token, such as `spacing.md`.
  final String path;

  /// Type of its value.
  final DsBrandTokenType type;

  /// Optional smallest allowed value, for numbers.
  final num? min;

  /// Optional largest allowed value, for numbers.
  final num? max;

  /// Whether [value] is inside the token's range; always true when the
  /// token has no range.
  ///
  /// Parameters:
  /// * [value] - The token's number.
  bool allows(num value) =>
      (min == null || value >= min!) && (max == null || value <= max!);
}

/// Contract-level description of the brand schema: every token a brand
/// file must supply, whatever its format.
///
/// Use this when writing a [DsBrandParser] for a format: check each of
/// [tokens], then build the [DsBrand] from them.
///
/// This is **not** a parser and not part of the public library.
///
/// Built-in: the W3C parser reads its required tokens from here, and a test
/// checks that the brand-file guide and the README describe the same list.
abstract final class DsBrandSchema {
  /// The brand-schema version these tokens describe.
  static const int version = 1;

  /// Steps of the brand color scale.
  static const List<String> brandSteps = [
    '50', '100', '200', '300', '400', '500', '600', '700', '800', '900', //
  ];

  /// Steps of the neutral color scale.
  static const List<String> neutralSteps = ['0', ...brandSteps];

  /// Steps of each feedback color scale.
  static const List<String> statusSteps = ['100', '500', '700'];

  /// Names of the feedback color scales.
  static const List<String> statusScales = [
    'success',
    'warning',
    'error',
    'info',
  ];

  /// Roles of the type scale.
  static const List<String> textRoles = [
    'display', 'headline', 'title', 'body', 'bodyStrong', 'label', 'caption', //
  ];

  /// Steps of the spacing scale.
  static const List<String> spacingSteps = [
    'xxs', 'xs', 'sm', 'md', 'lg', 'xl', 'xxl', //
  ];

  /// Steps of the corner-radius scale.
  static const List<String> radiusSteps = ['sm', 'md', 'lg', 'pill'];

  /// Steps of the border widths.
  static const List<String> borderWidthSteps = ['thin', 'thick'];

  /// States of the state-layer opacities.
  static const List<String> opacityStates = ['hovered', 'focused', 'pressed'];

  /// Steps of the icon sizes.
  static const List<String> iconSizeSteps = ['sm', 'md', 'lg'];

  /// Every token the schema requires, in a stable order.
  static final List<DsBrandSchemaToken> tokens = [
    for (final step in brandSteps)
      DsBrandSchemaToken('color.brand.$step', DsBrandTokenType.color),
    for (final step in neutralSteps)
      DsBrandSchemaToken('color.neutral.$step', DsBrandTokenType.color),
    for (final scale in statusScales)
      for (final step in statusSteps)
        DsBrandSchemaToken('color.$scale.$step', DsBrandTokenType.color),
    for (final role in textRoles)
      DsBrandSchemaToken('typography.$role', DsBrandTokenType.typography),
    for (final step in spacingSteps)
      DsBrandSchemaToken('spacing.$step', DsBrandTokenType.dimension),
    for (final step in radiusSteps)
      DsBrandSchemaToken('radius.$step', DsBrandTokenType.dimension),
    for (final step in borderWidthSteps)
      DsBrandSchemaToken('borderWidth.$step', DsBrandTokenType.dimension),
    for (final state in opacityStates)
      DsBrandSchemaToken(
        'opacity.$state',
        DsBrandTokenType.number,
        min: 0,
        max: 1,
      ),
    for (final step in iconSizeSteps)
      DsBrandSchemaToken('iconSize.$step', DsBrandTokenType.dimension),
  ];
}
