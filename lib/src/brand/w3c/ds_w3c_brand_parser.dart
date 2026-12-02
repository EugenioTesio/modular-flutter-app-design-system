/// @docImport '../../theme/ds_brand_scope.dart';
/// @docImport '../../theme/ds_theme.dart';
library;

import 'package:flutter/painting.dart';

import '../../exceptions/ds_brand_parse_exception.dart';
import '../../exceptions/ds_w3c_design_tokens_exception.dart';
import '../ds_border_widths.dart';
import '../ds_brand.dart';
import '../ds_brand_colors.dart';
import '../ds_brand_parse_result.dart';
import '../ds_brand_parser.dart';
import '../ds_brand_schema.dart';
import '../ds_brand_typography.dart';
import '../ds_color_scales.dart';
import '../ds_icon_sizes.dart';
import '../ds_radius.dart';
import '../ds_spacing.dart';
import '../ds_state_opacities.dart';
import '../ds_type_style.dart';
import 'ds_w3c_design_tokens_reader.dart';
import 'ds_w3c_design_tokens_resolver.dart';
import 'ds_w3c_design_tokens_value_converter.dart';

/// Parser that turns a brand file in the W3C Design Tokens format into a
/// [DsBrand].
///
/// Use this once you have a brand file's contents, for example at app
/// startup, or before wrapping some screens in their own brand with
/// [DsBrandScope]. Where the file comes from is the caller's choice: bundled
/// assets, the network, or a cache.
///
/// This is **not** a loader: it never reads files, assets, or the network.
/// Pass it the text or the decoded JSON.
///
/// Built-in: the file uses the W3C Design Tokens format (2025.10), which
/// Figma Variables and Tokens Studio export. The parser resolves references
/// (`{group.token}` aliases, `$ref` pointers, `$extends`, and `$root`). It
/// is the design system's [DsBrandParser] for brand files.
///
/// Rules:
/// * Parsing is strict and complete. It returns a brand, or a
///   [DsBrandParseFailure] with one [DsBrandParseException] per problem,
///   each with its path. It never throws for a bad file.
/// * The file supplies every primitive token of the brand schema, and states
///   its metadata in the root `$extensions` under [metadataKey]: `id`,
///   `name`, and
///   `schemaVersion`, which must be in [supportedSchemaVersions].
/// * Tokens the design system doesn't use are ignored, even broken ones.
/// * Two equivalent files give equal brands. sRGB, HSL, and HWB colors are
///   read at 8 bits per channel, the precision of a hex color.
/// * Problem messages never repeat the file's contents beyond the offending
///   value, so they are safe to log.
///
/// Usage:
/// ```dart
/// final brand = switch (const DsW3cBrandParser().parseJson(brandJson)) {
///   DsBrandParseSuccess(:final brand) => brand,
///   DsBrandParseFailure(:final exceptions) => () {
///     debugPrint('Brand rejected: ${exceptions.length} problems');
///     return DsBrand.whiteLabel;
///   }(),
/// };
/// runApp(MaterialApp(theme: DsTheme.light(brand: brand), home: home));
/// ```
final class DsW3cBrandParser extends DsBrandParser {
  /// Creates a W3C Design Tokens brand parser.
  const DsW3cBrandParser();

  /// Brand-schema versions this release of the design system accepts.
  static const Set<int> supportedSchemaVersions = {1};

  /// Key of the design system's metadata in a brand file's root
  /// `$extensions`: `com.github.eugeniotesio.design_system`.
  static const String metadataKey = 'com.github.eugeniotesio.design_system';

  /// Path of the metadata object, as problems report it, such as
  /// `$extensions.com.github.eugeniotesio.design_system.id` for its id.
  static const String metadataPath = '\$extensions.$metadataKey';

  static final RegExp _idPattern = RegExp(r'^[a-z0-9_]+$');

