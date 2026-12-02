import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';

/// One file of the brands folder, with the brand it describes or the
/// exceptions that rejected it.
@immutable
final class BrandFile {
  /// Creates a brand file entry.
  const BrandFile({
    required this.fileName,
    this.brand,
    this.exceptions = const [],
    this.contrast,
  });

  /// The file's name, such as `forest.json`.
  final String fileName;

  /// Optional brand the file describes; null when the file is invalid.
  final DsBrand? brand;

  /// Every exception that rejected the file; empty when it is valid.
  final List<DsBrandParseException> exceptions;

  /// Optional contrast report of the brand; null when the file is invalid.
  /// A brand that fails the gate stays selectable.
  final DsContrastReport? contrast;
}
