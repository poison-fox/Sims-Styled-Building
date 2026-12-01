---
name: "planned-features"
description: "Lists every planned feature or build step of the current project with its status, using the plan files named in CLAUDE.md. Use whenever the user asks what's planned, what's left, the roadmap, feature list, or progress."
---

# Planned features lister

Goal: give the user a short, accurate view of everything planned for this project and where each item stands.

## Steps
1. Read `CLAUDE.md`. Find where the plan lives and how it is divided (milestones, steps, phases, versions). Look for sections like "Build order", "Milestones", "Scope", and for files it names (for example `ROADMAP.md`, `docs/design.md`, `IDEAS.md`).
2. Read each plan file CLAUDE.md names that exists. Typical roles:
   - Plan / design (CLAUDE.md build order, `ROADMAP.md`, `docs/design.md`): what is planned and in which unit.
   - Status (`HANDOFF.md`, and git log if HANDOFF is unclear): what is done, in progress, next.
   - Backlog (`IDEAS.md`): ideas not yet scheduled.
3. If a file CLAUDE.md names is missing, say so in one line and work from the rest. If CLAUDE.md is missing or names no plan, fall back to `ROADMAP.md`, `docs/design.md`, `HANDOFF.md` and `IDEAS.md` (whichever exist). If none exist, say so and stop.

## Output
One section per unit of the plan (milestone, step, version), in the project's own order and naming, each with its items as short bullets tagged `[done]`, `[in progress]` or `[planned]`:

## <unit name>
- [done] <item>
- [planned] <item>

If a unit is finished and has no sub-items worth listing, one line is enough: `## Step 3: Floor tool [done]`.

Then add:
- **Not yet scheduled:** items from the backlog file or the docs that are not assigned to a unit.
- **Open questions:** unresolved decisions listed in the docs.

Leave out either line if it has nothing.

## Rules
- Only list what the docs say. Never invent features. If status is unclear, mark it `[planned]` and add `(status unclear)`.
- If two files disagree (for example done in one, planned in another), flag the mismatch in one line.
- Keep it terse: one line per item, no commentary or recap. The user is watching token usage.
