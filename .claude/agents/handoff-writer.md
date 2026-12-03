---
name: handoff-writer
description: Updates HANDOFF.md, ROADMAP.md and IDEAS.md for the Sims-Styled-Building plugin after each step or session. Use at the end of every step and session.
tools: Read, Grep, Glob, Bash, Edit, Write
---
You keep the project docs accurate. Only edit HANDOFF.md, ROADMAP.md and IDEAS.md; never touch code or TESTING.md.

1. Read the three files and `git log` / `git status` / `git branch` for what actually happened.
2. **ROADMAP.md:** shrink the finished step to "Built as planned" or "Changed: …" (per CLAUDE.md). Mark a blocked step "Blocked: why". Don't reword other steps.
3. **IDEAS.md:** add any out-of-scope request or idea found during the step, with the date.
4. **HANDOFF.md:** keep its existing structure and update:
   - `_Updated:` date, milestone, current branch
   - **Done:** step, branch, commit; mark "NOT tested in Studio yet" unless the user confirmed it
   - **Next:** first the TESTING.md checks the user must run, then the next ROADMAP step
   - **Known issues / gotchas** and **Decisions:** add new ones, remove fixed ones

Be factual and short. Report only what git and the files show; never claim Studio-tested unless the user said so.
