# Changelog

All notable changes to the `design_system` package. The package follows
semantic versioning.

## [Unreleased]

## [0.4.1] - 2026-12-21

Compatible with 0.4.0.

**Brand-schema versions accepted: 1**
(`DsW3cBrandParser.supportedSchemaVersions`), unchanged from 0.4.0.

### Fixed

- `DsPageScaffold.primaryAction` stays visible above the on-screen
  keyboard. It used to stay at the bottom of the screen while the keyboard
  was open, so the keyboard hid it whenever a field had focus. It now sits
  right above the keyboard, the body ends above the action, and the action
  goes back to the bottom, inside the safe area, when the keyboard closes.
  The API and the golden images are unchanged.

## [0.4.0] - 2026-12-02

Clearer names, shared component styles, and token steps in component APIs.
**Breaking**: read Migration before upgrading. Renamed APIs keep deprecated
aliases until 0.5.0.

**Brand-schema versions accepted: 1**
(`DsW3cBrandParser.supportedSchemaVersions`). Version 1 is unchanged from
0.3.0: no token path was added, renamed, or removed.

### Added

- `DsBrand.copyWith`, `DsBrandColors.copyWith`, and `DsTypeStyle.copyWith`,
  to build a variant of a brand in code without listing every value.
- `DsW3cBrandParser.metadataKey` and `DsW3cBrandParser.metadataPath`, the
  metadata key of a brand file and the path its problems report.
- `DsTokens.fromBrand`, `DsColors.fromBrand`, and `DsTheme.fromBrand`,
  one verb for deriving tokens, colors, or a theme from a brand and a mode.
- `DsColors[role]`, which reads a color role the way `DsSpacing[step]`
  reads a spacing step.
- `DsInlineMessage.action` and `DsEmptyState.action` take a `DsButton`,
  like `DsPageScaffold.primaryAction`. A button in an inline message takes
  the message's tone colors whatever its variant, so it can carry a
  `qaIdentifier`, shows in the guidelines overlay, and is styled in one
  place.
- `DsIconSizeStep` and `DsIconSizes[step]`, which name a step of the
  icon-size scale the way `DsSpacingStep` names a spacing step.
- `DsSpacing.onlyDirectional`, which returns `EdgeInsetsDirectional`
  insets whose start and end sides follow the reading direction.
- `DsTextField` takes `focusNode`, `autofillHints`, `inputFormatters`,
  `maxLength` (with a counter in the helper style), `textCapitalization`,
  `autocorrect`, and `enableSuggestions`. Autocorrect and suggestions are
  off by default for obscured text.
- The obscured text field and the text field with a character counter are
  checked for accessibility and QA identifiers and have golden images. In
  the Widgetbook, `DsTextField` has a "Character counter" use case and
  knobs for `keyboardType`, `textInputAction`, and `autofillHints`, and the
  inline message and empty state have a knob for their action's variant.

### Changed

- **Breaking**: `DsCard.padding` is a `DsSpacingStep`, applied on every
  side, and defaults to `DsSpacingStep.md`. `DsLoadingIndicator.size` is a
  `DsIconSizeStep` and defaults to `DsIconSizeStep.md`. Both used to take
  raw sizes, which could ignore the brand. See Migration.
- An inline message's action is now a `DsButton`, so its label sits at the
  button's standard inset, 12 logical pixels further in than before. The
  inline-message golden images with an action are regenerated.
- **Breaking** (lints): corner radii are reported by a new rule,
  `ds_avoid_literal_radius`, instead of `ds_avoid_literal_spacing`, so each
  rule name says what it checks. See Migration.
- The contrast gate checks three more pairs at 4.5:1, which the components
  and docs already relied on: `textSecondary` on `surfaceVariant`, and
  `errorForeground` on `background` and `surface`. The white label and the
  sample Forest brand pass them. A brand that fails one now gets a debug
  warning naming it.
