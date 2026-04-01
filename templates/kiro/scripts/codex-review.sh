#!/usr/bin/env bash
set -euo pipefail

if ! command -v codex >/dev/null 2>&1; then
  echo "codex CLI not found in PATH."
  exit 127
fi

if ! git rev-parse --show-toplevel >/dev/null 2>&1; then
  echo "Not inside a git repository. Codex review was skipped."
  exit 0
fi

if git diff --quiet --no-ext-diff && git diff --cached --quiet --no-ext-diff && [ -z "$(git ls-files --others --exclude-standard)" ]; then
  echo "No uncommitted changes to review."
  exit 0
fi

exec codex review --uncommitted -c analytics.enabled=false
