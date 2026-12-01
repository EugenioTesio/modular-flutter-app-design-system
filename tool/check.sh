#!/usr/bin/env bash
# Verifies the whole repository: analysis, tests, and API documentation.
#
# Runs the eight steps of the component-agent contract in order, stops at the
# first one that fails, and names it. Run it from anywhere:
#
#   tool/check.sh
#
# Every step must pass before a change is finished. The golden images are
# compared with the 5% tolerance; regenerate them on purpose with
# `flutter test --update-goldens --tags golden`, never from this script.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly ROOT
readonly TOTAL=8
cd "$ROOT"

# Runs a command inside a folder of the repository.
in_dir() {
  local dir=$1
  shift
  (cd "$ROOT/$dir" && "$@")
}

# Runs `dart doc --dry-run`, which exits 0 even with warnings, and fails
# unless it reports 0 warnings and 0 errors.
doc_dry_run() {
  local output
  if ! output=$(dart doc --dry-run 2>&1); then
    printf '%s\n' "$output"
    return 1
  fi
  printf '%s\n' "$output" | tail -n 1
  grep -q '^Found 0 warnings and 0 errors\.$' <<<"$output"
}

# Runs one numbered step, and exits naming the step when it fails.
run_step() {
  local number=$1 description=$2
  shift 2
  local started=$SECONDS
  printf '\n==> [%s/%s] %s\n' "$number" "$TOTAL" "$description"
  if ! "$@"; then
    printf '\ncheck.sh: step %s/%s failed: %s\n' "$number" "$TOTAL" "$description" >&2
    exit 1
  fi
  printf '    passed in %ss\n' "$((SECONDS - started))"
}

# Dependencies first, so `dart analyze` and `dart test` see current packages.
printf '==> Resolving dependencies (root, widgetbook/, lints/)\n'
flutter pub get >/dev/null
in_dir widgetbook flutter pub get >/dev/null
in_dir lints dart pub get >/dev/null

run_step 1 "dart analyze at the root, with the token lint plugin" \
  dart analyze --fatal-infos
run_step 2 "flutter analyze in widgetbook/" \
  in_dir widgetbook flutter analyze --fatal-infos
run_step 3 "dart analyze in lints/" \
  in_dir lints dart analyze --fatal-infos
run_step 4 "flutter test at the root, with goldens and the accessibility harness" \
  flutter test
run_step 5 "flutter test --tags qa with DS_QA_IDENTIFIERS=true" \
  flutter test --dart-define=DS_QA_IDENTIFIERS=true --tags qa
run_step 6 "dart test in lints/" \
  in_dir lints dart test
run_step 7 "flutter test in widgetbook/, with the catalog coverage check" \
  in_dir widgetbook flutter test
run_step 8 "dart doc --dry-run at the root, with 0 warnings" \
  doc_dry_run

printf '\ncheck.sh: all %s steps passed in %ss\n' "$TOTAL" "$SECONDS"