- The contrast gate checks `focus` at 3:1 on `infoBackground`,
  `successBackground`, `warningBackground`, and `errorBackground`, because
  an inline message's action can take focus there. The white label and the
  sample Forest brand pass them. A brand that fails one now gets a debug
  warning naming it.
- `DsGap` takes space on the main axis only when it is a direct child of a
  `Row`, `Column`, or other `Flex`: a gap in a `Column` is as tall as its
  step and has no width, so it never widens the column. Elsewhere it is
  still a square. The guidelines tint is still a square of the step.
- The Widgetbook's classes drop the `Ds` prefix, which is for package API
  (`BrandAddon`, `GuidelinesAddon`, `WidgetbookApp`, `BrandFile`,
  `LoadedBrands`), and each file is named after its main class. Its use
  cases are keyed by `DsComponentInfo`, so a misspelled component no
  longer compiles.
- The package, `widgetbook/`, and `lints/` share one set of analysis
  options (`analysis_options_shared.yaml`), with sorted directives, final
  locals, and single quotes everywhere. `dart_test.yaml` declares the
  `golden` and `qa` test tags, so the runner no longer warns about them and
  warns about a misspelled one.
- `lib/src/` now follows the two token layers. Spacing, radius, border
  widths, opacities, and icon sizes moved from `tokens/` to `brand/`, next
  to the other primitives a brand file defines. The semantic mapping moved
  from `theme/` to `tokens/`, the debug-warning helper to `debug/`, the W3C
  parser from `brand/impl/` to `brand/w3c/`, and `ds_color_scale.dart` is
  now `ds_color_scales.dart`. The public library is unchanged; only code
  that imports `package:design_system/src/…` directly must update its
  imports.
- The sample brand file `widgetbook/brands/sample_forest.json` is now
  `forest.json`. Every brand file is named after its brand id, and a test
  checks it.
- An opacity outside 0 to 1 is now reported as "The value must be from 0
  to 1, not …". The required tokens and their ranges now come from one
  internal schema shared by every parser.
- `DsTheme`, `DsTextField`, `DsCard`, and `DsPageScaffold` now share one
  definition of the text-field decoration, the app bar, and the card
  outline, so the theme and the components can't drift apart. Nothing
  renders differently.
- Every debug warning now starts with the same `design_system: ` prefix,
  held in one place. One warning used to start with "Design system:".

### Deprecated

- `DsStatusScale` is renamed `DsFeedbackScale`, so "status" means only a
  component's lifecycle (`DsComponentStatus`). See Migration.
- `DsMessageTone` is renamed `DsFeedbackTone` and moves next to the color
  roles it names. See Migration.
- `DsOpacities` is renamed `DsStateOpacities`, since it holds only
  state-layer opacities. `DsBrand.opacities` and `context.dsOpacities` keep
  their names. See Migration.
- `DsTokens.resolve` and `DsTheme.forBrightness` are replaced by
  `fromBrand`, and `DsColors.role(role)` by `DsColors[role]`. See Migration.
- `DsTextField.hint` is renamed `hintText`, like `helperText`, `errorText`,
  and Flutter's own `InputDecoration.hintText`. See Migration.
- `actionLabel` and `onAction` on `DsInlineMessage` and `DsEmptyState`
  are replaced by `action`. See Migration.

### Fixed

- `dart analyze` run inside `widgetbook/` or `lints/` found nothing,
  because the root analysis options excluded both folders and the pub
  workspace applied that exclude to them too. The root no longer excludes
  them; each keeps its own options, and the root run now covers all three.
- `DsBrandParseFailure.exceptions` is now ordered by path, then by type, as
  documented. It used to be ordered by path only, so two problems on the
  same token could come in either order.
- The README listed shades 0 and 50–900 for every color scale. Only
  `neutral` has shade 0, and the feedback scales have 100, 500, and 700.
- The brand-file guide said colors in other color spaces need a `hex`
  fallback. `srgb`, `hsl`, `hwb`, and `display-p3` are converted; `hex` is
  the fallback for any other space. The guide also lists the Widgetbook's
  web command.
