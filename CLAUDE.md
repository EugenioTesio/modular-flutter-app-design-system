# Design System

This repository holds `design_system`, the design system of the modular Flutter app. Micro apps and the App Shell get it through Foundations, which pins one release and re-exports `package:design_system/design_system.dart` unchanged, so everything that library exports is public API that micro app developers read.

The conventions below are copied verbatim from the container repository's `CLAUDE.md`. In this repository, "public API" means everything exported from `package:design_system/design_system.dart`.

## Conventions (required in every module)

### Public API documentation

Every public declaration a micro app can use has a proper dartdoc comment, written in the same change as the code. That covers everything exported from `package:foundations/foundations.dart`, and later the public surfaces of Core and each micro app. The style follows the user's reference classes (`WebviewNavigationHandler` and `PageReadyHandler` in their `flutter-safe-webview` package) on top of Effective Dart.

**Classes, contracts, enums, typedefs, and extensions** use this shape, in this order. Skip a paragraph only when it has nothing to say.

The role noun is, for example, "Contract that…", "Value that…", "Exception returned when…", or "Function that…".

```dart
/// <Role noun> that <does what>.
///
/// Use this when/to <situation in which a micro app reaches for it>.
///
/// This is **not** <the thing it is easily confused with>.
///
/// Built-in: <who implements or wires it, for example Core or the host, and what happens automatically>.
///
/// <Rules, behaviors, and edge cases, as prose or a bullet list.>
///
/// Usage from a micro app:
/// ```dart
/// <a short, realistic example>
/// ```
```

- The label line ("Usage from a micro app:", "Usage from a provider:", "Examples:") sits directly above the code block, with no blank line between them. Always tag the fence with a language (`dart`, `json`, `text`).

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
- `widgetbook/brands/` is the only brands folder. The package's tests read it by path.
- `doc/component-checklist.md` is the checklist every component meets, and `tool/check.sh` is the one command that verifies the repository.
- Use `dart analyze` at the root. `flutter analyze` doesn't run the lint plugin, so it misses the token reports.
- The test tags are `golden` and `qa`, listed under "Test tags" in `README.md`. There is no `dart_test.yaml`, so the runner warns about undeclared tags; ignore that warning. A new tag gets a row in that table, and `tool/check.sh` names it in its own command if it needs one.

### Tokens

- Brands come from the tree, never from constructor parameters. A component reads every token from `context.ds*`: `dsColors`, `dsTypography`, `dsSpacing`, `dsRadius`, `dsBorderWidths`, `dsOpacities`, and `dsIconSizes`.
- Use semantic colors only (`context.dsColors.<role>`). Never read the brand's primitive scales inside a component.
- No literal visual values: no colors, sizes, spacing, radii, border widths, or opacities written as numbers. Tap targets use `kMinInteractiveDimension`.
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

- Run `tool/check.sh`. Every one of its 8 steps must pass. It stops at the first failing step and names it.

### Delegation

- Delegate component work to the `ds-component-builder` agent (`.claude/agents/ds-component-builder.md`): creating a component, extending one, or reviewing one against `doc/component-checklist.md`.
- A `PostToolUse` hook (`.claude/settings.json`, which runs `.claude/hooks/ds-component-review.sh`) enforces this. After every Edit or Write of a file in `lib/src/components/`, it reminds you to have `ds-component-builder` review that component and fix what it finds. Run the review once per component, after your last edit to it, and leave the fixes to the agent. The hook skips the agent's own edits, so its fixes don't ask for another review. Edits made through Bash don't trigger it, so edit component files with Edit or Write. Sessions started in the container repository run this hook too, and start the agent from `design-system/`.
