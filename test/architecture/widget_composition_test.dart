// Feature: Widgets are composed from widget classes, never from methods that
// return a Widget, so each part rebuilds on its own and shows up in the
// widget inspector.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Given the widget code of the package and of the Widgetbook', () {
    test('When its methods and getters are scanned, '
        'Then none returns a Widget except framework overrides', () {
      // Given
      final files = [
        for (final folder in ['lib', 'widgetbook/lib'])
          ...Directory(folder)
              .listSync(recursive: true)
              .whereType<File>()
              .where((file) => file.path.endsWith('.dart')),
      ];

      // When
      final offenders = [
        for (final file in files)
          for (final (line, name) in _WidgetComposition.widgetReturning(
            file.readAsStringSync(),
          ))
            '${file.path}:$line: $name',
      ];

      // Then
      expect(offenders, isEmpty);
    });
  });

  group('Given source with Widget-returning helpers', () {
    test('When it is scanned, Then each helper is reported with its line, '
        'and overrides, fields, and function types are not', () {
      // Given
      const source = '''
final class Sample extends StatelessWidget {
  final Widget child;
  final Widget Function(BuildContext) builder;

  @override
  Widget build(BuildContext context) => child;

  Widget _buildHeader() => const Text('Header');

  Widget get footer => const SizedBox();

  static Widget? _label(String text) {
    return Text(text);
  }
}
''';

      // When
      final found = _WidgetComposition.widgetReturning(source);

      // Then
      expect(found, [(8, '_buildHeader'), (10, 'footer'), (12, '_label')]);
    });
  });
}

/// Source scan for methods and getters that return a widget.
abstract final class _WidgetComposition {
  /// A method or getter declaration whose return type is a widget; group 1
  /// is its name.
  static final RegExp _declaration = RegExp(
    r'^\s*(?:static\s+)?(?:Widget|PreferredSizeWidget)\??\s+(?:get\s+)?'
    r'(\w+)\s*(?:\(|=>|\{)',
  );

  /// Returns the line number and name of every method or getter in [source]
  /// that returns a widget, leaving out `@override` members such as `build`.
  static List<(int, String)> widgetReturning(String source) {
    final lines = source.split('\n');
    return [
      for (var index = 0; index < lines.length; index++)
        if (_declaration.firstMatch(lines[index]) case final match?)
          if (match.group(1) != 'Function' &&
              !_WidgetComposition._isOverride(lines, index))
            (index + 1, match.group(1)!),
    ];
  }

  /// Whether the declaration at [index] follows an `@override` annotation.
  static bool _isOverride(List<String> lines, int index) {
    for (var previous = index - 1; previous >= 0; previous--) {
      final line = lines[previous].trim();
      if (line.isEmpty) continue;
      return line == '@override';
    }
    return false;
  }
}