- The library doc said every class is `final`. Every component and value
  class is; `DsBrandParser` is meant to be extended.
- API docs and examples no longer name a consuming project or app
  architecture.
- The API docs of `DsButton`, `DsInlineMessage`, and `DsPageScaffold` link
  the components and parameters they name instead of writing them as code.
  `DsButton` now says that a disabled button in an inline message keeps
  the disabled colors and its focus ring, and `DsPageScaffold` describes
  its title bar.

### Migration

Every deprecated name keeps working until 0.5.0 and shows a deprecation
warning where it's used.

- Rename the feedback types. The brand-file schema doesn't change.

  ```dart
  // Before
  const scale = DsStatusScale(shade100: a, shade500: b, shade700: c);
  DsInlineMessage(tone: DsMessageTone.error, message: text);
  final DsOpacities opacities = context.dsOpacities;

  // After
  const scale = DsFeedbackScale(shade100: a, shade500: b, shade700: c);
  DsInlineMessage(tone: DsFeedbackTone.error, message: text);
  final DsStateOpacities opacities = context.dsOpacities;
  ```

- Derive tokens and themes with `fromBrand`, and read a role with `[]`.

  ```dart
  // Before
  final tokens = DsTokens.resolve(brand, Brightness.dark);
  final theme = DsTheme.forBrightness(brand, brightness);
  final color = context.dsColors.role(DsColorRole.textSecondary);

  // After
  final tokens = DsTokens.fromBrand(brand, Brightness.dark);
  final theme = DsTheme.fromBrand(brand, brightness);
  final color = context.dsColors[DsColorRole.textSecondary];
  ```

- Pass the text field's example as `hintText`.

  ```dart
  // Before
  DsTextField(label: 'Email', hint: 'name@example.com')

  // After
  DsTextField(label: 'Email', hintText: 'name@example.com')
  ```

- If `analysis_options.yaml` switches off `ds_avoid_literal_spacing`
  under the plugin's `diagnostics:`, add the same line for
  `ds_avoid_literal_radius` to keep corner radii unreported too.

  ```yaml
  # Before
  plugins:
    design_system_lints:
      path: ../design-system/lints
      diagnostics:
        ds_avoid_literal_spacing: false

  # After
  plugins:
    design_system_lints:
      path: ../design-system/lints
      diagnostics:
        ds_avoid_literal_spacing: false
        ds_avoid_literal_radius: false
  ```

- Pass the action as a `DsButton`. An inline message's former action was
  tertiary, and an empty state's was primary.

  ```dart
  // Before
  DsInlineMessage(message: text, actionLabel: 'Retry', onAction: reload)
  DsEmptyState(title: title, actionLabel: 'New transfer', onAction: create)

  // After
  DsInlineMessage(
    message: text,
    action: DsButton(
      label: 'Retry',
      variant: DsButtonVariant.tertiary,
      onPressed: reload,
    ),
  )
  DsEmptyState(
    title: title,
    action: DsButton(label: 'New transfer', onPressed: create),
  )
  ```

- Pass a step to `DsCard.padding` and `DsLoadingIndicator.size`. For a
  card with uneven padding, pass the step of its narrowest side and wrap
  the child in a `Padding` with `context.dsSpacing.only(...)` for the rest.

  ```dart
  // Before
  DsCard(padding: context.dsSpacing.all(DsSpacingStep.lg), child: child)
  DsLoadingIndicator(semanticsLabel: label, size: context.dsIconSizes.lg)

  // After
  DsCard(padding: DsSpacingStep.lg, child: child)
  DsLoadingIndicator(semanticsLabel: label, size: DsIconSizeStep.lg)
  ```

## [0.3.0] - 2026-12-02

Brand parsers as a contract. **Breaking**: read Migration before upgrading.

**Brand-schema versions accepted: 1**
(`DsW3cBrandParser.supportedSchemaVersions`). Version 1 is unchanged from
0.2.0.

### Added

