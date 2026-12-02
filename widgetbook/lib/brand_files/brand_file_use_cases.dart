import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import 'brand_file.dart';
import 'loaded_brands.dart';

part 'brand_problem_report.dart';
part 'brand_token_preview.dart';

/// The "Brand files" category: a token preview for each valid brand file,
/// headed by its contrast report when it fails the gate, and a problem report
/// for each invalid one.
abstract final class BrandFileUseCases {
  /// Returns the category for [brands].
  static WidgetbookCategory category(LoadedBrands brands) => WidgetbookCategory(
    name: 'Brand files',
    children: [
      for (final file in brands.files)
        if (file.brand case final brand?)
          WidgetbookComponent(
            name: file.contrast?.passed == false
                ? '⚠ ${brand.name}'
                : brand.name,
            useCases: [
              WidgetbookUseCase(
                name: 'Tokens',
                builder: (_) =>
                    BrandTokenPreview(brand: brand, contrast: file.contrast),
              ),
            ],
          )
        else
          WidgetbookComponent(
            name: '⚠ ${file.fileName}',
            useCases: [
              WidgetbookUseCase(
                name: 'Problems',
                builder: (_) => BrandProblemReport(file: file),
              ),
            ],
          ),
    ],
  );
}