  /// Parses a brand file that is already decoded from JSON.
  ///
  /// Parameters:
  /// * [map] - The file's root object, as `jsonDecode` returns it.
  ///
  /// Returns a [DsBrandParseSuccess] with the brand, or a
  /// [DsBrandParseFailure] with one [DsBrandParseException] per problem.
  @override
  DsBrandParseResult parseMap(Map<String, Object?> map) {
    final tokensFile = DsW3cDesignTokensReader.read(map);
    final problems = <DsBrandParseException>[
      for (final group in tokensFile.problemGroups)
        if (group.any((problem) => _onRequiredPath(problem.path))) ...group,
    ];
    final (id, name) = _readMetadata(map, problems);

    final references = DsW3cDesignTokensResolver(tokensFile);
    final values = <String, Object>{};
    for (final token in DsBrandSchema.tokens) {
      final path = token.path;
      final expectedType = token.type.name;
      if (!tokensFile.tokens.containsKey(path)) {
        problems.add(
          DsBrandParseException(
            path: path,
            type: DsBrandParseExceptionType.missingToken,
            message: 'This required $expectedType token is missing.',
          ),
        );
        continue;
      }
      final type = references.typeOf(path);
      if (type != expectedType) {
        problems.add(
          DsBrandParseException(
            path: path,
            type: DsBrandParseExceptionType.wrongType,
            message: type == null
                ? 'The token has no \$type; it must be "$expectedType".'
                : 'The token is a "$type"; it must be "$expectedType".',
          ),
        );
        continue;
      }
      try {
        values[path] = _convert(token, references.resolve(path));
      } on DsW3cDesignTokensException catch (error) {
        problems.addAll(error.exceptions);
      }
    }

    if (problems.isNotEmpty) {
      return DsBrandParseFailure(_sorted(problems));
    }
    return DsBrandParseSuccess(_brand(id!, name!, values));
  }

  static Object _convert(DsBrandSchemaToken token, Object? value) {
    final path = token.path;
    switch (token.type) {
      case DsBrandTokenType.color:
        return DsW3cDesignTokensValueConverter.color(value, path);
      case DsBrandTokenType.typography:
        return DsW3cDesignTokensValueConverter.typeStyle(value, path);
      case DsBrandTokenType.dimension:
        return DsW3cDesignTokensValueConverter.dimension(value, path);
      case DsBrandTokenType.number:
        final number = DsW3cDesignTokensValueConverter.number(value, path);
        if (!token.allows(number)) {
          throw DsW3cDesignTokensException.single(
            path,
            DsBrandParseExceptionType.invalidValue,
            'The value must be from ${token.min} to ${token.max}, not '
            '$number.',
          );
        }
        return number;
    }
  }

  static (String?, String?) _readMetadata(
    Map<String, Object?> map,
    List<DsBrandParseException> problems,
  ) {
    final extensions = DsW3cDesignTokensReader.asObject(map[r'$extensions']);
    final metadata =
        DsW3cDesignTokensReader.asObject(extensions?[metadataKey]) ?? {};
    void add(String field, DsBrandParseExceptionType type, String message) =>
        problems.add(
          DsBrandParseException(
            path: '$metadataPath.$field',
            type: type,
            message: message,
          ),
        );
    void missing(String field) => add(
      field,
      DsBrandParseExceptionType.missingToken,
      'The brand metadata needs "$field".',
    );

    final id = metadata['id'];
    if (id == null) {
      missing('id');
    } else if (id is! String || !_idPattern.hasMatch(id)) {
      add(
        'id',
        DsBrandParseExceptionType.invalidValue,
        'The id uses lowercase letters, digits, and underscores only.',
      );
    }
    final name = metadata['name'];
    if (name == null) {
      missing('name');
    } else if (name is! String || name.trim().isEmpty) {
      add('name', DsBrandParseExceptionType.invalidValue, 'The name is empty.');
    }
    final version = metadata['schemaVersion'];
    final supported = supportedSchemaVersions.join(', ');
    if (version == null) {
      missing('schemaVersion');
    } else if (version is! num || version != version.truncate()) {
      add(
        'schemaVersion',
        DsBrandParseExceptionType.invalidValue,
        'The schemaVersion is a whole number. Supported versions: $supported.',
      );
    } else if (!supportedSchemaVersions.contains(version.toInt())) {
      add(
        'schemaVersion',
        DsBrandParseExceptionType.unsupportedSchemaVersion,
        'The file targets brand-schema version $version. Supported '
            'versions: $supported.',
      );
    }
    return (id is String ? id : null, name is String ? name : null);
  }

