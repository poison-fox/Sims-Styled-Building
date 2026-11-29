# Sims/Bloxburg-style Build Plugin — v0

Roblox Studio plugin for building walls and floors on a grid. Built with Rojo, written in Luau.

## Rules for Claude Code
- Build ONLY what is in the v0 scope below. Do not add out-of-scope features.
- Work one build step at a time. Stop after each step so the user can test in Studio.
- Put all tunable values (tile size, grid origin, part sizes, colors, materials, alignment mode) in one config module (`src/Config.luau`).
- Store walls and floors as simple data (tile/edge coordinates) and generate parts from that data, so later versions can add features without a rewrite.
- Use `--!strict` where practical.
- If something is ambiguous, ask instead of guessing.

## Tooling (installed)
- **Selene** (lint): `selene src` — must pass with no errors. Add `selene.toml` with `std = "roblox"`.
- **StyLua** (format): `stylua src tests` — run before finishing each step. Add `stylua.toml`.
- **Lune** (tests): `lune run tests` — tests live in `tests/`.
  - Keep pure logic (grid snapping math, tile/edge coordinates, wall alignment/offset, duplicate detection) in modules with NO Roblox Studio API calls, so Lune can test them.
  - Lune can't run Studio APIs (plugin, mouse, Selection, etc.); those parts are tested manually by the user in Studio.
  - Add or update tests for every pure-logic change.
- **Gate:** `selene src && stylua --check src tests && lune run tests`
- A step is only done when Selene passes, StyLua has been run, and all Lune tests pass.

## Workflow
- **Git:** after the user confirms a step works in Studio, commit with a short message like `step 3: floor tool`. Never commit untested work unless asked.
- **TESTING.md:** keep a manual Studio checklist. For each step, add the checks the user should run (e.g. "draw a 3×3 floor; walls in both modes; erase one wall"). Tell the user which checks to run when a step is finished.
- **HANDOFF.md:** at the end of each session or when asked, update it with: what's done, what's next, known bugs, and any decisions made. Read it at the start of every session.
- **IDEAS.md:** if the user asks for something out of v0 scope, don't build it — add it to IDEAS.md and say so.

## v0 scope

### Grid
- Fixed grid, default 4-stud tiles, at a fixed origin (values in Config).

### Floors (grid-based)
- Floor tool: click and drag a rectangle of tiles; a translucent preview shows the area.
- Release to place floor parts (default 1 stud thick). New tiles are merged into as few rectangles as practical (greedy), one part per rectangle; a full rectangle drag = 1 part. Existing parts are never re-merged. Data is still stored per tile.
- Tiles that already have a floor are skipped, and the user gets a warning.

### Walls (edge-based)
- Wall tool: click a grid vertex and drag; a translucent preview of the wall follows the mouse.
- Axis-aligned only (no diagonals). Release to place one wall part per edge segment.
- Defaults: 12 studs tall, 0.5 studs thick.
- Edges that already have a wall are skipped, and the user gets a warning.
- Alignment mode setting: `Centered` | `EdgeAligned`
  - Centered: wall centered on the edge line, straddling both tiles.
  - EdgeAligned: wall offset perpendicular to the edge by half its thickness so its inner face is flush with the floor boundary.
    - Inner side = the side that has a floor tile.
    - If neither side has a floor: place the wall Centered.
    - If both sides have a floor: place the wall Centered.

### Erase
- Erase tool: click a wall or floor part to delete it (and remove it from the data).

### UI
- Toolbar button opens a dock panel with: Floor, Wall, Erase tool buttons and the alignment mode toggle.

### Output
- All parts (floors and walls) go in one folder: `Workspace/Build` (no subfolders). Parts are identified by attributes (`Kind`, tile coordinates).

## Out of scope for v0
Custom textures and sizes in the UI, grid customization in the UI, corner fixing, undo, doors/windows, rooms, paint, multiple stories, roofs, stairs, Sims-style bottom bar.

## Build order
1. Rojo project + plugin with toolbar button and empty dock panel.
2. Grid snapping (mouse raycast → tile / vertex) and preview part.
3. Floor tool.
4. Wall tool (Centered mode).
5. EdgeAligned mode with floor-side detection.
6. Erase tool.
7. Duplicate skipping + warnings.

## Done when
- You can draw a room with floors and four walls in both alignment modes.
- Duplicates are skipped with a warning; Erase works.
- No errors in the Output window.
