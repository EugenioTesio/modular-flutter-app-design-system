# Component checklist

Every new component has to meet each item below before it is merged, and a review of an existing component reports the same items. The `ds-component-builder` agent and human reviewers both use this file, so it's the only copy of the checklist.

`<Name>` is the class name, such as `DsBadge`. `<name>` is its snake-case form, such as `ds_badge`, and `<level>` is the folder of its atomic level: `atoms`, `molecules`, `organisms`, or `templates`. "Checked by" names what fails when the item is missed. `tool/check.sh` runs every check except review.

## Items

| # | Item | Checked by |
|---|------|-----------|
| C1 | The class is in `lib/src/components/<level>/<name>.dart`, is `final`, and is exported from `lib/design_system.dart` | `test/architecture/component_catalog_test.dart` |
| C2 | `static const DsComponentInfo info` with `status: DsComponentStatus.experimental` and `since:` the next minor version after `version:` in `pubspec.yaml`. The component is added to `DsComponentCatalog.all`, after the last component of its level | `test/architecture/component_catalog_test.dart` |
| C3 | Reads every token from `context.ds*`, and colors only through semantic roles (`context.dsColors.<role>`) | `dart analyze` with `design_system_lints` (0 reports) |
| C4 | No brand or token constructor parameters | `test/architecture/component_constructor_test.dart` (it scans the fields' types) |
| C5 | `String? qaIdentifier`, applied through `DsQaSemantics` on the component's own semantics node: the default constructor, `.merged`, or `.group`, or `DsQaSemantics.identifierOf` on the component's own `Semantics`. `DsQaCases.all` has a case for each state with a different semantics shape | `test/qa/` (the `qa`-tagged run included) and `test/architecture/component_coverage_test.dart` |
| C6 | Output wrapped in `DsGuidelinesFrame(level: <Name>.info.level)` | `test/guidelines/ds_guidelines_test.dart` |
| C7 | House-style documentation: role summary, "Use this…", "This is **not**…", "Built-in:", rules, "Usage from a micro app:", a `**Status**: experimental.` line, and constructor `Parameters:` lists | `dart doc --dry-run`, `public_member_api_docs`, `comment_references`, and `test/architecture/lifecycle_test.dart` (the status line) |
| C8 | Behavior tests in `test/components/<name>_test.dart`, in Gherkin (`// Feature:`, `group('Given …')`, `test('When …, Then …')`, and `// Given` / `// When` / `// Then`) | review and agent self-check; `test/architecture/component_coverage_test.dart` checks that the file exists |
| C9 | Accessibility harness cases for every state: `DsComponentCases.<camelName>` in `test/support/ds_component_cases.dart`, listed in `DsComponentCases.all` in catalog order, and run by `DsA11yHarness.describeRules` in the behavior test. The harness runs them over every brand and mode | `flutter test` and `test/architecture/component_coverage_test.dart` |
| C10 | Golden images for every state × brand × mode: `test/components/<name>_golden_test.dart` calls `DsGoldenMatrix.describeGoldens`, and the reviewed images are in `test/components/goldens/<name>/` | `flutter test --tags golden` (a missing image fails) and `test/architecture/component_coverage_test.dart` |
| C11 | A Widgetbook component with a use case for every variant and state, and knobs for every parameter except callbacks and `qaIdentifier` (the Widgetbook is built without the QA switch, so that knob would change nothing) | `widgetbook/test/catalog_coverage_test.dart` (at least one use case); review (one per variant and state) |
| C12 | A CHANGELOG entry under `## [Unreleased]` → `### Added` | review and agent self-check |
| C13 | No `Widget`-returning methods or getters: subwidgets are private `StatelessWidget` classes | `test/architecture/widget_composition_test.dart` |

## Where each part goes

- **Component** (C1–C7, C13): copy the shape of an existing component of the same level. `DsLoadingIndicator` is a small atom, and `DsInlineMessage` is a molecule with tones.
  - Nothing literal: sizes, spacing, radii, border widths, and opacities come from `context.dsSpacing`, `dsRadius`, `dsBorderWidths`, `dsOpacities`, and `dsIconSizes`; text styles from `context.dsTypography`; colors from `context.dsColors`. Tap targets are at least `kMinInteractiveDimension`.
  - The `qaIdentifier` parameter comes last and uses the same documentation as the other components: "Optional identifier that UI automation finds the <thing> by…".
- **Export** (C1): add `export 'src/components/<level>/<name>.dart';` to `lib/design_system.dart`, in path order.
- **Catalog** (C2): add `<Name>.info` to `DsComponentCatalog.all` in `lib/src/catalog/ds_component_catalog.dart`.
- **Behavior test** (C8, C9): `test/components/<name>_test.dart`. It starts with `DsA11yHarness.describeRules(DsComponentCases.<camelName>.states)`, then tests what the component does in each state.
- **Shared cases** (C9, C10): one builder per state in `DsComponentCases`, with a `goldenSurfaceSize` that fits the largest state. The guidelines test and the golden matrix read the same list.
- **QA cases** (C5): `DsQaCase` entries in `test/support/ds_qa_cases.dart`. Set `ownLabel` to the label of the node that holds the identifier, or leave it null when the component forms no node of its own and uses `DsQaSemantics.group`.
- **Golden test** (C10): `test/components/<name>_golden_test.dart`, written like `ds_loading_indicator_golden_test.dart`. Generate the images with `flutter test --update-goldens --tags golden test/components/<name>_golden_test.dart`, then open and check them before committing.
- **Widgetbook** (C11): a getter on `AtomUseCases`, `MoleculeUseCases`, or `TemplateUseCases` in `widgetbook/lib/use_cases/<level>_use_cases.dart` (an organism adds `organism_use_cases.dart` with `OrganismUseCases`), registered in `ComponentUseCases.all` under the class name. Each use case is a private `StatelessWidget` that reads its knobs.
- **Changelog** (C12): one bullet under `## [Unreleased]` → `### Added`, such as "`DsBadge`, an experimental atom that shows a short label in a tone."

## Reporting

A build or a review ends with a table that has one row per item:

```text
| #   | Result | Evidence                                        |
|-----|--------|-------------------------------------------------|
| C1  | pass   | lib/src/components/atoms/ds_badge.dart:24       |
| C9  | fail   | test/support/ds_component_cases.dart: no badge  |
```

- A failing row names the file and line of the problem.
- The report ends with the result of each `tool/check.sh` step and any open questions.
- A review changes no files unless it's asked to fix what it found.