  /// Whether a problem at [path] concerns a required token or the path to
  /// one; problems elsewhere are ignored.
  static bool _onRequiredPath(String path) =>
      path.isEmpty ||
      DsBrandSchema.tokens.any(
        (token) =>
            token.path == path ||
            token.path.startsWith('$path.') ||
            path.startsWith('${token.path}.'),
      );

  /// Returns [problems] without repeats, ordered by path, then by type.
  static List<DsBrandParseException> _sorted(
    List<DsBrandParseException> problems,
  ) {
    final seen = <(String, DsBrandParseExceptionType)>{};
    return [
      for (final problem in problems)
        if (seen.add((problem.path, problem.type))) problem,
    ]..sort((a, b) {
      final byPath = a.path.compareTo(b.path);
      return byPath != 0 ? byPath : a.type.index.compareTo(b.type.index);
    });
  }

  static DsBrand _brand(String id, String name, Map<String, Object> values) {
    Color color(String path) => values[path]! as Color;
    double size(String path) => values[path]! as double;
    DsTypeStyle style(String role) =>
        values['typography.$role']! as DsTypeStyle;
    DsFeedbackScale status(String scale) => DsFeedbackScale(
      shade100: color('color.$scale.100'),
      shade500: color('color.$scale.500'),
      shade700: color('color.$scale.700'),
    );

    return DsBrand(
      id: id,
      name: name,
      colors: DsBrandColors(
        brand: DsBrandScale(
          shade50: color('color.brand.50'),
          shade100: color('color.brand.100'),
          shade200: color('color.brand.200'),
          shade300: color('color.brand.300'),
          shade400: color('color.brand.400'),
          shade500: color('color.brand.500'),
          shade600: color('color.brand.600'),
          shade700: color('color.brand.700'),
          shade800: color('color.brand.800'),
          shade900: color('color.brand.900'),
        ),
        neutral: DsNeutralScale(
          shade0: color('color.neutral.0'),
          shade50: color('color.neutral.50'),
          shade100: color('color.neutral.100'),
          shade200: color('color.neutral.200'),
          shade300: color('color.neutral.300'),
          shade400: color('color.neutral.400'),
          shade500: color('color.neutral.500'),
          shade600: color('color.neutral.600'),
          shade700: color('color.neutral.700'),
          shade800: color('color.neutral.800'),
          shade900: color('color.neutral.900'),
        ),
        success: status('success'),
        warning: status('warning'),
        error: status('error'),
        info: status('info'),
      ),
      typography: DsBrandTypography(
        display: style('display'),
        headline: style('headline'),
        title: style('title'),
        body: style('body'),
        bodyStrong: style('bodyStrong'),
        label: style('label'),
        caption: style('caption'),
      ),
      spacing: DsSpacing(
        xxs: size('spacing.xxs'),
        xs: size('spacing.xs'),
        sm: size('spacing.sm'),
        md: size('spacing.md'),
        lg: size('spacing.lg'),
        xl: size('spacing.xl'),
        xxl: size('spacing.xxl'),
      ),
      radius: DsRadius(
        sm: size('radius.sm'),
        md: size('radius.md'),
        lg: size('radius.lg'),
        pill: size('radius.pill'),
      ),
      borderWidths: DsBorderWidths(
        thin: size('borderWidth.thin'),
        thick: size('borderWidth.thick'),
      ),
      opacities: DsStateOpacities(
        hovered: size('opacity.hovered'),
        focused: size('opacity.focused'),
        pressed: size('opacity.pressed'),
      ),
      iconSizes: DsIconSizes(
        sm: size('iconSize.sm'),
        md: size('iconSize.md'),
        lg: size('iconSize.lg'),
      ),
    );
  }
}
