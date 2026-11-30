# Sims/Bloxburg-style Build Plugin — v0

Roblox Studio plugin for building walls and floors on a grid. Built with Rojo, written in Luau.

## Rules for Claude Code
- Build ONLY what is in the v0 scope below. Out-of-scope requests go to IDEAS.md, not into code.
- Work one build step at a time. Stop after each step so the user can test in Studio.
- If something is ambiguous, ask instead of guessing.
- All tunable values (tile size, grid origin, part sizes, colors, materials, alignment mode, folder name) live in `src/Config.luau`.
- Store floors and walls as simple data (tile / edge coordinates) and generate parts from that data. Parts carry attributes so the data can be rebuilt from the place.
- Use `--!strict` where practical.
- `src` layout:
  - `init.server.luau` (entry), `Config.luau`
  - `Core/`: pure logic (grid math, tile/edge data, merging, wall alignment, duplicate detection). No Roblox APIs, no requires between Core modules, so Lune can test it.
  - `Studio/` (parts, data sync, previews), `Tools/` (one module per tool), `UI/` (panel).

## Tooling
- Tools are pinned in `rokit.toml`; `selene.toml` and `stylua.toml` are set up.
- **Build plugin:** `rojo build default.project.json --plugin SimsStyledBuilding.rbxm`, then the user restarts Studio.
- **Gate:** `selene src && stylua --check src tests && lune run tests`
  - Run `stylua src tests` before the gate. A step is only done when the gate passes.
  - Lune tests live in `tests/` (`init.luau` runs every `*Spec.luau`). Add or update tests for every Core change.
  - `tests/RequiresSpec` checks every `require(script...)` path in `src` resolves.
- Studio-only code (plugin, mouse, parts) is tested manually by the user. The Roblox Studio MCP can read the Output window.

## Workflow
- **Git:** after the user confirms a step works in Studio, commit with a short message like `step 3: floor tool`. Never commit untested work unless asked.
- **ROADMAP.md:** what each upcoming step will build, agreed with the user. Read it before starting a step; when built, shrink its section to "Built as planned" / "Changed: …".
- **TESTING.md:** manual Studio checklist per step. Add or update the checks when building a step, and tell the user which to run.
- **HANDOFF.md:** read at the start of every session; update at the end of a session or when asked (done, next, known bugs, decisions).
- **IDEAS.md:** out-of-scope requests, with the date.

## v0 scope

### Grid
- Fixed grid, default 4-stud tiles, at a fixed origin (values in Config).

### Floors (tile-based)
- Floor tool: click and drag a rectangle of tiles; a translucent preview shows the area.
- Release to place floors (default 1 stud thick). New tiles are merged into as few rectangles as practical (greedy), one part per rectangle; existing parts are never re-merged.

### Walls (edge-based)
- Wall tool: click a grid vertex and drag; a translucent preview of the wall follows the mouse.
- Axis-aligned only (no diagonals). Each straight run of new edges is one part (split around existing walls).
- Defaults: 12 studs tall, 0.5 thick. Bottom on the grid plane (`Grid.originY + WallBaseOffset`), so walls pass through the floor thickness.
- Alignment mode: `Centered` | `EdgeAligned` (outer edge) | `InnerEdge`, cycled with one panel toggle.
  - Centered: wall centered on the edge line, straddling both tiles.
  - EdgeAligned (outer): offset perpendicular to the edge by half its thickness, away from the floor, so its inner face is flush with the floor boundary.
  - InnerEdge: same offset but into the floor, so its outer face is flush with the floor boundary.
  - In both edge modes: no floor on either side, or floor on both sides → Centered.
  - Alignment is decided at placement; existing walls are never re-aligned.

### Duplicates
- Tiles / edges that already have a floor / wall are skipped.
- The user is warned with `warn()` in Output **and** a panel status line that clears after a few seconds.

### Erase
- Press on a **wall**: drag along that wall (snapping like the Wall tool); release erases only those wall segments, never floors. A click erases one segment.
- Press anywhere else: drag a rectangle of tiles (a click = one tile). Release erases the floor tiles inside it and the wall segments **strictly inside** it; walls on its border are kept (so a room's floor can be cleared without losing its walls). The rest of each affected part is regenerated (floors re-merged, walls split into runs, alignment kept). One undo step per drag.
- A brush style exists in code behind `Config.EraseMode = "Brush"` (untested); choosing between them in the UI is in IDEAS.md.

### UI
- Toolbar button opens a dock panel with Floor, Wall, Erase tool buttons and the alignment mode toggle.

### Output
- All parts go in one folder, `Workspace/Build` (no subfolders), identified by attributes (`Kind` plus tile / edge coordinates).

## Out of scope for v0
Custom textures and sizes in the UI, grid customization in the UI, corner fixing, an undo system of our own (Studio's Ctrl+Z must still work), doors/windows, rooms, paint, multiple stories, roofs, stairs, Sims-style bottom bar.

## Build order
1. Rojo project + plugin with toolbar button and empty dock panel.
2. Grid snapping (mouse → tile / vertex) and preview part.
3. Floor tool.
4. Wall tool (Centered mode).
5. EdgeAligned mode with floor-side detection (then InnerEdge, added at the user's request).
6. Erase tool.
7. Duplicate warnings.

## Done when
- You can draw a room with floors and four walls in all three alignment modes.
- Duplicates are skipped with a warning; Erase works.
- No errors in the Output window.
