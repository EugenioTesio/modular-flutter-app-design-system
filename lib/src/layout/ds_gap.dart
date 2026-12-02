/// @docImport '../theme/ds_theme_context.dart';
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../brand/ds_spacing.dart';
import '../guidelines/ds_guidelines.dart';
import '../guidelines/ds_guidelines_colors.dart';
import '../guidelines/ds_guidelines_mode.dart';
import '../theme/ds_theme_context.dart';

/// Widget that leaves a gap of one spacing step of the nearest brand.
///
/// Use this between the children of a `Row` or `Column`, instead of a
/// `SizedBox` with a literal size, so the gap follows the nearest brand.
///
/// This is **not** a component: it draws nothing and has no metadata.
///
/// Built-in:
/// * The size comes from [DsThemeContext.dsSpacing], so a nested brand with
///   another spacing scale changes it.
/// * As a direct child of a `Row`, `Column`, or other `Flex`, the gap takes
///   space on the main axis only: a `Row` gets a gap as wide as the step
///   and as tall as nothing, so it never props the row open. Anywhere else
///   it is a square of the step.
/// * While the developer guidelines overlay is on ([DsGuidelines]), the gap
///   is tinted with a square of the step, so reviewers can see which
///   spacing comes from tokens. The tint never changes its size, and
///   release builds never show it.
///
/// Usage:
/// ```dart
/// Column(
///   children: [
///     const Text('Accounts'),
///     const DsGap(DsSpacingStep.sm),
///     DsListTile(title: 'Checking', onTap: openChecking),
///   ],
/// )
/// ```
final class DsGap extends StatelessWidget {
  /// Creates a gap.
  ///
  /// Parameters:
  /// * [step] - The spacing step that sets the gap's size.
  const DsGap(this.step, {super.key});

  /// The spacing step that sets the gap's size.
  final DsSpacingStep step;

  @override
  Widget build(BuildContext context) {
    // Release builds, and trees with nothing that can turn the overlay on,
    // never tint. The gap is one render object either way, so toggling the
    // overlay keeps the layout tree stable.
    final tinted =
        DsGuidelinesMode.isSwitchable(context) &&
        DsGuidelines.isEnabledOf(context);
    return _DsGapBox(
      extent: context.dsSpacing[step],
      tint: tinted ? DsGuidelinesColors.gapTint : null,
    );
  }
}

/// Leaf widget that lays out and tints a gap.
final class _DsGapBox extends LeafRenderObjectWidget {
  const _DsGapBox({required this.extent, required this.tint});

  /// Size of the gap along its axis, in logical pixels.
  final double extent;

  /// Optional tint of the guidelines overlay; null paints nothing.
  final Color? tint;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderDsGap(extent, tint);

  @override
  void updateRenderObject(BuildContext context, _RenderDsGap renderObject) {
    renderObject
      ..extent = extent
      ..tint = tint;
  }
}

/// Render box of a gap: main axis only inside a [RenderFlex], a square
/// elsewhere.
final class _RenderDsGap extends RenderBox {
  _RenderDsGap(this._extent, this._tint);

  double _extent;
  set extent(double value) {
    if (value == _extent) return;
    _extent = value;
    markNeedsLayout();
  }

  Color? _tint;
  set tint(Color? value) {
    if (value == _tint) return;
    _tint = value;
    markNeedsPaint();
  }

  Size get _preferredSize => switch (parent) {
    RenderFlex(direction: Axis.horizontal) => Size(_extent, 0),
    RenderFlex(direction: Axis.vertical) => Size(0, _extent),
    _ => Size.square(_extent),
  };

  @override
  double computeMinIntrinsicWidth(double height) => _preferredSize.width;

  @override
  double computeMaxIntrinsicWidth(double height) => _preferredSize.width;

  @override
  double computeMinIntrinsicHeight(double width) => _preferredSize.height;

  @override
  double computeMaxIntrinsicHeight(double width) => _preferredSize.height;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      constraints.constrain(_preferredSize);

  @override
  void performLayout() => size = computeDryLayout(constraints);

  @override
  void paint(PaintingContext context, Offset offset) {
    final tint = _tint;
    if (tint == null) return;
    context.canvas.drawRect(
      Rect.fromCenter(
        center: (offset & size).center,
        width: _extent,
        height: _extent,
      ),
      Paint()..color = tint,
    );
  }
}
