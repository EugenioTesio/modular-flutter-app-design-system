# Design System

This repository holds `design_system`, a multi-brand Flutter design system. Any Flutter app can depend on it, whether it is a single codebase or split into modules, so its documentation never assumes a particular app architecture. Everything exported from `package:design_system/design_system.dart` is public API that app developers read.

Keep every document agnostic: README, API docs, the checklist, and the brand-file guide name no consuming project, package, or architecture. Write "the app", "a screen", or "app developers".

## Conventions

### Public API documentation

Every public declaration an app can use has a proper dartdoc comment, written in the same change as the code. That covers everything exported from `package:design_system/design_system.dart`. The style follows the user's reference classes (`WebviewNavigationHandler` and `PageReadyHandler` in their `flutter-safe-webview` package) on top of Effective Dart.

**Classes, contracts, enums, typedefs, and extensions** use this shape, in this order. Skip a paragraph only when it has nothing to say.

The role noun is, for example, "Contract that…", "Value that…", "Exception returned when…", or "Function that…".

```dart
/// <Role noun> that <does what>.
///
/// Use this when/to <situation in which an app developer reaches for it>.
///
/// This is **not** <the thing it is easily confused with>.
///
/// Built-in: <what the design system wires or does automatically>.
///
/// <Rules, behaviors, and edge cases, as prose or a bullet list.>
///
/// Usage:
/// ```dart
/// <a short, realistic example>
/// ```
```

- The label line ("Usage:", "Usage from a test:", "Examples:") sits directly above the code block, with no blank line between them. Always tag the fence with a language (`dart`, `json`, `text`).

**Constructors** start "Creates a/an <thing>." and list every parameter:

```dart
/// Creates a route-not-found exception.
///
/// Parameters:
/// * [path] - The location that was requested.
/// * [body] - Optional extra values; defaults to empty.
```

**Methods** start with a third-person verb, list their parameters the same way under `Parameters:`, then say what they return and how they fail (`Err`, throw, or `null`).

**Fields and getters** use a noun phrase ("Address that was registered twice…"). Nullable ones start with "Optional…", and booleans start with "Whether…". Enum values use a short noun phrase.

**Always:**
- Use `///`, never `@param`/`@return`/`@throws` tags.
- Link identifiers with `[Name]`, using `/// @docImport '…';` above `library;` for symbols the file doesn't import. Use backticks only for literals, keywords, code, and names that don't exist yet.
- State defaults, nullability, failures, and privacy rules (no credentials or personal data in logs, analytics, or crash reports).
- Never put spec IDs (`FR-…`, `SC-…`) in public docs.
- `public_member_api_docs` and `comment_references` enforce presence and links; `flutter analyze` and `dart doc --dry-run` must report 0 issues.

### Naming

- Error and failure types are named `…Exception`, `implements Exception`, and live in `lib/src/exceptions/`, one file each. A sealed base keeps its variants in its own file. Contracts return them in an `Err` rather than throwing, except wiring mistakes such as `DuplicateEndpointException`.
- Use "type", not "kind", for classifications: `EndpointType`, `ApiExceptionType`.
- Scope names to their feature: `AppInfoEnvironment`, `BoolFeatureFlag`, `DevicePermissionStatus`. Avoid generic names.
- Don't write loose top-level helpers. Group them as static methods of a class, and don't invent a helper the SDK already provides (use `mapEquals`/`setEquals`).
- Use explicit field names, such as `queryParams`, not `query`.

### Tests

- Describe every test in Gherkin notation: a `// Feature:` header, `group('Given …')`, `test('When …, Then …')`, and `// Given` / `// When` / `// Then` sections in the body.

## Design System rules

These rules add to the conventions above, in this repository only.

### Layout

- The package is at the root. `widgetbook/` (the internal Widgetbook app) and `lints/` (the `design_system_lints` analyzer plugin) are separate projects with their own `pubspec.yaml`.
- The root, `widgetbook/`, and `lints/` form one pub workspace with one `pubspec.lock`, managed with Melos. `dart run melos bootstrap` resolves all three.
- `lints/` pins `analyzer` 13.3.0, with the matching `analysis_server_plugin` 0.3.18 and `analyzer_testing` 0.3.2. The `test` releases that accept `analyzer` 14 need a newer `test_api` than the Flutter SDK's `flutter_test` pins, so the workspace couldn't resolve with them. Move the three together, and only to versions whose `test` still resolves with `flutter_test`.
- `widgetbook/brands/` is the only brands folder. The package's tests read it by path.
- `lib/src/` follows the two token layers:
  - `brand/` holds `DsBrand` and every primitive a brand file defines (colors, color scales, typography, spacing, radius, border widths, opacities, icon sizes), the `DsBrandParser` contract, and `DsBrandParseResult`. Format implementations live in a subfolder named after the format, such as `brand/w3c/` for `DsW3cBrandParser` and its internal helpers. The contract never imports from them.
  - `tokens/` holds the semantic layer only: `DsTokens`, `DsColors`, `DsColorRole`, `DsTypography`, and the semantic mapping.
  - `theme/` places a brand: `DsTheme`, `DsBrandScope`, and the `context.ds*` getters. `debug/` holds the debug-warning helper.
