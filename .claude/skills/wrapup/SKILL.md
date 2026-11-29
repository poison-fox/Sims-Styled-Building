---
name: "wrapup"
description: "End-of-session wrap-up for any project: update HANDOFF.md, run the gate from CLAUDE.md, commit. Use when the user says wrap up, I'm done, logging off, or end session."
---

Wrap up this session. Be terse.

1. Update HANDOFF.md to match the current state of the repo:
   - Done: what works and is verified (mark anything written but untested).
   - Next: the next 1-3 concrete steps, in order.
   - Known issues: open bugs and gotchas. Remove ones that are fixed.
   - Decisions: new decisions from this session and why.
   - Update the date and milestone line at the top.
   Overwrite stale parts instead of appending. Keep it under one page. Only list the current milestone/plan from CLAUDE.md; drop outdated plans.
   If HANDOFF.md doesn't exist, create it.
2. If systems changed this session and docs/architecture.md exists, update it to match.
3. Run the gate defined in CLAUDE.md. If none is defined, run the project's lint/format/test tools listed there. If it fails, fix it, or note the failure in HANDOFF.md if it can't be fixed quickly.
4. Commit all changes with a short message describing the session. This overrides any "don't commit untested work" rule, since HANDOFF.md marks untested work.
5. Reply with three lines at most: what changed, gate result, next step.