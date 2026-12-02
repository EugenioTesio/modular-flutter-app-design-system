/// @docImport '../theme/ds_brand_scope.dart';
/// @docImport 'impl/ds_w3c_brand_parser.dart';
library;

import 'dart:convert';

import '../exceptions/ds_brand_parse_exception.dart';
import 'ds_brand.dart';
import 'ds_brand_parse_result.dart';

/// Contract that turns a brand file into a [DsBrand].
///
/// Use this as the type of whatever reads brand files, or extend it to read
/// a brand-file format the design system doesn't ship. An implementation only
/// writes [parseMap]; [parseJson] decodes the text and calls it.
///
/// This is **not** a loader: it never reads files, assets, or the network.
/// Where the file comes from is the caller's choice. Pass it the text or the
/// decoded JSON.
///
/// Built-in: [DsW3cBrandParser] reads files in the W3C Design Tokens format,
/// which Figma Variables and Tokens Studio export.
///
/// Rules every implementation follows:
/// * Parsing never throws for a bad file. It returns a [DsBrandParseSuccess]
///   with the brand, or a [DsBrandParseFailure] that lists every problem
///   found, each as a [DsBrandParseException] with its path.
/// * Problem messages never repeat the file's contents beyond the offending
///   value, so they are safe to log.
///
/// Usage:
/// ```dart
/// final class SingleColorBrandParser extends DsBrandParser {
///   const SingleColorBrandParser();
///
///   @override
///   DsBrandParseResult parseMap(Map<String, Object?> map) {
///     if (map['primary'] is! String) {
///       return DsBrandParseFailure(const [
///         DsBrandParseException(
///           path: 'primary',
///           type: DsBrandParseExceptionType.missingToken,
///           message: 'The brand needs a "primary" color.',
///         ),
///       ]);
///     }
///     return DsBrandParseSuccess(brandFrom(map));
///   }
/// }
///
/// // Code that only needs "a parser" takes the contract.
/// DsBrand brandOrWhiteLabel(DsBrandParser parser, String json) =>
///     switch (parser.parseJson(json)) {
///       DsBrandParseSuccess(:final brand) => brand,
///       DsBrandParseFailure() => DsBrand.whiteLabel,
///     };
/// ```
abstract class DsBrandParser {
  /// Creates a brand parser.
  const DsBrandParser();

  /// Parses a brand file from its text.
  ///
  /// Parameters:
  /// * [json] - The file's contents, as JSON text.
  ///
  /// Returns what [parseMap] returns for the decoded root object. Text that
  /// is not JSON, or whose root is not an object, gives a
  /// [DsBrandParseFailure] with one exception of type
  /// [DsBrandParseExceptionType.malformedFile], without calling [parseMap].
  DsBrandParseResult parseJson(String json) {
    final Object? decoded;
    try {
      decoded = jsonDecode(json);
    } on FormatException catch (error) {
      final at = error.offset == null ? '' : ' (at character ${error.offset})';
      return DsBrandParseFailure([
        DsBrandParseException(
          path: '',
          type: DsBrandParseExceptionType.malformedFile,
          message: 'The file is not valid JSON$at.',
        ),
      ]);
    }
    if (decoded is! Map || decoded.keys.any((key) => key is! String)) {
      return DsBrandParseFailure(const [
        DsBrandParseException(
          path: '',
          type: DsBrandParseExceptionType.malformedFile,
          message: 'The root of the file must be a JSON object.',
        ),
      ]);
    }
    return parseMap({
      for (final MapEntry(:key, :value) in decoded.entries)
        key as String: value,
    });
  }

  /// Parses a brand file that is already decoded from JSON.
  ///
  /// Parameters:
  /// * [map] - The file's root object, as `jsonDecode` returns it.
  ///
  /// Returns a [DsBrandParseSuccess] with the brand, or a
  /// [DsBrandParseFailure] with one [DsBrandParseException] per problem.
  /// Never throws for a bad file.
  DsBrandParseResult parseMap(Map<String, Object?> map);
}
