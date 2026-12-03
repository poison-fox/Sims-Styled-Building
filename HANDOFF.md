# HANDOFF — Sims-Styled-Building
_Updated: 2026-12-02 · Milestone: v0 complete (steps 1–7 + 5b done and tested in Studio); modularity refactor in progress on branch `refactor/modularity`_

Roblox Studio plugin for Sims/Bloxburg-style building (walls + floors on a grid). Rojo + Luau.
Repo: https://github.com/poison-fox/Sims-Styled-Building (public). Spec, rules and gate: `CLAUDE.md`. Plans: `ROADMAP.md`. Studio checks: `TESTING.md`. Later ideas: `IDEAS.md`.

## Done (all tested in Studio)
- Toolbar button + dock panel; Floor, Wall, Erase tools; alignment toggle; status line.
- Floor tool: drag a rectangle; new tiles merged into greedy rectangles (one part each).
- Wall tool: drag along grid edges; one part per straight run. Modes: Centered, EdgeAligned (outer), InnerEdge.
- Erase: press on a wall = erase along that wall only; else rectangle (floor tiles inside + walls strictly inside; border walls kept). Rest of each part rebuilt.
- Duplicates skipped with Output `warn()` + panel status line.
- Gate passing (89 Lune tests on `refactor/modularity`).
- Untested: brush erase (`Config.EraseMode = "Brush"`, `src/Tools/EraseBrushTool.luau`).
- `main` is pushed to GitHub (latest: bd8d8b6, 2026-11-30).
- bd8d8b6 updated the project skills in `.claude/skills/`: `planned-features` made generic, `wrapup` made safer, `roblox-project-check` made stricter.

## Refactor branch (`refactor/modularity`, local only, not pushed)
- 11 refactor steps committed (c33ef49 … fcfc3af), plus 9ba20ca (CLAUDE.md). Plan: `REFACTOR-STEPS.md`; per-step notes and the Studio checks for each step: `REFACTOR-LOG.md` (both not committed yet).
- `stash@{0}` holds untested work from before the refactor (wall-erase "click high" fix + doc notes). See REFACTOR-LOG.md for how to restore it; expect conflicts in `EraseRectTool.luau`.

## Next
1. Run the refactor's Studio checks (REFACTOR-LOG.md), then decide whether to merge `refactor/modularity` into `main`.
2. Plan the next version with the user: pick from IDEAS.md, write it into ROADMAP.md (and CLAUDE.md scope) before building.

## Known issues / gotchas
- Studio only loads a rebuilt plugin after a restart (`rojo build default.project.json --plugin SimsStyledBuilding.rbxm`).
- Corners don't meet cleanly in any mode (corner fixing out of scope).
- No size limit on floor drags; a huge drag freezes Studio for a while.
- Floors from before step 3 (`TileX`/`TileZ`, `Build/Floors`) aren't recognised; delete them.
- Core modules don't require each other (string requires may not work in plugins), so small types/keys are duplicated (`Walls`/`WallData` edge key, `GridSpec`). Tests require `../src/Core/...`; `tests/init.luau` uses `@self/...`.

## Decisions
- One output folder `Workspace/Build`; parts identified by attributes: floors `Kind/MinX/MinZ/MaxX/MaxZ`; walls `Kind/Axis/Line/From/To/Offset` (old `Side` → `Offset = -Side`; none → Centered).
- Data kept per tile / edge; `BuildStore` rebuilds it from parts on load and watches the folder (Delete, Ctrl+Z/Y, reopen stay in sync). Each placement / erase = one ChangeHistory step; erased parts are unparented so undo restores them.
- Floor / Wall / rectangle-erase use the ray hit on the grid plane; wall erase uses a raycast against `Workspace/Build`.
- Wall bottom on the grid plane (through the floor). Alignment decided at placement, never re-aligned.
- InnerEdge, wall line erase and rectangle erase were added or chosen by the user during v0; brush kept behind Config for a later UI toggle (IDEAS.md).
- Docs: ROADMAP.md (plans), TESTING.md (checks only), HANDOFF.md (state), IDEAS.md (later). StyLua: tabs, 120 cols, LF.
