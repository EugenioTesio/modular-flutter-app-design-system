import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import 'addons/brand_addon.dart';
import 'addons/guidelines_addon.dart';
import 'brand_files/loaded_brands.dart';
import 'catalog/catalog_directory.dart';
import 'use_cases/component_use_cases.dart';

/// The design system's Widgetbook: every component in every brand, mode, and
/// viewport, with or without the developer guidelines overlay.
final class WidgetbookApp extends StatelessWidget {
  /// Creates the Widgetbook for [brands].
  const WidgetbookApp({super.key, required this.brands});

  /// The brands read from the `brands/` folder.
  final LoadedBrands brands;

  @override
  Widget build(BuildContext context) {
    return Widgetbook.material(
      directories: CatalogDirectory.build(
        useCases: ComponentUseCases.all,
        brands: brands,
      ),
      // Outermost first: the viewport sizes the use case, the theme addon
      // sets the mode, the brand addon places the brand in that mode, and the
      // guidelines addon outlines the components inside it.
      addons: [
        ViewportAddon([
          Viewports.none,
          IosViewports.iPhone13,
          IosViewports.iPadAir4,
        ]),
        MaterialThemeAddon(
          themes: [
            WidgetbookTheme(name: 'Light', data: DsTheme.light()),
            WidgetbookTheme(name: 'Dark', data: DsTheme.dark()),
          ],
        ),
        BrandAddon(brands.selectable, failingContrast: brands.failingContrast),
        GuidelinesAddon(),
      ],
    );
  }
}
