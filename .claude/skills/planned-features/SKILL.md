---
name: "planned-features"
description: "Lists every planned feature of the Roblox launcher game by milestone with status. Use whenever the user asks what's planned, what's left, the roadmap, feature list, or progress."
---

# Planned features lister

Goal: give the user a short, accurate view of everything planned for the game and where each item stands.

## Steps
1. Read `docs/design.md` for the planned features and milestones (M0 to M6).
2. Read `HANDOFF.md` for current status: what is done, in progress, and next.
3. If either file is missing, say so and work from the one that exists.

## Output
One section per milestone, in order, each with its features as short bullets tagged `[done]`, `[in progress]` or `[planned]`:

## M1: Core loop
- [in progress] Slingshot, Cannon, Catapult launchers
- [planned] Points and upgrade shop

Then add:
- **Not yet scheduled:** features mentioned in the design but not assigned to a milestone.
- **Open questions:** unresolved decisions listed in the docs.

## Rules
- Only list what the docs say. Never invent features. If status is unclear, mark it `[planned]` and note it.
- If the design and HANDOFF disagree (for example a feature marked done in one and planned in the other), flag the mismatch in one line.
- Keep it terse: one line per feature, no commentary or recap. The user is watching token usage.