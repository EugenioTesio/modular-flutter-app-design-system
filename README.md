<p align="center">
  <img src="doc/images/cover.svg" width="100%" alt="design_system cover: the same accounts screen in the blue white-label brand and the green Forest brand, with the developer guidelines overlay outlining atoms, molecules, and the template, next to the tagline Multi-brand, Atomic, Accessible, a W3C Design Tokens (DTCG) badge, and a ribbon of primitive color scales mapped to semantic tokens.">
</p>

# design_system

A multi-brand Flutter design system for any app, from a single codebase to a modular one. It ships brands, tokens, light and dark themes, and accessible components that always draw with the nearest brand. The package is `design_system`, and its single public library is `package:design_system/design_system.dart`.

What it gives you:

- **[Atomic components](#atomic-design)**: atoms, molecules, organisms, and templates, each declaring its level and lifecycle status.
- **[Two layers of tokens](#tokens-primitives-and-semantics)**: brands hold primitive values, and components read only semantic ones.
- **[Multi-branding](#multi-branding)**: a brand is a JSON file in the W3C Design Tokens standard, which Figma and many other tools export. An app can switch brands at runtime, instantly.
- **[A brand for one screen](#rebranding-one-screen)**: any screen or section can carry its own brand, and the nearest brand wins.
- **[Guardrails](#guardrails)**: a contrast gate for every brand, and lint rules that reject literal colors and sizes.
- **[Auditing tools](#auditing-tools)**: a guidelines overlay that outlines components by level, and opt-in identifiers for UI automation.
- **[A Widgetbook](#widgetbook)** with every component in every brand, mode, and viewport.
- **[Tests you can trust](#testing)**: golden images of every state, brand, and mode, an accessibility harness, and one command that checks everything.
- **[A component agent](#building-components-with-an-agent)** that builds and reviews components against the same checklist as human reviewers.

## Installing

Add the package from git, pinned to a release tag, in your app's `pubspec.yaml`:

```yaml
dependencies:
  design_system:
    git:
      url: https://github.com/EugenioTesio/modular-flutter-app-design-system.git
      ref: v0.3.0
```

Then import its single library:

```dart
import 'package:design_system/design_system.dart';
```

The package depends at runtime on the Flutter SDK only. Releases are tagged `vX.Y.Z` and follow semantic versioning. [CHANGELOG.md](CHANGELOG.md) lists what each release changed.

## Atomic design

Components are organized by [atomic design](https://atomicdesign.bradfrost.com/chapter-2/). Each level builds on the one before:

| Level | What it is | Components | Guidelines color |
|-------|------------|------------|------------------|
| **Atom** | The smallest useful piece. It can't be split without losing its meaning. | `DsButton`, `DsTextField`, `DsLoadingIndicator` | Pink |
| **Molecule** | A few atoms that work as one unit. | `DsCard`, `DsListTile`, `DsInlineMessage`, `DsEmptyState` | Blue |
| **Organism** | A distinct section of a screen, made of molecules and atoms, such as a sign-in form. | None yet | Orange |
| **Template** | The layout of a whole page, with slots for content. | `DsPageScaffold` | Green |

Every component:

- **Declares its metadata.** Each has `static const DsComponentInfo info`, with its `level`, its lifecycle `status`, and the release it appeared in (`since`). `DsComponentCatalog.all` lists every component in level order. The Widgetbook, the tests, and the guidelines overlay all read this one list.
- **Is `final`.** Screens compose components; they never subclass them.
- **Takes no brand.** It reads every color, text style, size, and spacing from the nearest brand (see [Rebranding one screen](#rebranding-one-screen)).
- **Is accessible.** Tap targets are at least 48 × 48. Every control has a label, and text meets its contrast ratio. Layouts hold at twice the default text size on a 320-wide screen.
- **Supports UI automation.** An optional `qaIdentifier` lets tests find it (see [QA identifiers](#qa-identifiers)).

## Tokens: primitives and semantics

Tokens come in two layers. A **brand** holds the primitive values. The design system maps them to **semantic** tokens, in light and dark mode, and components read only the semantic layer.

```mermaid
flowchart LR
  file["Brand file<br/>(W3C Design Tokens JSON)"] --> parser["DsW3cBrandParser"]
  parser --> brand["DsBrand<br/>primitive tokens"]
  white["DsBrand.whiteLabel<br/>(built in)"] --> brand
  brand --> mapping["Semantic mapping<br/>light / dark"]
  mapping --> tokens["DsTokens<br/>semantic tokens"]
  tokens --> context["context.dsColors<br/>context.dsSpacing …"]
  context --> components["Components"]
```

### Primitive tokens

Primitive tokens are the raw values of a brand. Components never read them directly.

| Group | Values |
|-------|--------|
| Colors (`DsBrandColors`) | Six scales: `brand` with shades 50–900, `neutral` with shades 0 and 50–900, and `success`, `warning`, `error`, and `info` with shades 100, 500, and 700. |
| Typography (`DsBrandTypography`) | Seven roles: `display`, `headline`, `title`, `body`, `bodyStrong`, `label`, and `caption` |
| Spacing (`DsSpacing`) | `xxs`, `xs`, `sm`, `md`, `lg`, `xl`, and `xxl` |
| Radius (`DsRadius`) | `sm`, `md`, `lg`, and `pill` |
| Border widths (`DsBorderWidths`) | `thin` and `thick` |
| Opacities (`DsOpacities`) | `hovered`, `focused`, and `pressed` |
| Icon sizes (`DsIconSizes`) | `sm`, `md`, and `lg` |

### Semantic tokens

Semantic tokens name a purpose, not a value.

- **Colors.** There are 20 roles (`DsColorRole`), such as `background`, `surface`, `textPrimary`, `actionPrimary`, `focus`, and a background and foreground for each status: info, success, warning, and error. Each role takes its color from a scale, for each mode. For example, `actionPrimary` is `brand.600` in light mode and `brand.300` in dark mode. Changing a brand's scale therefore restyles every component that uses the role.
- **Typography.** The type roles resolve to `TextStyle`s with the brand's font family.
- **Dimensions.** Spacing, radius, border widths, opacities, and icon sizes are read straight from the nearest brand.

### Reading tokens

```dart
Padding(
  padding: context.dsSpacing.all(DsSpacingStep.md),
  child: Column(
    children: [
      Text('Balance', style: context.dsTypography.title),
      const DsGap(DsSpacingStep.sm),
      ColoredBox(color: context.dsColors.surface, child: content),
    ],
  ),
);
```

`DsGap(DsSpacingStep.<step>)` puts one spacing step of the nearest brand between children, so even gaps follow the brand. With no theme above, the getters fall back to the white label and print one debug warning.

## Multi-branding

A brand is data, not code.

- **The white label is built in.** `DsBrand.whiteLabel` is the default brand, and the fallback whenever nothing else is placed.
- **Brands come from brand files in a standard format.** A brand file is a JSON file in the [W3C Design Tokens (DTCG)](https://www.designtokens.org/) format, version 2025.10. It's an open standard, not a format invented here. Figma exports it from its Variables, Tokens Studio exports it with its DTCG setting, and many other design and token tools read and write it. A designer exports the brand from their usual tool and drops the file in, with no conversion step. Brand-schema version 1 requires 59 token paths. [doc/brand-files.md](doc/brand-files.md) is the guide for designers: the format, the required tokens, the export settings that work, and how to preview a brand.
- **Parsing never throws.** `DsW3cBrandParser().parseJson` returns a `DsBrandParseSuccess` with the brand, or a `DsBrandParseFailure` that lists every problem, each with its token path and type.
- **Other formats plug in.** `DsW3cBrandParser` extends `DsBrandParser`, the contract every brand parser follows. To read another format, extend `DsBrandParser` and implement `parseMap`; the shared `parseJson` decodes the text and rejects a file that isn't a JSON object.
- **The app's root brands the whole app**, and can switch brands at runtime. The switch is instant, with no animated blend between brands, and keeps every screen's state.

```dart
final brand = switch (const DsW3cBrandParser().parseJson(brandJson)) {
  DsBrandParseSuccess(:final brand) => brand,
  DsBrandParseFailure() => DsBrand.whiteLabel,
};

MaterialApp(
  theme: DsTheme.light(brand: brand),
  darkTheme: DsTheme.dark(brand: brand),
  themeAnimationStyle: AnimationStyle.noAnimation,
  home: const HomeScreen(),
);
```

## Rebranding one screen

An app can give one screen, or a group of screens, its own brand, such as a co-branded partner section. It wraps them in `DsBrandScope`:

```dart
final class PartnerOffersPage extends StatelessWidget {
  const PartnerOffersPage({super.key, required this.partnerBrand});

  final DsBrand partnerBrand;

  @override
  Widget build(BuildContext context) {
    return DsBrandScope(
      brand: partnerBrand,
      child: const PartnerOffersScreen(),
    );
  }
}
```

- **The nearest brand wins.** A scope inside another scope replaces it for its subtree, at any depth.
- **Dialogs, bottom sheets, and menus** opened from inside the scope keep its brand.
- **Light and dark mode come from the app.** The scope follows the app's mode when it changes.
- **The app can change its top-level brand** without touching the scoped screen.
- **No component takes a brand parameter.** A test fails any component constructor that would accept a brand or a token.

## Guardrails

### Contrast gate

`DsContrastGate.check(brand)` returns a `DsContrastReport` that lists every semantic color pair below its required contrast, in light and dark mode:

- **4.5:1** for text: the text roles on the backgrounds and surfaces, text on the primary action, each status foreground on its background, and the error foreground on the backgrounds and surfaces, where text fields show errors.
- **3:1** for the `focus` indicator, on the background and surface.

The repository's tests run the gate on every file in `widgetbook/brands/`. In debug builds, placing a failing brand prints one warning that names the failing pairs. The parser still accepts such a brand, so a designer can see it, but the tests won't.

### Token lint

`lints/` holds `design_system_lints`, an analyzer plugin with four rules:

| Rule | Where it applies | What it reports |
|------|------------------|-----------------|
| `ds_avoid_literal_color` | All `lib/` code | `Color(...)` literals, `Colors.*`, and `CupertinoColors.*` (`Colors.transparent` is allowed) |
| `ds_avoid_literal_spacing` | All `lib/` code | Number literals in `EdgeInsets`, `SizedBox` sizes, `Row`/`Column`/`Wrap` spacing, and corner radii |
| `ds_avoid_literal_component_value` | Components only | Literal icon sizes, border widths, and opacities |
| `ds_avoid_primitive_color` | Components only | Reads of the brand's primitive color scales |

Each report names its replacement, such as `context.dsColors.<role>` or `DsGap(DsSpacingStep.<step>)`. The package must report 0 issues. Run `dart analyze`: `flutter analyze` doesn't run analyzer plugins, so it never shows these reports.

Other projects opt in from their `analysis_options.yaml`. The plugin is a dev-only tool, so it adds nothing to the app's dependencies.

```yaml
plugins:
  design_system_lints:
    git:
      url: https://github.com/EugenioTesio/modular-flutter-app-design-system.git
      path: lints
      ref: v0.3.0
```

A local checkout works too, with `path:` pointing at its `lints/` folder.

## Auditing tools

### Developer guidelines overlay

`DsGuidelines` outlines every design system component in the color of its atomic level: pink for atoms, blue for molecules, orange for organisms, and green for templates. It also tints each `DsGap` purple. At a glance, a reviewer sees what is a component, at which level, and which spacing comes from tokens.

- **Turning it on:**
  - wrap part of the app in `DsGuidelines(enabled: true, child: …)`;
  - build with `--dart-define=DS_GUIDELINES=true`; or
  - use the Guidelines toggle in the Widgetbook.
- **It never changes the layout.** Outlines are painted over the components, so nothing moves or resizes.
- **It never reaches end users.** Release builds ignore the widget and the build switch.

### QA identifiers

Every component takes an optional `qaIdentifier`. It reaches UI automation only in builds made with `--dart-define=DS_QA_IDENTIFIERS=true`. Other builds keep exactly the same semantics tree as without it. An identifier must never hold personal data.

```dart
DsButton(label: 'Sign in', onPressed: submit, qaIdentifier: 'login-submit');
```

In a QA build, `find.bySemanticsIdentifier('login-submit')` finds the button, and the button keeps its "Sign in" label.

## Widgetbook

`widgetbook/` is an internal Flutter app, separate from the package. It shows every component in every brand file, mode, and viewport.

```bash
dart run melos run widgetbook:web    # in Chrome
cd widgetbook && flutter run -d macos  # as a macOS app
```

The web script keeps the terminal attached, so `r` hot-reloads and `q` quits.

- **Catalog.** Folders follow the atomic levels, and each component is listed as `Name · status`. Each variant and state is a use case, with knobs for its parameters.
- **Addons:**
  - Viewport switches between a phone and a tablet.
  - Theme switches between light and dark.
  - Brand switches between every brand file.
  - Guidelines toggles the overlay.
- **Brand files.** At startup, it reads every JSON file in `widgetbook/brands/`. A "Brand files" category previews the tokens of each valid brand, and shows the problem report of each invalid one.
- **The designer's loop.** Drop a new brand file into `widgetbook/brands/` and restart. The brand appears in the switcher with no code change. The same folder is where the tests read the reference brands.

A test (`widgetbook/test/`) checks that every component in the catalog has at least one use case.

## Testing

### One command

The repository is a [Melos](https://pub.dev/packages/melos) workspace, and Melos is a dev dependency. Before you finish a change, run the whole check:

```bash
dart run melos check
```

With Melos activated globally (`dart pub global activate melos`), `melos check` does the same. It first runs `melos bootstrap`, then five steps, and stops at the first one that fails, naming it:

1. `analyze:root`: `dart analyze` at the root, with the token lint;
2. `melos analyze --fatal-infos`, for `widgetbook/` and `lints/`. It skips the root package, because the built-in command doesn't run the token lint;
3. `melos test`: every package's tests, with `flutter test` for the root and the Widgetbook, and `dart test` for `lints/`;
4. `test:qa`: the `qa` tests, with the QA switch on. The built-in test command can't pass `--tags` or `--dart-define`;
5. `doc:check`: `dart doc --dry-run`, which must report 0 warnings.

Each step also runs on its own, such as `dart run melos test` or `dart run melos run test:qa`. The scripts are defined under `melos:` in the root `pubspec.yaml`.

### Golden tests

Each component's states are compared with golden images in `test/components/goldens/`. There is one image per component × state × brand (white label and Forest) × mode, drawn at a pixel ratio of 2.0 and cropped tightly around the component.

- **A 5% tolerance.** A comparison passes when at most 5% of the pixels differ, so images generated on macOS also pass on Linux, where text is drawn slightly differently. The threshold is defined once, and is never raised to make a test pass.
- **Real changes still fail.** A sensitivity test changes Forest's primary-action color, and checks that every image on the primary-color list fails by more than 5%.
- **Failures show the difference.** A failing comparison writes difference images to a git-ignored `failures/` folder.
- **Readable text.** Fonts are committed under `test/fonts/`, so images don't depend on the machine.

```bash
flutter test --tags golden                   # only the goldens
flutter test --update-goldens --tags golden  # after an intentional visual change, then review the diff
```

The goldens, the accessibility harness, and the guidelines tests all read the same list of component states, `DsComponentCases` in `test/support/`. So a new state is drawn, checked for accessibility, and outlined in one place.

### Test tags

The repository uses two test tags, and there is no `dart_test.yaml`. The tags are listed here instead:

| Tag | Tests | How to run them |
|-----|-------|-----------------|
| `golden` | Golden image comparisons, through `DsGoldenMatrix.describeGoldens` | `flutter test --tags golden` |
| `qa` | QA identifier checks, which skip themselves unless the QA switch is on | `flutter test --dart-define=DS_QA_IDENTIFIERS=true --tags qa` |

In `melos check`, only the `test:qa` step passes a tag. The golden images run with the rest of the tests in `melos test`. Because the tags aren't declared in a `dart_test.yaml`, a run that loads tagged tests prints "Warning: A tag was used that wasn't specified in dart_test.yaml.", followed by the tests that use it. That's expected and harmless. A misspelled tag gives no error, though: the test just drops out of `--tags` runs, so copy the tag from this table. Add a row here when you add a tag.

## Building components with an agent

In Claude Code, the `ds-component-builder` agent ([.claude/agents/ds-component-builder.md](.claude/agents/ds-component-builder.md)) builds a new component, or reviews an existing one, against [doc/component-checklist.md](doc/component-checklist.md). Human reviewers use the same checklist. Its items C1–C13 cover:

- the file, the export, and the catalog entry;
- tokens only, with no brand parameter;
- the `qaIdentifier`, the guidelines frame, and the documentation;
- behavior tests, accessibility cases, and golden images for every state;
- the Widgetbook use cases and the changelog entry;
- no `Widget`-returning methods.

```text
Use ds-component-builder to create DsBadge, an atom that shows a short label in info, success, warning, or error tones.
```

- **It finishes with proof.** It runs `dart run melos check`, and reports each checklist item as pass or fail, with the file and line.
- **It refuses shortcuts.** It declines a brand parameter, literal values, primitive colors in a component, and new tokens or roles added silently, and it proposes the compliant alternative instead.
- **It reviews.** "Review DsCard" returns the checklist for an existing component, without changing files unless asked.
- **A hook asks for its review.** Whenever Claude edits or writes a file in `lib/src/components/`, a hook in [.claude/settings.json](.claude/settings.json) reminds it to have the agent review and fix that component once its edits are done. The hook skips the agent's own edits. It works in sessions started in this repository, and a parent repository that includes this one as a git submodule can forward it. It needs `jq`.

## Versions and lifecycle

**Versions.** Releases follow semantic versioning and are tagged `vX.Y.Z`. Before 1.0, a minor release (`0.2.0` → `0.3.0`) may break the API, and a patch release (`0.2.0` → `0.2.1`) never does. From 1.0, only a major release breaks. Every release has a [CHANGELOG.md](CHANGELOG.md) entry with Added, Changed, Deprecated, Removed, and Fixed, and a **Migration** section with before and after code whenever something breaks.

**Component statuses.** Every component declares its status in `info.status` and on a `**Status**:` line of its documentation, and the Widgetbook shows it next to the name.

| Status | What it means for you |
|--------|-----------------------|
| `experimental` | New. It may change or be removed in any minor release, and the change is listed in the changelog. New components start here. |
| `stable` | Settled. It changes only as semantic versioning allows. |
| `deprecated` | On its way out. Its documentation names the replacement and the release that removes it. |

**Deprecations.** A deprecated element carries `@Deprecated('Use <replacement>. Removed in <version>.')`, so your code shows a warning where it uses it. It stays for at least one minor release before it is removed, and the changelog's Migration section shows how to move off it. For example, `DsBrand.standard` was deprecated in 0.2.0 in favor of `DsBrand.whiteLabel`, and 0.3.0 removed it.

**Brand-schema versions.** Every brand file declares a `schemaVersion`. `DsW3cBrandParser.supportedSchemaVersions` lists the versions a release reads, and its changelog entry repeats them. Adding, renaming, or removing a required token bumps the schema version, and the changelog lists the token paths that changed. A file with an unsupported version is rejected with a message that names the supported ones. `0.3.0` reads version 1.

## Developing

To work on the package itself:

```bash
dart run melos bootstrap
dart analyze
flutter test
```

The root package, `widgetbook/`, and `lints/` form one pub workspace, so `melos bootstrap` resolves all three at once into one `pubspec.lock`. The lint plugin pins `analyzer` 13.3.0, the newest one whose `test` runner resolves alongside the Flutter SDK's `flutter_test`.

| Folder | What it holds |
|--------|---------------|
| `lib/` | The package: brands, the brand-file parser, tokens, themes, components, the contrast gate, and the guidelines overlay |
| `widgetbook/` | The internal Widgetbook app, and `brands/`, the only brands folder |
| `lints/` | `design_system_lints`, the analyzer plugin |
| `test/` | Behavior, accessibility, golden, QA, guidelines, and architecture tests |
| `doc/` | The brand-file guide, the component checklist, and images |
| `.claude/` | The component agent and its review hook |

To try an unreleased change in an app, add a git-ignored `pubspec_overrides.yaml` to the app that points `design_system` to a local checkout of this repository:

```yaml
dependency_overrides:
  design_system:
    path: ../design-system
```

## Conventions

[CLAUDE.md](CLAUDE.md) holds the conventions every contributor and AI assistant follows: public API documentation, naming, tests written in Gherkin notation, and the Design System's rules for tokens, lifecycle, and the changelog. [doc/component-checklist.md](doc/component-checklist.md) lists what every component ships with, and what checks each item.
