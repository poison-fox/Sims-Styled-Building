# HANDOFF — Sims-Styled-Building
_Updated: 2026-11-29 · Milestone: v0, step 4 of 7 built, waiting for Studio test_

Roblox Studio plugin for Sims/Bloxburg-style building (walls + floors on a grid). Rojo + Luau.
Repo: https://github.com/poison-fox/Sims-Styled-Building (public). Spec, rules and gate: `CLAUDE.md`. Upcoming steps: `ROADMAP.md`.

## Done
- Steps 1–3 committed (toolbar + panel, grid snapping + preview, floor tool). 3 commits not pushed yet.
- Step 4 (wall tool, Centered) built, gate passing, **uncommitted**. The user's Studio test was in progress.
- `src` reorganised into `Core/ Studio/ Tools/ UI/` (uncommitted, together with step 4). `tests/RequiresSpec` added.
- Docs: ROADMAP.md split out of TESTING.md; CLAUDE.md, README.md, TESTING.md tidied.

## Next
1. User finishes the step 4 checks in TESTING.md (on the reorganised build) → commit (step 4 + reorg) → `git push`.
2. Step 5: EdgeAligned mode, per ROADMAP.md.

## Known issues / gotchas
- Studio only loads a rebuilt plugin after a restart.
- In Centered mode, corners have small notches (corner fixing is out of scope).
- No size limit on floor drags; a huge drag freezes Studio for a while (an optional cap in Config was offered).
- Floors from before the step 3 merge change (`TileX`/`TileZ` attributes, `Build/Floors`) aren't recognised; delete them.
- Lune requires: `tests/init.luau` uses `@self/...`; specs use `../src/Core/...`. Core modules don't require each other (string requires may not work in Studio plugins), so small types and keys are duplicated (e.g. `Walls` / `WallData` edge key).
- Python isn't installed; use the Edit tool or sed, not Python scripts.
- Project lives in OneDrive, and sync can corrupt `.git`. Move it (e.g. `C:\dev\`) if odd git errors appear.
- `gh` CLI not installed. Rokit not installed (`rokit.toml` untested).

## Decisions
- v0 = walls + floors only; Studio-only dev tool.
- One output folder `Workspace/Build`; parts identified by attributes (`Kind`, plus `MinX/MinZ/MaxX/MaxZ` for floors, `Axis/Line/From/To` for walls).
- Floors merged into greedy rectangles per drag; walls one part per straight run. Data kept per tile / edge.
- `BuildStore` rebuilds data from parts on load and watches the folder, so Delete, Ctrl+Z, Ctrl+Y and reopening the place stay in sync. Each placement is one ChangeHistory step.
- Mouse position = ray hit on the grid plane (Y = originY), not on parts.
- Wall bottom at the grid plane (through the floor).
- EdgeAligned: decided at placement, never re-aligned (optional re-align is in IDEAS.md).
- Erase: per tile / edge segment, re-merging the rest (not whole parts).
- Duplicate warnings: Output `warn()` + panel status line.
- StyLua style: tabs, 120 columns, double quotes, LF.