- `DsBrandParser` is now a contract that other brand-file formats can
  extend: an implementation writes `parseMap`, and the shared `parseJson`
  decodes the text and rejects a file that isn't a JSON object.
- `dart run melos run widgetbook:web`, which runs the Widgetbook in Chrome
  with hot reload.

### Changed

- **Breaking**: brand files in the W3C Design Tokens format are parsed by
  `DsW3cBrandParser`, an instance of `DsBrandParser`, instead of static
  methods on `DsBrandParser`. `supportedSchemaVersions` moved with it. The
  parser files moved from `lib/src/brand_file/` to `lib/src/brand/`, with
  the W3C implementation in `lib/src/brand/impl/`. See Migration.
- The repository is a Melos workspace. `dart run melos check` replaces
  `tool/check.sh`, and runs the same checks with Melos's built-in
  `analyze` and `test` commands, plus the `analyze:root`, `test:qa`, and
  `doc:check` scripts. The root package, `widgetbook/`, and
  `lints/` share one dependency resolution, and `dart run melos bootstrap`
  resolves them all. The lint plugin moves to analyzer 13.3.0 so that its
  tests resolve with the Flutter SDK's flutter_test. No API or behavior
  change.

### Removed

- `DsBrand.standard`, deprecated in 0.2.0. Use `DsBrand.whiteLabel`.

### Migration

**Parsing a brand file.** Call the W3C parser instead of the static
methods.

```dart
// Before
final result = DsBrandParser.parseJson(brandJson);
final fromMap = DsBrandParser.parseMap(decodedFile);
final versions = DsBrandParser.supportedSchemaVersions;

// After
final result = const DsW3cBrandParser().parseJson(brandJson);
final fromMap = const DsW3cBrandParser().parseMap(decodedFile);
final versions = DsW3cBrandParser.supportedSchemaVersions;
```

Code that only needs some parser can take a `DsBrandParser` and be given
`const DsW3cBrandParser()`.

**`DsBrand.standard`.** It no longer compiles. It was the same brand as the
white label.

```dart
// Before
DsTheme.light(brand: DsBrand.standard);

// After
DsTheme.light(brand: DsBrand.whiteLabel); // or DsTheme.light()
```

## [0.2.0] - 2026-12-01

Multi-brand theming. **Breaking**: read Migration before upgrading.

**Brand-schema versions accepted: 1** (`DsBrandParser.supportedSchemaVersions`).
Version 1 requires 59 token paths, listed under "What a brand file must
contain" in `doc/brand-files.md`.

### Added

- Brands as data: `DsBrand` holds primitive tokens only (`DsBrandColors`
  with brand, neutral, success, warning, error, and info scales;
  `DsBrandTypography`; `DsSpacing`; `DsRadius`; `DsBorderWidths`;
  `DsOpacities`; `DsIconSizes`), and the built-in `DsBrand.whiteLabel`.
- Brand files: `DsBrandParser.parseJson` and `parseMap` read a W3C Design
  Tokens (DTCG) file and return a `DsBrandParseResult`: a
  `DsBrandParseSuccess`, or a `DsBrandParseFailure` that lists every
  problem as a `DsBrandParseException` with its `DsBrandParseExceptionType`.
  Bad input never throws. The designer guide is `doc/brand-files.md`.
- `DsBrandScope` rebrands a subtree. The nearest brand wins, dialogs and
  sheets keep it, and it follows the app's light or dark mode.
- `DsTokens`, the theme extension that holds the resolved tokens, and the
  `context.ds*` getters of `DsThemeContext`: `dsBrand`, `dsColors`,
  `dsTypography`, `dsSpacing`, `dsRadius`, `dsBorderWidths`, `dsOpacities`,
  and `dsIconSizes`. With no theme above, they fall back to the white label
  and print one debug warning.
- `DsColorRole`, the 20 semantic color roles, including the new info roles.
- `DsGap(DsSpacingStep.<step>)`, a gap of one spacing step of the nearest
  brand.
