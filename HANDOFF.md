# HANDOFF — Sims-Styled-Building
_Updated: 2026-11-29 · Milestone: v0, step 6 of 7 built, waiting for Studio test_

Roblox Studio plugin for Sims/Bloxburg-style building (walls + floors on a grid). Rojo + Luau.
Repo: https://github.com/poison-fox/Sims-Styled-Building (public). Spec, rules and gate: `CLAUDE.md`. Upcoming steps: `ROADMAP.md`.

## Done
- Steps 1–5 and 5b committed: toolbar + panel, grid snapping, floor tool, wall tool, EdgeAligned (outer) and InnerEdge modes. `src` reorganised into `Core/ Studio/ Tools/ UI/`.
- **6 commits not pushed yet** (`git push`).
- Step 6 (Erase tool) built as a rectangle (after a brush attempt, kept behind Config), gate passing (72 Lune tests), **uncommitted**. Waiting for the user's Studio test.

## Next
1. User finishes the step 6 checks in TESTING.md → commit `step 6: erase tool` → `git push`.
2. Step 7: duplicate warnings (Output `warn()` + panel status line), per ROADMAP.md.
3. v0 wrap-up: "v0 done" checklist in TESTING.md, README status.

## Known issues / gotchas
- Studio only loads a rebuilt plugin after a restart.
- Corners don't meet cleanly (notches in Centered, gaps/overlaps in the edge modes); corner fixing is out of scope.
- No size limit on floor drags; a huge drag freezes Studio for a while (an optional cap in Config was offered).
- Rectangle erase only removes walls strictly inside it; to remove walls alone, press on the wall and drag along it (wall line erase).
- The brush erase (`Config.EraseMode = "Brush"`) is untested in Studio.
- Floors from before the step 3 merge change (`TileX`/`TileZ` attributes, `Build/Floors`) aren't recognised; delete them.
- Lune requires: `tests/init.luau` uses `@self/...`; specs use `../src/Core/...`. Core modules don't require each other (string requires may not work in Studio plugins), so small types and keys are duplicated (e.g. `Walls` / `WallData` edge key, `GridSpec`).
- Python isn't installed; use the Edit tool or sed, not Python scripts.
- Project lives in OneDrive, and sync can corrupt `.git`. Move it (e.g. `C:\dev\`) if odd git errors appear.
- `gh` CLI not installed. Rokit not installed (`rokit.toml` untested).

## Decisions
- v0 = walls + floors only; Studio-only dev tool.
- One output folder `Workspace/Build`; parts identified by attributes:
  - floors: `Kind = "Floor"`, `MinX/MinZ/MaxX/MaxZ`
  - walls: `Kind = "Wall"`, `Axis/Line/From/To`, `Offset` (+1 / −1 / 0 shift direction). Older walls: `Side` (step 5) loads as `Offset = -Side`; neither (step 4) loads as Centered.
- Floors merged into greedy rectangles per drag; walls one part per straight run with the same offset. Data kept per tile / edge.
- `BuildStore` rebuilds data from parts on load and watches the folder, so Delete, Ctrl+Z, Ctrl+Y, erase and reopening the place stay in sync. Each placement / erase is one ChangeHistory step.
- Mouse position = ray hit on the grid plane (Y = originY) for Floor / Wall; Erase raycasts against `Workspace/Build` only.
- Wall bottom at the grid plane (through the floor).
- Alignment modes: Centered, EdgeAligned (outer, away from the floor), InnerEdge (into the floor; added by user request). One panel toggle cycles them. Decided at placement, never re-aligned (optional re-align is in IDEAS.md).
- Erase: press on a wall = wall line erase (walls only); else rectangle (user chose it over brush): floor tiles inside + walls strictly inside, border walls kept; brush kept behind Config for a later UI choice; the rest is rebuilt (floors re-merged, walls split, offset kept). Erased part is unparented, not destroyed, so undo restores it.
- Duplicate warnings (step 7): Output `warn()` + panel status line.
- Docs: ROADMAP.md (plans), TESTING.md (checks only), HANDOFF.md (state), IDEAS.md (later).
- StyLua style: tabs, 120 columns, double quotes, LF.
