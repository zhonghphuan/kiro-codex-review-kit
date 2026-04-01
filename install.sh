#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
TEMPLATE_DIR="$ROOT_DIR/templates/kiro"
KIRO_HOME="${KIRO_HOME:-$HOME/.kiro}"

backup_file() {
  local target="$1"
  if [ -f "$target" ]; then
    local backup="${target}.bak.$(date +%Y%m%d%H%M%S)"
    cp "$target" "$backup"
    printf 'Backed up %s -> %s\n' "$target" "$backup"
  fi
}

install_file() {
  local source="$1"
  local target="$2"
  mkdir -p "$(dirname "$target")"
  backup_file "$target"
  cp "$source" "$target"
  printf 'Installed %s\n' "$target"
}

merge_mcp() {
  local snippet="$1"
  local target="$2"

  mkdir -p "$(dirname "$target")"

  if ! command -v jq >/dev/null 2>&1; then
    cp "$snippet" "${target%.json}.codex.example.json"
    printf 'jq not found. Wrote manual merge example to %s\n' "${target%.json}.codex.example.json"
    return 0
  fi

  local tmp
  tmp="$(mktemp)"

  if [ -f "$target" ]; then
    backup_file "$target"
    jq -s '
      .[0] * {
        "mcpServers": ((.[0].mcpServers // {}) + (.[1].mcpServers // {}))
      }
    ' "$target" "$snippet" >"$tmp"
  else
    cp "$snippet" "$tmp"
  fi

  mv "$tmp" "$target"
  printf 'Merged Codex MCP server into %s\n' "$target"
}

main() {
  mkdir -p "$KIRO_HOME/agents" "$KIRO_HOME/hooks" "$KIRO_HOME/scripts" "$KIRO_HOME/settings"

  install_file "$TEMPLATE_DIR/agents/codex-reviewer.json" "$KIRO_HOME/agents/codex-reviewer.json"
  install_file "$TEMPLATE_DIR/agents/codex-reviewer.md" "$KIRO_HOME/agents/codex-reviewer.md"
  install_file "$TEMPLATE_DIR/agents/codex-spec-reviewer.json" "$KIRO_HOME/agents/codex-spec-reviewer.json"
  install_file "$TEMPLATE_DIR/agents/codex-spec-reviewer.md" "$KIRO_HOME/agents/codex-spec-reviewer.md"
  install_file "$TEMPLATE_DIR/agents/opus-codex-pair.json" "$KIRO_HOME/agents/opus-codex-pair.json"
  install_file "$TEMPLATE_DIR/agents/opus-codex-pair.md" "$KIRO_HOME/agents/opus-codex-pair.md"

  install_file "$TEMPLATE_DIR/hooks/codex-review-on-agent-stop.kiro.hook" "$KIRO_HOME/hooks/codex-review-on-agent-stop.kiro.hook"

  install_file "$TEMPLATE_DIR/scripts/codex-review.sh" "$KIRO_HOME/scripts/codex-review.sh"
  install_file "$TEMPLATE_DIR/scripts/codex-spec-review.sh" "$KIRO_HOME/scripts/codex-spec-review.sh"
  chmod +x "$KIRO_HOME/scripts/codex-review.sh" "$KIRO_HOME/scripts/codex-spec-review.sh"

  merge_mcp "$TEMPLATE_DIR/settings/codex.mcp.json" "$KIRO_HOME/settings/mcp.json"

  printf '\nDone.\n'
  printf 'Next steps:\n'
  printf '1. Reload Kiro\n'
  printf '2. Select the opus-codex-pair agent\n'
  printf '3. Run a quick check with: bash ~/.kiro/scripts/codex-spec-review.sh requirements.md\n'
}

main "$@"
