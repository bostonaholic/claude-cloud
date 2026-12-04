# claude-cloud

Setup script for Claude Code cloud environments (claude.ai/code). Cloud
sessions load only what the session's repo commits, so `~/.claude` is empty
there. `setup.sh` fills it:

| What | From |
|---|---|
| `~/.claude/CLAUDE.md` | `agents/AGENTS.md` in [bostonaholic/dotfiles](https://github.com/bostonaholic/dotfiles) |
| `~/.claude/settings.json` | `settings.json` |
| Plugins | `enabledPlugins` and `extraKnownMarketplaces` in `settings.json` |
| Third-party skills | `SKILLS` in `setup.sh` |
| Personal skills | `skills/` |
| PreToolUse guard hooks | `bin/` |
| SSH commit signing | `GIT_SIGNING_KEY_B64` env var, verified against `allowed_signers` |

## Use

In the cloud environment's settings:

1. Env vars: `GIT_SIGNING_KEY_B64`, `GIT_USER_NAME`, `GIT_USER_EMAIL`.
2. Setup script:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/bostonaholic/claude-cloud/main/setup.sh | bash
   ```

The environment caches its setup. After changing this repo, edit the setup
script in the environment (a comment is enough) to rebuild.

## Test locally

Run with a throwaway home so nothing touches your real config:

```bash
T=$(mktemp -d)
env -u XDG_CONFIG_HOME HOME="$T" GIT_CONFIG_GLOBAL="$T/.gitconfig" \
  GIT_SIGNING_KEY_B64="$(base64 < ~/.ssh/claude-cloud-signing)" \
  GIT_USER_NAME=test GIT_USER_EMAIL=test@example.invalid \
  bash setup.sh
```
