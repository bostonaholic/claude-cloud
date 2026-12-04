#!/usr/bin/env bash
################################################################################
# setup.sh - build ~/.claude inside a Claude Code cloud VM
#
# DESCRIPTION:
#   Cloud sessions load only what the session's repo commits, not ~/.claude.
#   Run this as a cloud environment's setup script to install CLAUDE.md,
#   settings, plugins and skills. Commit signing is left to the cloud's
#   built-in signer.
#
# USAGE:
#   curl -fsSL https://raw.githubusercontent.com/bostonaholic/claude-cloud/main/setup.sh | bash
################################################################################

set -euo pipefail

REPO="$HOME/claude-cloud"
CLAUDE_DIR="$HOME/.claude"
AGENTS_MD_URL="https://raw.githubusercontent.com/bostonaholic/dotfiles/main/agents/AGENTS.md"

SKILLS=(
  "akshat10/skills first-principles-thinking"
  "anthropics/skills frontend-design skill-creator"
  "blader/humanizer humanizer"
  "github/awesome-copilot create-agentsmd"
  "mattpocock/skills grill-me grilling"
  "microsoft/playwright-cli playwright-cli"
  "vercel-labs/skills find-skills"
  "virgiliojr94/book-to-skill book-to-skill"
)

main() {
  command -v jq >/dev/null || { apt-get update -qq && apt-get install -y -qq jq; }

  rm -rf "$REPO"
  git clone --quiet --depth 1 https://github.com/bostonaholic/claude-cloud "$REPO"

  mkdir -p "$CLAUDE_DIR/skills"
  curl -fsSL "$AGENTS_MD_URL" -o "$CLAUDE_DIR/CLAUDE.md"
  cat "$REPO/CLAUDE.cloud.md" >> "$CLAUDE_DIR/CLAUDE.md"
  cp "$REPO/settings.json" "$CLAUDE_DIR/settings.json"
  touch "$CLAUDE_DIR/.i-have-adhd-always"

  local failed=()
  while read -r repo; do
    claude plugin marketplace add "$repo" </dev/null >/dev/null || failed+=("marketplace $repo")
  done < <(jq -r '.extraKnownMarketplaces[].source.repo' "$REPO/settings.json")

  while read -r plugin; do
    claude plugin install "$plugin" </dev/null >/dev/null || failed+=("plugin $plugin")
  done < <(jq -r '.enabledPlugins | to_entries[] | select(.value) | .key' "$REPO/settings.json")

  for entry in "${SKILLS[@]}"; do
    local source names
    read -r source names <<<"$entry"
    local args=()
    for name in $names; do args+=(--skill "$name"); done
    npx --yes skills add "$source" "${args[@]}" --agent claude-code -g -y </dev/null >/dev/null 2>&1 ||
      failed+=("skills $source")
  done

  for skill in "$REPO"/skills/*/; do
    ln -sfn "${skill%/}" "$CLAUDE_DIR/skills/$(basename "$skill")"
  done

  if ((${#failed[@]})); then
    printf 'claude cloud setup: failed to install: %s\n' "${failed[@]}" >&2
  fi
  echo "claude cloud setup: done"
}

main "$@"
