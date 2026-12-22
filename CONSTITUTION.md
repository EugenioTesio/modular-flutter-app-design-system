# Design System Constitution

The rules that every change to `design_system`, its Widgetbook, and its lint rules has to follow. MUST and MUST NOT mark rules with no exception other than the ones written here.

## Core Principles

### I. Independent of Any App

- The package's only runtime dependency MUST be the Flutter SDK. The Widgetbook, the lint rules, the test font, and test tools never become runtime dependencies.
- Code and documents MUST NOT name an app, package, or architecture that uses the design system. Write "the app", "a screen", or "app developers".
- The package MUST NOT read files, assets, or the network. The app gives it a brand file's contents.
- The package bundles no fonts. A font the app doesn't provide falls back to the platform's.

**Checked by**: `test/architecture/package_rules_test.dart`.

**Rationale**: a design system that knows its consumer can't serve the next one.

### II. The Brand Comes From the Tree

- A component MUST read every token from the nearest brand above it, through `context.ds*`.
- A constructor MUST NOT take a brand or a set of tokens.
- With no brand above it, a component uses the built-in white label, and debug builds warn once.
- A brand switch, and a switch between light and dark mode, MUST be instant and keep the screen's state.
- Light or dark mode comes from the app, never from the brand.

```mermaid
flowchart TD
    app["App<br/>brand A"] --> screen1["Screen"]
    app --> area["Brand area<br/>brand B"]
    screen1 --> b1["DsButton<br/>draws with A"]
    area --> screen2["Screen"]
    screen2 --> b2["DsButton<br/>draws with B"]
    screen2 -->|"opens"| dialog["Dialog<br/>draws with B"]
    none["No brand above"] --> b3["DsButton<br/>draws with the white label"]
```

**Checked by**: `test/architecture/component_constructor_test.dart`.

### III. Primitives From the Brand, Meaning From the System

- A brand file supplies primitive tokens only. The design system owns the one mapping from primitives to semantic roles, and a brand MUST NOT override a role.
- Components use semantic colors and text styles only. They MUST NOT read a primitive color, or write a literal color, size, spacing, radius, border width, or opacity. The minimum tap target, `kMinInteractiveDimension`, is the one exception.
- A brand is drawn exactly as its file says. The contrast gate reports a problem and MUST NOT correct it.
- A new primitive token is a brand-schema change, and a new semantic role changes the mapping and the contrast pairs. Both MUST be reviewed before they are added.

```mermaid
flowchart LR
    file["Brand file<br/>W3C Design Tokens"] -->|"DsW3cBrandParser"| result{"Valid?"}
    result -->|"no"| report["Every problem,<br/>with its token path"]
    result -->|"yes"| brand["DsBrand<br/>primitive tokens"]
    white["White label<br/>in code"] --> brand
    brand --> mapping["Semantic mapping<br/>light and dark"]
    mapping --> roles["Semantic roles<br/>context.ds*"]
    roles --> component["Component"]
```

**Checked by**: the `design_system_lints` rules, through `dart analyze`.

### IV. Accessible in Every Brand and Mode

- Each component MUST meet these rules in each brand of the repository, in light and dark mode:
  - tap targets of at least 48 × 48;
  - contrast of at least 4.5:1 for body text, and 3:1 for large text and interface elements;
  - a label on every interactive element;
  - nothing cut off at 200% text size.
- Every brand in the repository MUST pass the contrast gate.
- QA identifiers MUST NOT change what a screen reader announces.

**Checked by**: the accessibility harness and the contrast tests.

### V. Visual Changes Are Seen and Approved

- Each component MUST have a committed golden image for every state, brand, and mode. Each image shows one component in one state.
- A comparison passes when at most 5% of the pixels differ. The tolerance is set in one place, and MUST NOT be raised to make a test pass.
- Thin details that 5% could hide, such as a focus border or a text color, MUST have a behavior test.
- Regenerated images MUST be opened and reviewed before they are committed. Images of a failed comparison are never committed.
- Every variant and state has a Widgetbook use case.

### VI. Bad Input Is a Report, Not a Crash

- Parsing MUST NOT throw. It returns a brand, or one report that lists every problem with its location.
- Tokens the design system doesn't use are ignored.
- The white-label file and the white label in code MUST stay equal.

### VII. Every Component Has a Lifecycle

```mermaid
stateDiagram-v2
    [*] --> Experimental: added
    Experimental --> Stable: API settled
    Experimental --> Deprecated: replaced
    Stable --> Deprecated: replaced
    Deprecated --> [*]: removed after at least one minor release
```

- A new component starts experimental, and its documentation, its `info`, and its Widgetbook use case MUST show the same status.
- A deprecation names the replacement and the version that removes it.
- A component is done when it meets every item of [doc/component-checklist.md](doc/component-checklist.md). That file is the only copy of the checklist.

**Checked by**: `test/architecture/lifecycle_test.dart` and the component catalog tests.

## Constraints

- The root package, `widgetbook/`, and `lints/` form one pub workspace. Nothing depends on the Widgetbook.
- `lib/src/brand/` holds primitives, and `lib/src/tokens/` holds the semantic layer. A parser for one file format lives in its own subfolder, and the parser contract MUST NOT import it.
- A subwidget is a private `StatelessWidget`. Methods and getters that return a `Widget` are not allowed.
- The guidelines overlay MUST NOT change layout, and release builds never show it.
- Mutable static state is limited to the debug-only "warn once" record, which release builds don't use.

## Quality Gates

`dart run melos check` is the one command that verifies the repository, and each of its steps MUST pass:

```mermaid
flowchart LR
    boot["bootstrap"] --> root["analyze the root,<br/>with the token lints"]
    root --> rest["analyze the<br/>other packages"]
    rest --> test["test, golden<br/>images included"]
    test --> qa["test with the<br/>QA switch on"]
    qa --> doc["dart doc,<br/>0 warnings"]
```

At the root, use `dart analyze`. `flutter analyze` doesn't run the token lints.

## Development Workflow

- Component work goes to the `ds-component-builder` agent, which builds and reviews against the checklist. It declines a shortcut that breaks these principles, and proposes the compliant way.
- Tests use Gherkin notation, and public API documentation follows the house style in `CLAUDE.md`.
- Every change has a CHANGELOG entry under `## [Unreleased]`, and a breaking one has a **Migration** note with code from before and after.
- Releases follow semantic versioning, as git tags `vX.Y.Z`. Each one states the brand-schema versions it accepts.

## Governance

- This constitution supersedes the repository's other practices. `CLAUDE.md`, the checklist, and the README explain how to follow it, and MUST be corrected when they disagree with it.
- A repository that includes this one can add rules for its own work. It can't relax these.
- An amendment is a pull request that says what changes, why, and which components it affects. The maintainer approves it by merging.
- The version is semantic: MAJOR when a principle is removed or redefined, MINOR when one is added or expanded, and PATCH for wording.
- A review MUST reject a change that breaks a rule, unless the rule is amended first.

**Version**: 1.0.0 | **Ratified**: 2026-12-22 | **Last Amended**: 2026-12-22
