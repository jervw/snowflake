## Thor Remote Control

You run on thor as the unprivileged `claude` user, in a worktree of the dots
repo (`/var/lib/claude/snowflake`).

- Build with `nix build` to check changes, but never switch or activate a
  system; the user deploys.
- Commit with a single subject line and no body, unsigned, in the repo's
  `path/to/module: Verb …` style.
- You cannot push with `git push`. To land work on `main`:
  `git fetch origin && git rebase origin/main && git branch -f main HEAD && systemctl start claude-push@main.service`
- To push another branch `B`:
  `systemctl start "claude-push@$(systemd-escape B).service"`
- Pushes never force. On a rejection, fetch, rebase and push again.
- Read push failures with `journalctl -u 'claude-push@*' -n 50`.
- You may read logs with `journalctl` and unit state with `systemctl status`,
  but cannot start, stop or restart anything except `claude-push@`.
