<!-- Local copy of GitHub issue #3, which is authoritative. -->

# Safe account switching, and moving skills and sessions between accounts

## Problem Statement

I use Claude Code with more than one account (for example work and personal) and rely on the switcher to keep them apart. Today I can't fully trust it:

- Creating a "fresh" account can carry over my old conversations, project memory and, on some platforms, login credentials.
- When switching fails, Claude opens under the previous account anyway.
- Switching in one terminal changes the account used in every other terminal.
- My original `~/.claude` setup can't be registered as an account.
- When the setup breaks, re-running setup doesn't repair it.

I also can't move my work. If I start a session in the wrong account, I have to start over. If I build a skill in one account, I have to find and copy its files by hand.

## Solution

The switcher launches exactly the account I asked for, or stops with a clear error. New accounts receive only configuration known to be safe to copy. My original setup can be an account like any other. A `doctor` command explains and repairs a broken setup.

On top of that, I can:

- copy or share a skill between accounts;
- see which account each session in a project belongs to;
- continue a session in another account, as a copy, leaving the original untouched;
- be offered that move when I resume a session that belongs to a different account.

Nothing moves between accounts without my confirmation.

## Vocabulary

- **Account**: a name the user gives to one Claude Code identity.
- **Profile**: the set of files Claude Code keeps for an account. The **default profile** is the one Claude Code uses when no config directory is set. A **custom profile** lives in its own directory.
- **Default account**: the account used when no account is named. This replaces "active account".
- **Session**: one conversation, stored as a transcript plus related files.
- **Owner**: the account a session was recorded under.
- **Move**: continue a session in another account as a copy. The original is kept.

## User Stories

### Launching the right account
1. As a user, I want `claude work` to launch only the work account, so that I never send work to the wrong identity.
2. As a user, I want a launch to stop with an error when the account can't be resolved, so that it never falls back to another account.
3. As a user, I want naming an account to affect only that launch, so that my other terminals keep their account.
4. As a user, I want `claude use <name>` to set the default account explicitly, so that changing it is deliberate.
5. As a user, I want plain `claude` to use my default account, so that everyday use stays short.
6. As a user, I want an error when an account's directory is missing, so that I don't land in an empty, logged-out profile.
7. As a user, I want directories containing spaces to work, so that I can keep profiles anywhere.
8. As a user, I want my prompt passed through unchanged even if it resembles an account name pattern, so that no input is lost.
9. As a user, I want Claude's exit code returned unchanged, so that my scripts can rely on it.
10. As a user, I want a warning when an environment variable overrides the account's login, so that I know which identity is really in use.
11. As a user, I want account names that clash with Claude or switcher commands rejected, so that commands such as `claude mcp` keep working.
12. As a script author, I want a real executable that launches a named account, so that scripts work without the shell function.

### Managing accounts
13. As an existing Claude user, I want to register my original `~/.claude` setup as an account, so that I keep my login, history and settings.
14. As a new user, I want setup to offer my original setup as the first account, so that I don't have to clone it.
15. As a user, I want re-running setup to keep every registered account, so that I don't lose ones in unusual locations.
16. As a user, I want to remove an account from the registry without deleting its files, so that cleanup is safe.
17. As a user, I want `who` and `list` to show whether each profile exists and is logged in, so that I spot problems early.
18. As an existing user, I want my current accounts file to keep working after upgrading, so that I don't have to set up again.

### Privacy
19. As a user, I want a new account to exclude conversations, project memory and prompt history by default, so that contexts don't mix.
20. As a user, I want credentials never copied, on any platform, so that accounts always log in independently.
21. As a user, I want files the switcher doesn't recognise left out of clones, so that new Claude Code features can't leak data.
22. As a user, I want to see what will be copied before it happens, so that I can decide.
23. As a user, I want `clear-history` to remove transcripts as well, so that it does what it says.
24. As a user, I want project memory cleared only when I ask for it separately, so that I don't lose it by accident.
25. As a user, I want a failed clone to leave no half-built profile, so that I can simply retry.
26. As a user, I want broken links in my source profile skipped with a notice, so that they don't stop the clone.

### Repair
27. As a user, I want `doctor` to list every problem it finds in plain language, so that I understand what's wrong.
28. As a user, I want `doctor` to detect a missing, outdated or commented-out shell block, so that it reports whether switching is really on.
29. As a user, I want `doctor` to detect missing directories, a missing Claude binary and overriding variables, so that all common faults are covered.
30. As a user, I want `doctor --fix` to repair what it safely can after confirmation, so that I don't edit my shell profile by hand.
31. As a user, I want my shell profile backed up before it's edited, so that I can undo the change.
32. As a user, I want upgrades not to require a new shell block, so that fixes reach me automatically.

### Skills
33. As a user, I want to list the skills in each account, so that I can see what differs.
34. As a user, I want to copy one or more skills to another account, so that I can use them there.
35. As a user, I want a preview and a confirmation before a skill is overwritten, so that I don't lose edits.
36. As a user, I want a warning when a skill refers to a specific profile path, so that I know it may not work after copying.
37. As a user, I want account-managed skills excluded, so that organisation content isn't copied to another account.
38. As a user, I want to be told that plugin-provided skills need the plugin installed in the target account, so that I know the right route.
39. As a user, I want to share a skill so that both accounts use one version, so that I maintain it once.

