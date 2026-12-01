#!/usr/bin/env bash
# PostToolUse hook for Edit, Write, and MultiEdit.
#
# When a file in lib/src/components/ changes, it tells Claude to have the
# ds-component-builder agent review that component against
# doc/component-checklist.md and fix what it finds.
#
# - Edits made by ds-component-builder itself are skipped, so a review that
#   fixes the component doesn't ask for another review.
# - Inside any other subagent, which can't start an agent, it asks the
#   subagent to report that the component needs a review.
# - Any other file, or input it can't read, produces no output.
set -euo pipefail

command -v jq >/dev/null 2>&1 || exit 0

input=$(cat)
file=$(jq -r '.tool_input.file_path // empty' <<<"$input" 2>/dev/null) || exit 0
agent_id=$(jq -r '.agent_id // empty' <<<"$input" 2>/dev/null) || exit 0
agent_type=$(jq -r '.agent_type // empty' <<<"$input" 2>/dev/null) || exit 0

[[ "$agent_type" == "ds-component-builder" ]] && exit 0

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
components="$repo/lib/src/components/"
case "$file" in
  "$components"*.dart) ;;
  *) exit 0 ;;
esac

relative=${file#"$repo"/}
name=$(basename "$file" .dart | awk -F_ '{ for (i = 1; i <= NF; i++) printf "%s%s", toupper(substr($i, 1, 1)), substr($i, 2) }')

if [[ -n "$agent_id" ]]; then
  context="$relative belongs to $name, which now needs a review by the ds-component-builder agent. You can't start that agent from here, so end your report by saying that $name changed and needs that review."
else
  context="$relative belongs to $name. When you have finished changing $name in this task, delegate a review to the ds-component-builder agent (Agent tool, subagent_type \"ds-component-builder\") with the prompt \"Review $name against doc/component-checklist.md and fix what you find.\" Run it once per component, after your last edit to it, not after every edit. Leave the fixes to the agent: its own edits don't trigger this reminder. Then report its C1-C13 table and check results to the user."
fi

jq -n --arg context "$context" \
  '{hookSpecificOutput: {hookEventName: "PostToolUse", additionalContext: $context}}'
