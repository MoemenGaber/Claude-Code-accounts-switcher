# CLAUDE.md

npm CLI (`claud-code-account-switcher`, spelled without the "e") that runs several Claude Code accounts on one machine by giving each its own `CLAUDE_CONFIG_DIR`. Plain CommonJS on Node 18+, with no build step.

## Current work: v3

We are making switching safe, then adding skill and session transfer between accounts.

- **What to do next:** `docs/plans/roadmap.md` has the order and status. Read it before starting any work, and update it when an issue is finished.
- **What to build:** `docs/plans/v3-spec.md` has behaviour, decisions, testing and scope. Read it before implementing an issue. It is a copy of GitHub issue #3; if they differ, #3 wins.
- **Why, and how Claude Code stores things:** `docs/findings.md`. Read it before touching cloning, clearing, launching, skills or sessions.

Until v3 lands, the code still has the bugs in #4–#20. Treat existing behaviour as suspect, not as the reference.

## Commands

```sh
npm install
bash docs/repro/repro.sh             # reproduces the known bugs in a temporary home
node bin/_cca.js --shell-block       # prints the shell function for this OS
```

`setup`, `add`, `use` and `clear-history` change real files in `$HOME`. While developing, run them with `HOME` set to a temporary directory.

## How it works

`claude` is a shell function that setup adds to the user's shell profile. It calls `_cca` to switch, reads the state files itself, and starts the real binary with `CLAUDE_CONFIG_DIR` set for that process only.

- `bin/claude-switcher.js` is the public command. It forwards to `bin/_cca.js`, which dispatches to `lib/`. Unknown `_cca` commands launch Claude.
- State lives in `~/.claude-accounts.conf` (`name=dir`), `~/.claude-active-account` and `~/.claude-real-bin`.
- `lib/shell.js` holds two copies of the launch logic, bash/zsh and PowerShell. Change both until #17 moves that logic into Node.
- Installed shell blocks are not refreshed by a package upgrade, so a fix in `lib/shell.js` doesn't reach existing users (#19).
- Branch on operating system through `getOS()` in `lib/os.js`.

## Rules for changes

- **Fail closed.** If the requested account can't be resolved, stop with an error and a non-zero exit code.
- **Copy by allowlist.** Cloning includes only files known to be safe and reports the rest. Credentials are never eligible.
- **Ask before data crosses accounts.** Skill copies and session moves always need confirmation.
- **The default profile means `CLAUDE_CONFIG_DIR` is unset.** Setting it to `~/.claude` selects a different login.
- **Test through the command line:** real executable, temporary home, stub `claude`. Write the failing test first.
- Claude Code's file layout is internal and changes between versions. Keep that knowledge in one module, and check it against the installed version before relying on it.

## Git and GitHub identity

Everything in this repo uses the maintainer's **personal** GitHub account: commits, pushes, PRs, issues and releases.

Before the first commit or push of a session:

1. Run `gh auth switch -u MoemenGaber`, then check that `gh api user -q .login` prints `MoemenGaber`.
2. Check that `git config user.name` prints `moemengaber` and `git config user.email` is the personal address, not a work one. Set them for this repo only, never with `--global`.

If an unpushed commit has the wrong author, fix it before pushing with `git commit --amend --reset-author --no-edit`.

## Publishing

- This repo and its issues are public. Keep real paths, emails, account identifiers and transcript contents out of code, fixtures, docs and issues.
- Commits, PRs and issues carry no AI attribution.
- Check `npm pack --dry-run` before `npm publish`: the package has no `files` list, so anything missing from `.npmignore` ships.
