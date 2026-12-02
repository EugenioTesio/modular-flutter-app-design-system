part of 'brand_file_use_cases.dart';

/// Report of every exception that rejected one brand file.
final class BrandProblemReport extends StatelessWidget {
  /// Creates a problem report.
  const BrandProblemReport({super.key, required this.file});

  /// The rejected file.
  final BrandFile file;

  @override
  Widget build(BuildContext context) {
    final colors = context.dsColors;
    final typography = context.dsTypography;
    return ColoredBox(
      color: colors.background,
      child: ListView(
        padding: context.dsSpacing.all(DsSpacingStep.lg),
        children: [
          _Heading(
            '${file.fileName}: ${file.exceptions.length} problem(s). '
            'It is left out of the brand switcher.',
          ),
          for (final exception in file.exceptions)
            Padding(
              padding: context.dsSpacing.only(bottom: DsSpacingStep.sm),
              child: DsInlineMessage(
                tone: DsFeedbackTone.error,
                title:
                    '${exception.path.isEmpty ? '(whole file)' : exception.path}'
                    ' · ${exception.type.name}',
                message: exception.message,
              ),
            ),
          Text(
            'Fix the file, then restart the Widgetbook.',
            style: typography.body.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}
