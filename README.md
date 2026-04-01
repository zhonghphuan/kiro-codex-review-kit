# Kiro Codex Review Kit

[中文文档](./README.zh-CN.md)

Reusable Kiro configuration for teams that want:

- Claude Opus 4.6 to do the main implementation work in Kiro
- Codex to run independent reviews for source code changes
- Codex to run independent reviews for requirements / design / PRD markdown files
- an optional agent-stop hook that reminds Kiro to invoke the right reviewer automatically

This repository is safe to commit to GitHub because it does not include personal tokens, private URLs, or a full copy of a user's `~/.kiro/settings/mcp.json`.

## What's Included

- `codex-reviewer`
  - Runs `codex review --uncommitted` for code changes
- `codex-spec-reviewer`
  - Runs `codex exec` against a target spec markdown file
- `opus-codex-pair`
  - Main Kiro agent that routes code changes to `codex-reviewer` and spec-like markdown changes to `codex-spec-reviewer`
- `codex-review-on-agent-stop`
  - Optional Kiro hook that asks the current agent to invoke the appropriate reviewer when a turn ends
- `codex` MCP snippet
  - Registers local `codex mcp-server` in Kiro without touching any other MCP entries unless you opt in via the installer

## Prerequisites

- Kiro installed
- Codex CLI installed and on `PATH`
- Codex CLI logged in successfully

Check locally:

```bash
kiro --version
codex --version
codex login status
```

## Install

From the repository root:

```bash
bash install.sh
```

What the installer does:

- copies agents to `~/.kiro/agents`
- copies hooks to `~/.kiro/hooks`
- copies scripts to `~/.kiro/scripts`
- merges the `codex` MCP server into `~/.kiro/settings/mcp.json` if `jq` is available
- otherwise writes a manual merge example to `~/.kiro/settings/mcp.codex.example.json`
- creates timestamped backups before overwriting files

After install:

1. Restart Kiro or run `Reload Window`
2. Select the `opus-codex-pair` agent in Kiro when you want the combined workflow

## Usage

### Review code changes

In Kiro:

```text
Invoke codex-reviewer for the current code changes.
```

Direct shell usage:

```bash
bash ~/.kiro/scripts/codex-review.sh
```

### Review a spec

In Kiro:

```text
Invoke codex-spec-reviewer for requirements.md
```

Direct shell usage:

```bash
bash ~/.kiro/scripts/codex-spec-review.sh requirements.md
```

If no path is passed, the script tries to infer a single obvious spec file with names like:

- `requirements.md`
- `spec.md`
- `prd.md`
- `design.md`
- `architecture.md`
- `proposal.md`

If multiple candidates exist, the script stops and asks for an explicit path.

## Repository Layout

```text
templates/kiro/
  agents/
  hooks/
  scripts/
  settings/
install.sh
```

## Team Rollout

Recommended internal rollout:

1. Put this repository in your team GitHub org
2. Ask each developer to clone it
3. Run `bash install.sh`
4. Reload Kiro
5. Standardize on the `opus-codex-pair` agent for tasks that need Codex quality gates

## Security Notes

- Do not commit your personal `~/.kiro/settings/mcp.json`
- Do not commit any private MCP server credentials into this repository
- This repository only ships a local `codex` MCP server entry
- The installer backs up existing files before replacing them

## Publishing Tips

Before pushing to GitHub, you may still want to add:

- `LICENSE`
- `CONTRIBUTING.md`
- team-specific usage examples
- project-specific `AGENTS.md` snippets

## Verification

After installation, these should work:

```bash
bash ~/.kiro/scripts/codex-review.sh
bash ~/.kiro/scripts/codex-spec-review.sh requirements.md
```

If the Codex command can start but fails to reach the backend, confirm network access and `codex login status`.
