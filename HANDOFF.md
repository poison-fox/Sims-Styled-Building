# HANDOFF — Sims-Styled-Building
_Updated: 2026-12-03 · Milestone: v1 (v0 complete; modularity refactor merged); step 8 done (tested in Studio, committed on `feat/erase-filter`)_

Roblox Studio plugin for Sims/Bloxburg-style building (walls + floors on a grid). Rojo + Luau.
Repo: https://github.com/poison-fox/Sims-Styled-Building (public). Spec, rules and gate: `CLAUDE.md`. Plans: `ROADMAP.md`. Studio checks: `TESTING.md`. Later ideas: `IDEAS.md`.

## Done
- v0 (tested in Studio): toolbar button + dock panel; Floor, Wall, Erase tools; alignment toggle; status line.
  - Floor tool: drag a rectangle; new tiles merged into greedy rectangles (one part each).
  - Wall tool: drag along grid edges; one part per straight run. Modes: Centered, EdgeAligned (outer), InnerEdge.
  - Erase: press on a wall = erase along that wall only; else rectangle (floor tiles inside + walls strictly inside; border walls kept). Rest of each part rebuilt.
  - Duplicates skipped with Output `warn()` + panel status line.
- Modularity refactor (`refactor/modularity`, 11 steps) merged into `main` via PR #1 (merge commit b0758ce) and pushed; local `main` is at b0758ce.
- **Step 8: Erase filter** — branch `feat/erase-filter` (from b0758ce), tested in Studio (14 checks) and committed.
  - Panel button under Align cycles **Erase: All → Walls only → Floors only**; starts from `Config.EraseFilter`.
  - Filter owned by one shared `Studio/Eraser` (created in `init.server.luau`, passed to the erase tool); pure helpers in `Core/ErasePlan`.
  - All and Floors only: always a rectangle, even when pressing on a wall (starts from the grid tile behind it); no wall hover box. Walls only: press on a wall = wall line erase (the old step 6 behaviour, now only here); elsewhere a rectangle that erases only walls strictly inside it.
  - Changed by user request (2026-12-03): wall line erase used to happen in every mode when pressing on a wall; the user wanted All to always erase both floors and walls. Also by request: in All the rectangle erases walls on its edge too (`Walls.touchesRect` / `positionsInsideRect(..., includeBorder)`); Walls only keeps the step 6 rule (strictly inside).
  - An erase that ends up empty adds no undo entry. The filter isn't saved; resets on plugin reload.
  - Gate passes (103 Lune tests); reviewer and perf-reviewer PASS.
- Untested: brush erase (`Config.EraseMode = "Brush"`, `src/Tools/EraseBrushTool.luau`); now also honours the erase filter.
- `stash@{0}` (made on `refactor/modularity`) holds untested work from before the refactor: wall-erase "click high" fix + doc notes. Expect conflicts in `EraseRectTool.luau` if restored.

## Next
1. Plan the next v1 step with the user (candidates in IDEAS.md) and add it to ROADMAP.md before building.
2. Decide whether to merge `feat/erase-filter` into `main` (push / PR).

## Known issues / gotchas
- Studio only loads a rebuilt plugin after a restart (`rojo build default.project.json --plugin SimsStyledBuilding.rbxm`).
- Corners don't meet cleanly in any mode (corner fixing out of scope).
- No size limit on floor drags; a huge drag freezes Studio for a while.
- Floors from before step 3 (`TileX`/`TileZ`, `Build/Floors`) aren't recognised; delete them.
- Core modules don't require each other (string requires may not work in plugins), so small types/keys are duplicated (`Walls`/`WallData` edge key, `GridSpec`). Tests require `../src/Core/...`; `tests/init.luau` uses `@self/...`.
- Brush in Floors only can't reach a floor behind a wall (uses the first ray hit).
- Walls-only rectangle preview looks the same as All (user asked whether to change it; undecided, in IDEAS.md).
- Perf (pre-existing, found by perf-reviewer): `EraseRectTool` calls `rectTargets` on every mouse move even when the tile hasn't changed, and builds ~2500 floor targets for a 50×50 drag just for the preview [MED]; `Eraser.raycastTarget` creates new `RaycastParams` every move [LOW].

## Decisions
- One output folder `Workspace/Build`; parts identified by attributes: floors `Kind/MinX/MinZ/MaxX/MaxZ`; walls `Kind/Axis/Line/From/To/Offset` (old `Side` → `Offset = -Side`; none → Centered).
- Data kept per tile / edge; `BuildStore` rebuilds it from parts on load and watches the folder (Delete, Ctrl+Z/Y, reopen stay in sync). Each placement / erase = one ChangeHistory step; erased parts are unparented so undo restores them.
- Floor / Wall / rectangle-erase use the ray hit on the grid plane; wall erase uses a raycast against `Workspace/Build`.
- Wall bottom on the grid plane (through the floor). Alignment decided at placement, never re-aligned.
- InnerEdge, wall line erase and rectangle erase were added or chosen by the user during v0; brush kept behind Config for a later UI toggle (IDEAS.md).
- Erase filter: one owner (`Studio/Eraser`) shared by the erase tools; not persisted (saving it is in IDEAS.md). No change to part attributes or saved data.
- Docs: ROADMAP.md (plans), TESTING.md (checks only), HANDOFF.md (state), IDEAS.md (later). StyLua: tabs, 120 cols, LF.