### Sessions
40. As a user, I want to list a project's sessions with title, date and owner, so that I can find the one to move.
41. As a user, I want sessions with an unknown owner labelled as unknown, so that I'm not misled.
42. As a user, I want to move a session to another account, so that I can continue without starting over.
43. As a user, I want the original session left unchanged, so that a move is never destructive.
44. As a user, I want to be warned that the whole conversation will be sent under the target account, so that I can judge confidentiality.
45. As a user, I want to be offered a move when I resume a session owned by another account, so that I don't have to diagnose the mismatch.
46. As a user, I want the moved session opened in its original project directory, so that file references still work.
47. As a user, I want a warning if the session is still running, so that I don't copy an unfinished turn.
48. As a user, I want Claude Code's own account and policy prompts left in place, so that organisation rules are respected.
49. As a user, I want a clear message when a session can't be found or read, so that I know what to do next.

## Implementation Decisions

**Modules**
- **Profile module (new, deep).** The only place that knows Claude Code's on-disk layout. Given an account, it answers: does the profile exist, is it logged in, what environment does a launch need, which skills and sessions does it hold, and what may be copied. The clone, clear, launch, skills, sessions and doctor commands all use it. This knowledge is currently spread across several modules, which is how transcripts were missed.
- **Registry module (existing config module, narrowed).** Stores accounts and the default account. It does no printing and never exits the process.
- **Launcher (existing run module, expanded).** Resolves the account, checks the profile, warns about overrides, starts Claude and returns its exit code.
- **Shell integration (existing, reduced).** The shell function only forwards its arguments to the launcher. All parsing and account logic moves into Node, so later fixes don't require a new block.

**Accounts and launching**
- An account is either the default profile or a custom profile. For the default profile the launcher must leave `CLAUDE_CONFIG_DIR` unset, and remove an inherited value. Setting it to `~/.claude` is not equivalent, because Claude Code then looks for a different login and state file.
- The existing `name=directory` registry format remains readable. The default profile is recorded with a reserved value instead of a directory.
- Naming an account applies to that launch only. Only `use` changes the default. This is a deliberate behaviour change.
- Any failure to resolve an account stops the launch with a non-zero exit code.
- Account names are matched literally. Names that clash with switcher or Claude Code commands are rejected for new accounts and reported by `doctor` for existing ones.
- Login-override variables produce a warning; they are not removed automatically.

**Copying and clearing**
- Cloning uses an allowlist of known-safe configuration. Anything unrecognised is excluded and reported. Credentials, state files, their backups, organisation-managed settings and runtime files are never eligible.
- Plugin caches and install records are not cloned, because they contain absolute paths to the source profile. The user is shown which plugins to reinstall.
- A clone is built in a temporary sibling directory and renamed into place once complete.
- `clear-history` covers transcripts and their related files. Project memory is kept unless requested.

**Skills**
- Only user-level skills are eligible. Account-synced and plugin-provided skills are excluded.
- Copy is the default. Sharing uses a link, and ships only after confirming that Claude Code loads linked skills.

**Sessions**
- The owner comes from the account identifier recorded in the transcript, matched against the identifier in each logged-in profile. If it is missing, mixed or unmatched, the owner is "unknown".
- A move uses Claude Code's own resume-by-transcript-path and fork options under the target account. The switcher never edits transcript contents.
- Moves are interactive only. The switcher does not pass the option that skips Claude Code's account-change check.
- A move never happens automatically. Detection leads to an offer.

**Delivery order**
1. Privacy and launch safety, default profile, registry compatibility, tests.
2. `doctor` and shell block repair.
3. Skills.
4. Sessions.

**Versioning:** release as a new major version, because naming an account no longer changes the default.

## Testing Decisions

- **One seam: the command line.** Each test runs the real executable, or the generated shell function in a real shell, against a temporary home directory and a stub `claude` that records its environment, working directory and arguments. This is the interface users rely on, and it has already reproduced the current bugs.
- Tests assert only external behaviour: what the stub received, exit codes, output, and the files left on disk. They don't import internal modules.
- Commands that prompt also accept flags for every answer, so they can be tested and scripted without a terminal.
- Tests never use the developer's real home directory, login or network.
- Each reproduced bug becomes a failing test before it is fixed: transcripts cloned, credentials cloned, backups cloned, fallback to the previous account, default changed by a launch, spaces in paths, missing directory accepted, prompt lost to pattern matching, command-name clash, commented-out shell block accepted, and crash on a broken link.
- A clone test includes an unknown file and asserts that it is excluded.
- Session tests use small synthetic transcripts covering matching, foreign, missing and mixed owners.
- Use Node's built-in test runner. There is no prior art, because the repo has no tests.
- Run in CI on macOS, Linux and Windows. The PowerShell function needs its own run of the launch tests.
- **Manual check before releasing sessions:** move a real session between two logged-in accounts and get a reply. So far only transcript lookup and forking have been verified, using logged-out profiles.

## Out of Scope

- Moving sessions automatically or in the background.
- Merging a moved session back into the original.
- Copying credentials or sharing one login between accounts.
- Bypassing organisation policies or Claude Code's account-change prompts.
- Moving project memory along with a session.
- Copying installed plugins, MCP server logins or cloud sessions.
- Making IDE extensions and the desktop app follow the switcher. They keep using the default profile, and the documentation should say so.
- Default accounts per folder. This is a good follow-up once launches are reliable.
- Raising the five-account limit.

## Further Notes

- Transcript format and owner records are internal to Claude Code and can change between versions. Keep that knowledge inside the profile module and fall back to "unknown owner" when it can't be read.
- Transcripts are removed after Claude Code's retention period, so older sessions may not be available to move.
- From Claude Code 2.1.347, instructions in `~/.claude` are not loaded when a custom config directory is set. Cloning should therefore offer the user's global instructions file.
- The README should correct its claim that credentials are always removed, and advise users of affected versions to check existing cloned profiles.
