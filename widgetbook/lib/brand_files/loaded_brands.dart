import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';

import 'brand_file.dart';

/// The brands the Widgetbook offers, and every file it read.
@immutable
final class LoadedBrands {
  /// Creates the Widgetbook's brands.
  const LoadedBrands({required this.selectable, required this.files});

  /// Brands the brand switcher lists: the white label first, then every
  /// valid brand file, sorted by name.
  final List<DsBrand> selectable;

  /// Every file of the brands folder, valid or not, sorted by file name.
  final List<BrandFile> files;

  /// Valid brands that fail the contrast gate. They stay selectable, marked
  /// with a warning.
  Set<DsBrand> get failingContrast => {
    for (final file in files)
      if (file.brand case final brand? when file.contrast?.passed == false)
        brand,
  };
}
