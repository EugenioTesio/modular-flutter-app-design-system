/// @docImport '../brand/ds_color_scales.dart';
/// @docImport '../components/molecules/ds_inline_message.dart';
/// @docImport 'ds_colors.dart';
library;

/// Value that names the meaning of feedback: information, success, a
/// warning, or an error.
///
/// Use this to set the tone of a [DsInlineMessage], which picks its colors
/// and icon from it.
///
/// This is **not** a color: each tone maps to a pair of [DsColors] roles,
/// such as [DsColors.errorBackground] and [DsColors.errorForeground], and
/// the brand's [DsFeedbackScale] of the same name.
enum DsFeedbackTone {
  /// Neutral information, in the brand-derived information roles.
  info,

  /// A completed action, in the success roles.
  success,

  /// Something that needs attention but does not block, in the warning
  /// roles.
  warning,

  /// A failure that blocks the user, in the error roles.
  error,
}

/// Former name of [DsFeedbackTone].
@Deprecated('Use DsFeedbackTone. Removed in 0.5.0.')
typedef DsMessageTone = DsFeedbackTone;