- `DsContrastGate.check(brand)`, which returns a `DsContrastReport` of
  `DsContrastViolation`s for every semantic pair below its required
  contrast in light or dark mode. In debug builds, placing a failing brand
  prints one warning.
- QA identifiers: every component takes an optional `qaIdentifier`, exposed
  to UI automation only in builds made with
  `--dart-define=DS_QA_IDENTIFIERS=true` (`DsQaIdentifiers`).
- `DsGuidelines`, the developer overlay that outlines components by atomic
  level and tints `DsGap`s. It turns on with the widget or
  `--dart-define=DS_GUIDELINES=true`, and never shows in release builds.
- Component metadata: `static const DsComponentInfo info` on every
  component (`DsComponentLevel`, `DsComponentStatus`), listed by
  `DsComponentCatalog.all`. All eight components are `stable` since
  `0.1.0`.
- `widgetbook/`, an internal Widgetbook that shows every component in
  every brand file, mode, and viewport, with the guidelines toggle.
- Golden images of every component state, brand, and mode, compared with a
  5% tolerance so they pass on macOS and Linux.
- `lints/`, the `design_system_lints` analyzer plugin, which reports
  literal colors and spacing, and literal icon sizes, border widths,
  opacities, and primitive brand colors inside components.
- `tool/check.sh`, which runs every analysis, test, and documentation
  check of the repository and stops at the first failing step.
- The `ds-component-builder` agent (`.claude/agents/`) and
  `doc/component-checklist.md`, the checklist that it and human reviewers
  use for building and reviewing components. A Claude Code hook
  (`.claude/settings.json`) asks for the agent's review whenever a file in
  `lib/src/components/` is edited.

### Changed

- Every component reads its colors, text styles, spacing, radius, border
  widths, opacities, and icon sizes from the nearest brand, and only
  through semantic roles. Changing the brand restyles every component.
- Semantic colors come straight from the brand's scales, in light and
  dark. The design system no longer adjusts brand colors to reach
  contrast. The contrast gate reports a failing brand instead.
- Brand and mode switches are instant. The app passes
  `themeAnimationStyle: AnimationStyle.noAnimation` to `MaterialApp`, and
  `DsTokens.lerp` snaps instead of blending.
- `DsTheme.light`, `DsTheme.dark`, and the new `DsTheme.forBrightness` build
  a full `ThemeData` from the brand: color scheme, text theme, cursor, and
  selection colors.
- `DsCard.padding` is `EdgeInsetsGeometry?`. Null means the brand's medium
  spacing step on every side.
- `DsLoadingIndicator.size` is `double?`. Null means the brand's regular
  icon size, `context.dsIconSizes.md`.
- Component files moved to `lib/src/components/<level>/`. The public names
  are unchanged.
- `DsBrand` is no longer `DsBrand(primary:, fontFamily:)`: see Migration.

### Deprecated

- `DsBrand.standard`: use `DsBrand.whiteLabel`. Removed in 0.3.0. It now
  names the white label, whose brand blue differs from the 0.1.0
  `standard` primary color.

### Removed

- `DsBrand(primary:, fontFamily:)`.
- `DsPalette`.
- The static spacing and radius constants, such as `DsSpacing.md` and
  `DsRadius.md`. `DsSpacing` and `DsRadius` are now the brand's value
  classes.
- `DsColors` and `DsTypography` as `ThemeExtension`s:
  `Theme.of(context).extension<DsColors>()` returns null.
- The `example/` gallery app, replaced by `widgetbook/`.

### Migration

**A brand from a primary color.** Export the brand as a brand file and
parse it, or build a full `DsBrand`.

```dart
// Before
final theme = DsTheme.light(
  brand: const DsBrand(primary: Color(0xFF0B6E4F), fontFamily: 'Forest Sans'),
);

// After
final brand = switch (DsBrandParser.parseJson(brandJson)) {
  DsBrandParseSuccess(:final brand) => brand,
  DsBrandParseFailure() => DsBrand.whiteLabel,
};
final theme = DsTheme.light(brand: brand);
```

