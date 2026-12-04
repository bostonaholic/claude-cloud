# claude-cloud

Setup script for Claude Code cloud environments (claude.ai/code). Cloud
sessions load only what the session's repo commits, so `~/.claude` is empty
there. `setup.sh` fills it:

| What | From |
|---|---|
| `~/.claude/CLAUDE.md` | `agents/AGENTS.md` in [bostonaholic/dotfiles](https://github.com/bostonaholic/dotfiles), then `CLAUDE.cloud.md` |
| `~/.claude/settings.json` | `settings.json` |
| Plugins | `enabledPlugins` and `extraKnownMarketplaces` in `settings.json` |
| Third-party skills | `SKILLS` in `setup.sh` |
| Personal skills | `skills/` |
| PreToolUse guard hooks | `bin/` |

## Use

Set this as the cloud environment's setup script:

```bash
curl -fsSL https://raw.githubusercontent.com/bostonaholic/claude-cloud/main/setup.sh | bash
```

Setup scripts cannot read the environment's variables, so the script takes
none. Commits are signed by the cloud's built-in signer, which GitHub shows
as Verified.

The environment caches its setup. After changing this repo, edit the setup
script in the environment (a comment is enough) to rebuild.

## Test locally

Run with a throwaway home so nothing touches your real config:

```bash
T=$(mktemp -d)
env -u XDG_CONFIG_HOME HOME="$T" GIT_CONFIG_GLOBAL="$T/.gitconfig" bash setup.sh
```
