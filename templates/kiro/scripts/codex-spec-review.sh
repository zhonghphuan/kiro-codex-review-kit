#!/usr/bin/env bash
set -euo pipefail

if ! command -v codex >/dev/null 2>&1; then
  echo "codex CLI not found in PATH."
  exit 127
fi

if ! git rev-parse --show-toplevel >/dev/null 2>&1; then
  echo "Not inside a git repository. Codex spec review was skipped."
  exit 0
fi

repo_root="$(git rev-parse --show-toplevel)"
cd "$repo_root"

resolve_spec_path() {
  local candidate="$1"

  if [ -n "$candidate" ] && [ -f "$candidate" ]; then
    printf '%s\n' "$candidate"
    return 0
  fi

  if [ -n "$candidate" ] && [ -f "$repo_root/$candidate" ]; then
    printf '%s\n' "$candidate"
    return 0
  fi

  return 1
}

find_default_spec() {
  local candidates
  candidates="$(rg --files . | rg '(^|/)(requirements|spec|prd|design|architecture|proposal)([-_][^/]+)?\.md$' || true)"

  if [ -z "$candidates" ]; then
    return 1
  fi

  if [ "$(printf '%s\n' "$candidates" | wc -l | tr -d ' ')" -eq 1 ]; then
    printf '%s\n' "$candidates"
    return 0
  fi

  printf 'Multiple spec-like files found. Pass one explicitly.\n%s\n' "$candidates" >&2
  return 2
}

spec_path="${1:-}"

if [ -n "$spec_path" ]; then
  if ! spec_path="$(resolve_spec_path "$spec_path")"; then
    echo "Spec file not found: $spec_path"
    exit 1
  fi
else
  if ! spec_path="$(find_default_spec)"; then
    echo "Could not infer a spec file. Pass a path, for example: bash ~/.kiro/scripts/codex-spec-review.sh requirements.md"
    exit 1
  fi
fi

prompt="Review the spec file \`$spec_path\` as a product and engineering specification.

Focus on:
- missing requirements or acceptance criteria
- ambiguous or conflicting statements
- edge cases, failure modes, and trust boundaries
- API, schema, data model, migration, and compatibility gaps
- rollout, rollback, observability, and testing gaps

Output:
1. Findings first, ordered by severity
2. Open questions / assumptions
3. Short verdict

If there are no actionable findings, say exactly: No actionable findings."

exec codex exec -C "$repo_root" -c analytics.enabled=false "$prompt"
