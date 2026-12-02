import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import '../ds_lint_elements.dart';

/// Rule that reports literal corner radii in `lib/` code, which ignore the
/// nearest brand.
///
/// It reports each non-zero number literal passed to
/// `BorderRadius.circular` and `Radius.circular`. Zero and files outside
/// `lib/` are never reported.
final class DsAvoidLiteralRadius extends AnalysisRule {
  /// Creates the rule.
  DsAvoidLiteralRadius()
    : super(
        name: 'ds_avoid_literal_radius',
        description:
            'Literal corner radii ignore the brand; use the radius tokens.',
      );

  /// The diagnostic this rule reports.
  static const LintCode code = LintCode(
    'ds_avoid_literal_radius',
    'Literal corner radius: it ignores the nearest brand.',
    correctionMessage: 'Use `context.dsRadius.<step>`.',
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    if (!context.isInLibDir) return;
    registry.addInstanceCreationExpression(this, _Visitor(this));
  }
}

final class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final DsAvoidLiteralRadius rule;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final constructor = node.constructorName.element;
    final type = constructor?.enclosingElement;
    final isCircular =
        (DsLintElements.isFlutterClass(type, 'BorderRadius') ||
            DsLintElements.isFlutterClass(type, 'Radius')) &&
        constructor?.name == 'circular';
    if (!isCircular) return;

    for (final expression in DsLintElements.allArguments(
      node.argumentList,
    ).nonNulls) {
      final literal = DsLintElements.numberLiteral(expression, nonZero: true);
      if (literal != null) rule.reportAtNode(literal);
    }
  }
}
