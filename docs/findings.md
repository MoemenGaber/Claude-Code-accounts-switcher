# Findings

Analysis of 2.2.0 against Claude Code 2.1.347 on macOS, December 2026. The bugs themselves are in issues #4–#20; this file records what the issues don't: how Claude Code behaves, how we know, and what is still untested.

Evidence levels: **tested** (observed), **docs** (official documentation or changelog), **binary** (text inside the Claude Code executable; weakest).

## Profile layout

| Item | Default profile | Custom profile (`CLAUDE_CONFIG_DIR` set) |
|---|---|---|
| Settings, skills, sessions | `~/.claude/` | in the directory |
| State file | `~/.claude.json` | `<dir>/.claude.json` |
| Login, macOS | Keychain item `Claude Code-credentials` | same name plus `-` and the first 8 hex digits of SHA-256 of the directory path |
| Login, Linux and Windows | `~/.claude/.credentials.json` | `<dir>/.credentials.json` |

- The Keychain suffix was matched against real entries (tested). Because it depends on the path, renaming a profile directory loses its login.
- From 2.1.347, `~/.claude` instructions are not loaded when `CLAUDE_CONFIG_DIR` is set (docs).
- Cloud provider variables, `ANTHROPIC_AUTH_TOKEN`, `ANTHROPIC_API_KEY`, `apiKeyHelper` and `CLAUDE_CODE_OAUTH_TOKEN` all take precedence over the account's login (docs).
- One config directory per account is an officially described setup (docs).

## What is in a profile

- **Conversations:** `projects/<encoded cwd>/<session-id>.jsonl`, with `subagents/` and `tool-results/` in a sibling `<session-id>/` directory. Also `file-history/<session-id>/`, `tasks/` and `history.jsonl`.
- **Project memory:** `projects/<encoded cwd>/memory/`.
- **`sessions/` is not conversations.** It holds records of running processes, including process id, session id, cwd and status. That makes it useful for detecting a running session. The current code treats it as history, which is how `projects/` was missed.
- **Skills:** `skills/<name>/`. `skills/synced/` appears to be managed by the account.
- **Plugins:** `installed_plugins.json` and `known_marketplaces.json` contain absolute paths.
- **Never copy:** credentials, `.claude.json`, `backups/`, `policy-limits*`, `remote-settings*`, `daemon/`, `session-env/`, `telemetry/`.

## Sessions across accounts

- Transcripts contain `session-owner` records with `accountUuid`, `organizationUuid`, `via` and `sessionId`. They were present in every transcript sampled, but `accountUuid` can be null, and one transcript had more than one value (tested).
- The signed-in account's identifier is `oauthAccount.accountUuid` in the state file (tested).
- Resuming by session id fails from another profile. Resuming by absolute transcript path with `--fork-session` finds it, writes a new transcript in the target profile and leaves the source unchanged (tested, logged out):

  ```sh
  CLAUDE_CONFIG_DIR=<target> claude --resume <absolute transcript path> --fork-session
  ```

- Claude Code asks before continuing under another account from 2.1.339, and `-p` stops instead from 2.1.341, rolling out (docs). `--allow-account-switch` skips that check for `-p`; we don't use it.
- Some organisations' policies block using their conversations elsewhere (binary).

## Not tested yet

- A moved session getting a real reply between two logged-in accounts.
- Whether Claude Code loads symlinked skills.
- Anything on Windows or in PowerShell.
- `clear-history` leaving transcripts (#6) and setup dropping accounts (#20), which come from reading the code.

## Why the design looks like this

- **Profile module:** layout knowledge was spread across `add.js`, `clear.js` and `shell.js`, and the gaps between them became leaks.
- **Allowlist:** Claude Code adds files often, so a list of exclusions goes out of date silently.
- **Thin shell function:** code pasted into a user's shell profile can't be upgraded.
- **Fork instead of copying files:** it uses a supported option, keeps the original and leaves Claude Code's own account checks in place.
