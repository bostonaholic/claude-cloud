#!/usr/bin/env bash
################################################################################
# setup.sh - build ~/.claude inside a Claude Code cloud VM
#
# DESCRIPTION:
#   Cloud sessions load only what the session's repo commits, not ~/.claude.
#   Run this as a cloud environment's setup script to install CLAUDE.md,
#   settings, plugins, skills and SSH commit signing.
#
#   Requires these environment variables, set in the cloud environment:
#     GIT_SIGNING_KEY_B64  base64 of the claude-cloud ed25519 private key
#     GIT_USER_NAME        git user.name
#     GIT_USER_EMAIL       git user.email
#
# USAGE:
#   curl -fsSL https://raw.githubusercontent.com/bostonaholic/claude-cloud/main/setup.sh | bash
################################################################################

set -euo pipefail

: "${GIT_SIGNING_KEY_B64:?set GIT_SIGNING_KEY_B64 in the cloud environment}"
: "${GIT_USER_NAME:?set GIT_USER_NAME in the cloud environment}"
: "${GIT_USER_EMAIL:?set GIT_USER_EMAIL in the cloud environment}"

REPO="$HOME/claude-cloud"
CLAUDE_DIR="$HOME/.claude"
SIGNING_KEY="$HOME/.ssh/git-signing-ed25519"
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

command -v jq >/dev/null || { apt-get update -qq && apt-get install -y -qq jq; }

rm -rf "$REPO"
git clone --quiet --depth 1 https://github.com/bostonaholic/claude-cloud "$REPO"

mkdir -p "$CLAUDE_DIR/skills" "$HOME/.ssh"
curl -fsSL "$AGENTS_MD_URL" -o "$CLAUDE_DIR/CLAUDE.md"
cp "$REPO/settings.json" "$CLAUDE_DIR/settings.json"

failed=()
while read -r repo; do
  claude plugin marketplace add "$repo" >/dev/null || failed+=("marketplace $repo")
done < <(jq -r '.extraKnownMarketplaces[].source.repo' "$REPO/settings.json")

while read -r plugin; do
  claude plugin install "$plugin" >/dev/null || failed+=("plugin $plugin")
done < <(jq -r '.enabledPlugins | to_entries[] | select(.value) | .key' "$REPO/settings.json")

for entry in "${SKILLS[@]}"; do
  read -r source names <<<"$entry"
  args=()
  for name in $names; do args+=(--skill "$name"); done
  npx --yes skills add "$source" "${args[@]}" --agent claude-code -g -y >/dev/null 2>&1 ||
    failed+=("skills $source")
done

for skill in "$REPO"/skills/*/; do
  ln -sfn "${skill%/}" "$CLAUDE_DIR/skills/$(basename "$skill")"
done

printf '%s' "$GIT_SIGNING_KEY_B64" | base64 -d > "$SIGNING_KEY"
chmod 600 "$SIGNING_KEY"
ssh-keygen -y -f "$SIGNING_KEY" > "$SIGNING_KEY.pub"

git config --global user.name "$GIT_USER_NAME"
git config --global user.email "$GIT_USER_EMAIL"
git config --global gpg.format ssh
git config --global user.signingkey "$SIGNING_KEY"
git config --global commit.gpgsign true
git config --global tag.gpgSign true
git config --global tag.forceSignAnnotated true
git config --global gpg.ssh.allowedSignersFile "$REPO/allowed_signers"

if ((${#failed[@]})); then
  printf 'claude cloud setup: failed to install: %s\n' "${failed[@]}" >&2
fi
echo "claude cloud setup: done"
