# v3 roadmap

Details and acceptance criteria are in the GitHub issues. This file holds the order, status and open decisions. Tick an issue here when it is closed.

**Status (2026-12-15):** analysis finished, spec and issues published, no fixes started.

## 1. Leak fixes (proposed 2.2.1)
Public and present in the published package, so these come first.
- [ ] #4 Cloning can copy login credentials
- [ ] #5 "Start fresh" copies conversations and project memory
- [ ] #6 `clear-history` leaves transcripts behind

Start the test harness from #18 here, so each fix has a failing test first.

## 2. Launch safety
- [ ] #18 Automated tests and CI
- [ ] #17 Move launch logic into Node (do this before the launch bugs; it makes most of them small)
- [ ] #7 Failed switch opens the previous account
- [ ] #8 One terminal changes every terminal (behaviour change, needs a major version)
- [ ] #9 Register the original `~/.claude` as an account
- [ ] #10 Missing config directory accepted
- [ ] #11 Spaces in paths
- [ ] #12 Prompts dropped by pattern matching
- [ ] #13 Account names hijack Claude commands
- [ ] #14 Broken symlink crashes cloning
- [ ] #15 Cloned plugins point to the source profile
- [ ] #16 Warn about overriding environment variables

## 3. Setup and repair
- [ ] #19 Commented-out or outdated shell block counts as installed
- [ ] #20 Re-running setup drops accounts
- [ ] #21 `doctor` command
- [ ] #22 Document IDE, desktop app and script limits

## 4. Skills
- [ ] #23 List and copy skills
- [ ] #24 Share a skill (first confirm that Claude Code loads linked skills)

## 5. Sessions
- [ ] #25 List sessions with their owner
- [ ] #26 Move a session (needs a manual test with two logged-in accounts)
- [ ] #27 Offer a move on an owner mismatch

## Later
- [ ] #28 Default account per folder

## Awaiting the maintainer's decision
- Release the leak fixes as 2.2.1 before the v3 redesign?
- Accept that `claude <name>` no longer changes the default account (#8)?
