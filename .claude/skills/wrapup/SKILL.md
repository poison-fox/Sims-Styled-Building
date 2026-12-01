---
name: "wrapup"
description: "End-of-session wrap-up for any project: update HANDOFF.md and the other docs CLAUDE.md asks to keep current, run the gate, commit locally. Use when the user says wrap up, I'm done, logging off, or end session."
---

Wrap up this session. Be terse.

## 1. Read the rules
Read `CLAUDE.md`. Note:
- The gate command, and any step it says to run before the gate (for example a formatter like `stylua src tests`).
- Which docs it says to keep current (for example `HANDOFF.md`, `ROADMAP.md`, `TESTING.md`, `IDEAS.md`, `docs/architecture.md`) and what each one is for.
- Where the plan lives (CLAUDE.md itself, `ROADMAP.md`, a design doc).

## 2. Update HANDOFF.md
Make it match the current state of the repo:
- Done: what works and is verified. Mark anything written but not yet tested as `(untested)`.
- Next: the next 1–3 concrete steps, in order, taken from the plan file(s) found in step 1.
- Known issues: open bugs and gotchas. Remove ones that are fixed.
- Decisions: new decisions from this session and why.
- Update the date and milestone line at the top.

Overwrite stale parts instead of appending. Keep it under one page. Only describe the current plan; drop outdated plans. If HANDOFF.md doesn't exist, create it.

## 3. Update the other docs
For each doc CLAUDE.md says to keep current, update it only if this session changed something it covers (for example a step finished → shrink its ROADMAP section as CLAUDE.md describes; new manual checks → TESTING.md; out-of-scope requests → IDEAS.md with the date). Don't touch docs the session didn't affect.

## 4. Run the gate
Run any pre-gate step from CLAUDE.md first, then the gate. If no gate is defined, run the project's lint/format/test tools listed there. If it fails, fix it; if it can't be fixed quickly, note the failure under Known issues in HANDOFF.md.

## 5. Commit (locally, never push)
1. Run `git status --short` and look at every changed and untracked file. Leave out anything that looks accidental or secret (build outputs, `.env`, credentials, `settings.local.json`, large binaries) and mention it in the reply.
2. Sort the remaining files:
   - **Tested or docs-only:** commit without asking.
   - **Untested code** (written this session but not confirmed working by the user): list the files and ask the user whether to include them. If they say no, leave them uncommitted and make sure HANDOFF.md lists them as untested.
3. Stage the chosen files by name (not `git add -A`) and commit with a short message describing the session.
4. Do not push. The user pushes when they choose.

## 6. Reply
Three lines at most: what changed, gate result, next step. Add one more line only if files were left uncommitted.