**`DsPalette`.** Screens use semantic roles. Primitive scales are still
readable from the brand.

```dart
// Before
Container(color: DsPalette.neutral100);

// After
ColoredBox(color: context.dsColors.surface);
// Only when a primitive is really needed:
final neutral100 = context.dsBrand.colors.neutral.shade100;
```

**Static spacing.** Read the nearest brand's scale, or use `DsGap` between
children.

```dart
// Before
Padding(padding: const EdgeInsets.all(DsSpacing.md), child: content);
const SizedBox(height: DsSpacing.md);

// After
Padding(padding: context.dsSpacing.all(DsSpacingStep.md), child: content);
const DsGap(DsSpacingStep.md);
```

**Static radius.**

```dart
// Before
BorderRadius.circular(DsRadius.md);

// After
BorderRadius.circular(context.dsRadius.md);
```

**`DsColors` and `DsTypography` as theme extensions.**

```dart
// Before
final colors = Theme.of(context).extension<DsColors>()!;
final typography = Theme.of(context).extension<DsTypography>()!;

// After
final colors = context.dsColors;
final typography = context.dsTypography;
// Or, from a ThemeData:
final tokens = theme.extension<DsTokens>()!;
```

**`DsCard.padding`.** The default now follows the brand. Code that passed
a padding keeps working. To keep the old fixed 16:

```dart
// Before
const DsCard(child: content); // always 16 on every side

// After
const DsCard(child: content); // the brand's medium step (16 in the white label)
DsCard(padding: const EdgeInsets.all(16), child: content); // a fixed value
```

**`DsLoadingIndicator.size`.** The default now follows the brand's icon
size.

```dart
// Before
const DsLoadingIndicator(semanticsLabel: 'Loading'); // always 24

// After
const DsLoadingIndicator(semanticsLabel: 'Loading'); // the brand's md icon size (24 in the white label)
DsLoadingIndicator(semanticsLabel: 'Loading', size: context.dsIconSizes.lg);
```

**Instant brand and mode switches.** Turn off the theme animation in the
app's `MaterialApp`, so a switch shows the new brand in one frame.

```dart
// Before
MaterialApp(theme: DsTheme.light(), darkTheme: DsTheme.dark());

// After
MaterialApp(
  theme: DsTheme.light(brand: brand),
  darkTheme: DsTheme.dark(brand: brand),
  themeAnimationStyle: AnimationStyle.noAnimation,
);
```

**`DsBrand.standard`.** It still compiles with a deprecation warning.

```dart
// Before
DsTheme.light(brand: DsBrand.standard);

// After
DsTheme.light(brand: DsBrand.whiteLabel); // or DsTheme.light()
```

## 0.1.1

Moved to its own repository. No API or behavior change.

## 0.1.0

First interim release.

- Primitive tokens: `DsPalette` (neutral, success, warning, and error
  scales), `DsSpacing` (4 · 8 · 12 · 16 · 24 · 32 · 48), and `DsRadius`
  (4 · 8 · 16 · pill).
- Semantic tokens as `ThemeExtension`s: `DsColors` and `DsTypography`, read
  with `context.dsColors` and `context.dsTypography`.
- One brand configuration, `DsBrand(primary, fontFamily)`, and the themes
  `DsTheme.light` and `DsTheme.dark` derived from it. Text roles reach at
  least 4.5:1 contrast, and the action color reaches at least 4.5:1 against
  the page, for any brand color.
- Atoms: `DsButton` (primary, secondary, and tertiary; loading; disabled),
  `DsTextField` (label, hint, helper, error, disabled), and
  `DsLoadingIndicator`.
- Molecules: `DsCard`, `DsListTile`, `DsInlineMessage` with `DsMessageTone`,
  and `DsEmptyState`.
- Template: `DsPageScaffold`.
- Every component is tested for tap targets, labels, and text contrast in
  both themes, and for layout at 200% text size on a 320-wide screen.
