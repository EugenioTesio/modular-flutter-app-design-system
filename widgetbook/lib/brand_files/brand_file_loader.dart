import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'brand_file.dart';
import 'loaded_brands.dart';

/// Loader of the Widgetbook's `brands/` folder.
abstract final class BrandFileLoader {
  static const String _folder = 'brands/';

  /// Reads every `.json` file under `brands/` from [bundle].
  ///
  /// In profile builds it prints how long each file took to parse.
  static Future<LoadedBrands> load(AssetBundle bundle) async {
    final manifest = await AssetManifest.loadFromAssetBundle(bundle);
    final paths = manifest.listAssets().where(
      (path) => path.startsWith(_folder) && path.endsWith('.json'),
    );
    final contents = {
      for (final path in paths)
        path.substring(_folder.length): await bundle.loadString(path),
    };
    return fromContents(contents, logParseTimes: kProfileMode);
  }

  /// Parses brand files from their contents, keyed by file name.
  ///
  /// Rules:
  /// * The white label is always listed first, from the built-in brand. A
  ///   `white_label` file must parse to exactly that brand; otherwise it is
  ///   invalid.
  /// * When two files share an id, the second one, by file name, is invalid.
  /// * An invalid file never stops the others.
  /// * Each valid brand is checked with [DsContrastGate.check]. A brand that
  ///   fails stays selectable and keeps its report.
  static LoadedBrands fromContents(
    Map<String, String> contents, {
    bool logParseTimes = false,
  }) {
    final files = <BrandFile>[];
    final ids = <String>{DsBrand.whiteLabel.id};
    final brands = <DsBrand>[];
    final names = contents.keys.toList()..sort();
    for (final fileName in names) {
      final watch = Stopwatch()..start();
      final result = const DsW3cBrandParser().parseJson(contents[fileName]!);
      watch.stop();
      if (logParseTimes) {
        debugPrint(
          'Brand file $fileName parsed in '
          '${(watch.elapsedMicroseconds / 1000).toStringAsFixed(1)} ms',
        );
      }
      files.add(switch (result) {
        DsBrandParseFailure(:final exceptions) => BrandFile(
          fileName: fileName,
          exceptions: exceptions,
        ),
        DsBrandParseSuccess(:final brand) => _accept(
          fileName,
          brand,
          ids,
          brands,
        ),
      });
    }
    brands.sort((a, b) => a.name.compareTo(b.name));
    return LoadedBrands(
      selectable: [DsBrand.whiteLabel, ...brands],
      files: files,
    );
  }

  static BrandFile _accept(
    String fileName,
    DsBrand brand,
    Set<String> ids,
    List<DsBrand> brands,
  ) {
    if (brand.id == DsBrand.whiteLabel.id) {
      return brand == DsBrand.whiteLabel
          ? BrandFile(
              fileName: fileName,
              brand: brand,
              contrast: DsContrastGate.check(brand),
            )
          : _invalid(
              fileName,
              'This file no longer matches DsBrand.whiteLabel. Keep the two '
              'in step.',
            );
    }
    if (!ids.add(brand.id)) {
      return _invalid(
        fileName,
        'duplicate id: another brand file already uses "${brand.id}".',
      );
    }
    brands.add(brand);
    return BrandFile(
      fileName: fileName,
      brand: brand,
      contrast: DsContrastGate.check(brand),
    );
  }

  static BrandFile _invalid(String fileName, String message) => BrandFile(
    fileName: fileName,
    exceptions: [
      DsBrandParseException(
        path: '${DsW3cBrandParser.metadataPath}.id',
        type: DsBrandParseExceptionType.invalidValue,
        message: message,
      ),
    ],
  );
}
