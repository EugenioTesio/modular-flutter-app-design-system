import 'dart:io';

/// Source files, patterns, and versions the architecture tests read.
abstract final class DsSourceFiles {
  /// A public component class declaration; group 1 is its name.
  static final RegExp componentClass = RegExp(
    r'^final class (Ds\w+) extends (?:StatelessWidget|StatefulWidget)',
    multiLine: true,
  );

  /// Returns every Dart file under [folder], recursively.
  ///
  /// Parameters:
  /// * [folder] - A folder relative to the package root, such as `lib`.
  static List<File> dartFiles(String folder) =>
      Directory(folder)
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .toList();

  /// Returns the file-name form of a class name, such as `ds_button` for
  /// `DsButton`.
  ///
  /// Parameters:
  /// * [className] - A class name in upper camel case.
  static String snakeCase(String className) => className
      .replaceAllMapped(
        RegExp('(?<=[a-z0-9])([A-Z])'),
        (match) => '_${match[1]}',
      )
      .toLowerCase();

  /// Returns the `version:` of a pubspec, such as `0.3.0`.
  ///
  /// Parameters:
  /// * [pubspec] - Path of the pubspec. Defaults to the package's own.
  static String versionOf([String pubspec = 'pubspec.yaml']) => RegExp(
    r'^version: (\d+\.\d+\.\d+)',
    multiLine: true,
  ).firstMatch(File(pubspec).readAsStringSync())!.group(1)!;

  /// Returns the major, minor, and patch parts of the package's version,
  /// the last version released.
  static (int, int, int) packageVersion() => parse(versionOf());

  /// Returns the parts of a `major.minor.patch` version.
  ///
  /// Parameters:
  /// * [version] - A version such as `0.3.0`.
  static (int, int, int) parse(String version) {
    final parts = version.split('.').map(int.parse).toList();
    return (parts[0], parts[1], parts[2]);
  }
}