- Brand files are named `<brand id>.json`; `test/brand/brand_files_test.dart` checks it.
- `test/` mirrors `lib/src/`. Shared fixtures live in `test/fixtures/`, shared helpers in `test/support/`, and the golden comparator's own tests in `test/goldens/`.
- `doc/component-checklist.md` is the checklist every component meets, and `dart run melos check` is the one command that verifies the repository. Its scripts live under `melos:` in the root `pubspec.yaml`.
- Use `dart analyze` at the root. `flutter analyze` doesn't run the lint plugin, so it misses the token reports.
- The test tags are `golden` and `qa`, declared in `dart_test.yaml` and listed under "Test tags" in `README.md`. A new tag goes in both. The runner warns about a tag that isn't declared, so treat that warning as a typo. If `melos check` must run its tests with extra flags, as with `qa`, add a script under `melos:` in `pubspec.yaml` and a step that calls it.

### Tokens

- Brands come from the tree, never from constructor parameters. A component reads every token from `context.ds*`: `dsColors`, `dsTypography`, `dsSpacing`, `dsRadius`, `dsBorderWidths`, `dsOpacities`, and `dsIconSizes`.
- Use semantic colors only (`context.dsColors.<role>`). Never read the brand's primitive scales inside a component.
- No literal visual values: no colors, sizes, spacing, radii, border widths, or opacities written as numbers. Tap targets use `kMinInteractiveDimension`.
- Token group classes follow one plural rule: a group named after a scale or a mass noun stays singular (`DsSpacing`, `DsRadius`, `DsTypography`), and a group of separate, countable values is plural (`DsBorderWidths`, `DsIconSizes`, `DsStateOpacities`). Color scales are named after what they're for: `DsBrandScale`, `DsNeutralScale`, `DsFeedbackScale`.
- Never add a primitive token or a semantic role silently. A new primitive token is a brand-schema change: draft a request with the token path, its type, the reason, and the white-label value. A new semantic role needs a change to the semantic mapping and to the contrast gate's pair list. Both go to review first.

### Widgets

- Never write a `Widget`-returning method or getter. Subwidgets are private `StatelessWidget` classes. Load the `flutter:widget-composition` skill before UI work when it's installed. `test/architecture/widget_composition_test.dart` checks this rule either way.

### Exceptions

- `…Exception` types live in `lib/src/exceptions/`, one file each.
- The brand parser never throws for bad input. It returns a `DsBrandParseResult`, and a failure lists every problem as a `DsBrandParseException`.

### Lifecycle

- New components start `experimental`, with `since:` the next minor version after `version:` in `pubspec.yaml`.
- A deprecation names its replacement and its removal version, as `@Deprecated('Use <X>. Removed in <version>.')`, and lasts at least one minor release.
- A component's `**Status**:` line always matches its `info.status`.

### Changelog

- Every change gets a CHANGELOG entry under `## [Unreleased]`, in Added, Changed, Deprecated, Removed, or Fixed.
- A breaking change also gets a **Migration** note with before and after code.

### Before finishing

- Run `dart run melos check`. Every one of its 5 steps must pass. It stops at the first failing step and names it.

### Delegation

- Delegate component work to the `ds-component-builder` agent (`.claude/agents/ds-component-builder.md`): creating a component, extending one, or reviewing one against `doc/component-checklist.md`.
- A `PostToolUse` hook (`.claude/settings.json`, which runs `.claude/hooks/ds-component-review.sh`) enforces this. After every Edit or Write of a file in `lib/src/components/`, it reminds you to have `ds-component-builder` review that component and fix what it finds. Run the review once per component, after your last edit to it, and leave the fixes to the agent. The hook skips the agent's own edits, so its fixes don't ask for another review. Edits made through Bash don't trigger it, so edit component files with Edit or Write. A parent repository that includes this one as a git submodule can forward this hook to its own sessions; there, the agent works from the submodule's folder.
