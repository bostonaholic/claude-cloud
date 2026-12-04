
## Cloud Sessions

These rules apply when `CLAUDE_CODE_REMOTE=true` and override the signing
rules above.

- The cloud signs every commit with its own key as
  `Claude <noreply@anthropic.com>`. GitHub shows these commits as Verified.
  Do not change `user.name`, `user.email`, `user.signingkey`, `gpg.format` or
  `gpg.ssh.program`.
- `~/.ssh/git-signing-ed25519` does not exist here, and `git log
  --show-signature` cannot verify the cloud's key. To check that a commit is
  signed, run `git cat-file commit HEAD | grep -q '^gpgsig'`; exit 0 means
  signed. If it is unsigned, stop and report it.
