# Manual Studio Test Checklist

Lune can't run Studio APIs, so check these by hand in a separate test place (.rbxl).
Checks are written when a step is planned or built; checks for earlier steps describe the plugin as it was then.
Before each step: rebuild (`rojo build default.project.json --plugin SimsStyledBuilding.rbxm`), restart Studio, open the panel. Watch the Output window for errors during every check.

## Step 1: Rojo project + toolbar button + dock panel
- [x] Plugins tab shows a **Sims Build** toolbar with a **Build** button.
- [x] Clicking **Build** opens an empty dock panel titled **Sims Build** (docked right by default).
- [x] Clicking **Build** again closes it; the button is highlighted only while the panel is open.
- [x] Closing the panel with its own X un-highlights the button.
- [x] No errors from the plugin in the Output window.

## Step 2: Grid snapping + preview part
Preview was active while the panel is open (moved under the Floor tool in step 3).
- [x] With the panel open, moving the mouse over the viewport shows a translucent blue 4×4×1 tile that snaps tile-by-tile (no smooth sliding).
- [x] A small blue ball sits on the grid corner nearest the mouse.
- [x] Alignment: add a Part sized 4, 1, 4 at Position 2, 0.5, 2. Hovering over it, the preview tile overlaps it exactly, and the ball lands on its corners.
- [x] Pointing the mouse at the sky hides the preview; pointing back at the ground shows it again.
- [x] Closing the panel removes the preview; reopening brings it back.
- [x] Selecting a Studio tool (e.g. Move) while the panel is open hides the preview without errors.
- [x] Preview parts don't appear in Workspace in the Explorer and aren't saved with the place.
- [x] No errors in the Output window.

## Step 3: Floor tool
- [x] Panel shows a **Floor** button. Moving the mouse before clicking it shows no preview.
- [x] Click **Floor**: the button highlights, and a translucent blue tile follows the mouse.
- [x] Click **Floor** again: tool turns off, preview disappears.
- [x] Click-drag a 3×3 area: the preview stretches over the whole rectangle while dragging.
- [x] Release: **one** grey 12×1×12 part named `Floor` appears directly in `Workspace/Build` (the folder is created automatically; no subfolders).
- [x] Drag in each of the four directions (e.g. bottom-right to top-left): works the same.
- [x] A single click (no drag) places one 4×1×4 tile.
- [x] Overlap: start a drag on the middle tile of the 3×3 and end it one tile past the opposite corner (another 3×3, overlapping 2×2). Only the 5 new tiles get parts, as **2** parts (an L), with nothing stacked on the old floor. No warning yet; that comes in step 7.
- [x] Ctrl+Z removes the last placement; Ctrl+Y brings it back. Then drag over the same area: no duplicates.
- [x] Delete a floor part by hand in Explorer, then drag over its spot: a floor is placed there again.
- [x] Save, close and reopen the place, then drag over existing floors: no duplicates.
- [x] Picking a Studio tool (e.g. Move) turns the Floor tool off (button un-highlights).
- [x] Closing the panel turns the Floor tool off.
- [x] Panel looks right in both light and dark Studio theme.
- [x] No errors in the Output window.

## Step 4: Wall tool (Centered)
Floors from step 3 should still be recognised.
- [x] Panel shows **Floor** and **Wall** buttons; only the active one is highlighted. Switching between them hides the other tool's preview.
- [x] Wall tool on: a small blue ball snaps to the grid corner nearest the mouse.
- [x] Click a corner and drag along X: a translucent 12-stud-tall wall preview stretches from the start corner, snapping corner by corner.
- [x] Drag diagonally: the preview stays straight along whichever axis you've moved further.
- [x] Release: **one** off-white `Wall` part appears directly in `Workspace/Build`, 0.5 studs thick, 12 tall, length = corners × 4.
- [x] Centered: the wall straddles the grid line (half its thickness on each side), bottom at Y = 0.
- [x] Same along Z, and dragging backwards (right-to-left) works the same.
- [x] A click without dragging places nothing.
- [x] Draw a 3×3 floor, then four walls around its edges: a closed room (small notches at the corners are expected; corner fixing is out of scope).
- [x] Drag a longer wall over an existing one: only the new stretches are placed (one part per side of the old wall), no stacked duplicates. No warning yet; that comes in step 7.
- [x] Ctrl+Z / Ctrl+Y undo and redo a wall; then draw over the same edges: no duplicates.
- [x] Delete a wall in Explorer, then draw over its edges: the wall is placed again.
- [x] Save, close and reopen the place, then draw over existing walls: no duplicates.
- [x] Picking a Studio tool or closing the panel turns the Wall tool off.
- [x] No errors in the Output window.

## Step 5: EdgeAligned mode
_Built and tested._

- [x] Panel shows an **Align: Centered / Align: Edge** toggle under Floor and Wall; clicking switches the label.
- [x] Edge mode, 3×3 floor, wall along one of its edges: the wall sits just **outside** the floor, inner face flush with the floor edge (no overlap with the floor).
- [x] Edge mode, all four sides of the 3×3: each wall is pushed outward (away from the floor).
- [x] Edge mode, wall with no floor on either side: placed Centered.
- [x] Edge mode, wall between two floors (floor on both sides): placed Centered.
- [x] Edge mode, one drag along the edge of an L-shaped floor: splits into several parts where the floor side changes; each part aligned correctly.
- [x] Preview shows the aligned position live while dragging.
- [x] Switching mode doesn't move existing walls; adding a floor next to an existing wall doesn't move it.
- [x] Save, close and reopen: walls keep their positions and duplicates are still skipped.
- [x] Centered mode still works as in step 4.
- [x] No errors in the Output window.

## Step 5b: InnerEdge mode
_Built and tested._
- [x] The align toggle cycles **Align: Centered → Align: Outer Edge → Align: Inner Edge → Align: Centered**.
- [x] Inner Edge, 3×3 floor, walls on all four sides: each wall sits just **inside** the floor, its outer face flush with the floor edge (wall overlaps the floor by its thickness, never sticks out).
- [x] Inner Edge, wall with no floor on either side, and wall between two floors: placed Centered.
- [x] Inner Edge, one drag along the edge of an L-shaped floor: splits where the floor side changes; each part inside its floor.
- [x] Preview shows the inner position live while dragging.
- [x] Outer Edge still places walls outside the floor exactly as in step 5.
- [x] Walls placed in step 5 (Outer Edge) and step 4 (Centered) keep their positions after reopening the place, and drawing over them still skips them.
- [x] Switching mode never moves existing walls.
- [x] No errors in the Output window.

## Step 6: Erase tool
_Built and tested._

- [x] Panel shows an **Erase** button; only one tool is active at a time.
Erase (`Config.EraseMode = "Rectangle"`, the default): press on a **wall** to erase along that wall only; press anywhere else to drag a **rectangle**.
- [x] Erase on, not dragging, mouse over floor or ground: a red tile follows the mouse on the grid, like the Floor tool's preview.
- [x] Click (no drag) the middle tile of a 3×3 floor: only that tile disappears; the rest stays as merged parts (a ring = 4 parts) with no gaps or overlaps.
- [x] Click a corner tile of a 3×3: only that tile goes; the rest is re-merged (2 parts).
- [x] Click a single-tile floor: the part is removed entirely.
- [x] Partial floor erase: place a 4×4 floor. With Erase on, press on its corner tile and drag to the tile diagonally next to it (one across, one in), then release.
  - While dragging, a red box grows from the tile you pressed on to the tile under the mouse, snapping tile by tile (here it covers 2×2 tiles).
  - On release, exactly the tiles under the red box disappear (a 2×2 hole in the corner). The other 12 tiles stay, with no gaps or overlaps (rebuilt as a few parts).
- [x] Room test: a 3×3 floor with four walls around it. Drag exactly over the 3×3: the floor goes, **all four walls stay** (they're on the border).
- [x] Wall inside: draw a wall across the middle of a floor (e.g. along z = 4 through a 3×3 at 0..12). Drag a rectangle that covers tiles on both sides of it: while dragging, that wall's segments show red boxes; on release they go, along with the floor tiles.
- [x] Partial wall: a rectangle covering only part of an inner wall erases only those segments; the rest of the wall stays, same alignment (check in every mode).
- [x] **Wall erase (no floor touched):** hover a wall: a red box sits on just the 4-stud segment under the mouse (no red tile). Click it: only that segment goes; the floor under / next to it stays.
- [x] Press on a wall and drag along it: red boxes grow segment by segment from the pressed one to the one under the mouse (like the Wall tool). Release: exactly those segments go, the rest of the wall stays with the same alignment, and no floor is erased.
- [x] Wall drag past the end of the wall, or across a gap into another wall on the same line: only existing wall segments on that line are erased.
- [x] Wall erase works in all three alignment modes (Centered, Outer Edge, Inner Edge), including Inner Edge walls standing on the floor.
- [x] Pressing on a floor or empty ground still starts a rectangle erase.
- [x] Dragging a rectangle over empty ground does nothing (no errors).
- [x] After erasing, drawing over the gap places a new floor / wall there (data was updated).
- [x] Each drag is one Ctrl+Z step: Ctrl+Z restores all the original part(s) exactly; drawing over them then skips them as duplicates.
- [x] Picking a Studio tool or closing the panel mid-drag cancels it (nothing erased) and removes the red previews.
- [x] No errors in the Output window.

## Step 7: Duplicate skipping + warnings
_Built and tested._

- [x] Drag a floor partly over an existing one: new tiles placed, and Output shows a warning like `Sims Build: skipped 4 tiles that already have a floor`.
- [x] Drag a floor entirely over existing floor: nothing placed, warning shown.
- [x] Same for walls: partial overlap places new edges and warns with the skipped edge count; full overlap places nothing and warns.
- [x] A drag with no duplicates shows no warning.
- [x] The same message appears in a status line at the bottom of the panel and clears after a few seconds.
- [x] No errors in the Output window (warnings only).

## v0 done
- [x] Draw a room with floors and four walls in Centered mode.
- [x] Draw a room with floors and four walls in EdgeAligned (outer) mode.
- [x] Draw a room with floors and four walls in InnerEdge mode.
- [x] Duplicate floors and walls are skipped with a warning.
- [x] Erase removes single floor tiles and wall segments, re-merging what is left.
- [x] No errors in the Output window.

## Step 8: Erase filter
Lune already covers the filter cycle, Config fallback, which pieces each filter keeps, and which wall segments touch a rectangle. These checks cover what Lune can't: the panel wiring, previews matching the erase, mouse handling, undo and the place.

Setup ("the room"): Align **Centered**. One Floor drag over tiles x 0..4, z 0..4 (world 0..20): 1 `Floor` part (MinX 0, MinZ 0, MaxX 4, MaxZ 4). Four border walls along x = 0, x = 20, z = 0, z = 20 (one drag each, 5 segments). Inner wall **A** along z = 8, x 0..20 (`Axis` X, `Line` 2, `From` 0, `To` 4); inner wall **B** along x = 12, z 0..20 (`Axis` Z, `Line` 3, `From` 0, `To` 4). `Workspace/Build`: 1 `Floor` + 6 `Wall`. Erase tool on. Ctrl+Z back to the room after each check.

- [x] **1. Button wiring.** The panel shows **Erase: All** directly under the Align button. Click it 3 times: **Erase: Walls only → Erase: Floors only → Erase: All**. Then select the Floor tool and click the button once: the label changes, the blue floor preview is unaffected, and a 2×2 floor drag still builds 1 `Floor` part (Ctrl+Z it).
- [x] **2. All: hover = erase, smallest case.** Hover (no click) tile (1, 1): red tile + 1 red box on A's segment 1. Hover corner tile (0, 0): red tile + 2 red boxes (wall x = 0 and wall z = 0, segment 0). Click (0, 0): exactly those go: the x = 0 and z = 0 walls are now `From` 1 `To` 4; the floor covers the other 24 tiles; A and B unchanged.
- [x] **3. All: press on a wall, whole room, undo/redo.** Hover over wall A itself: the preview is the ground tile under the mouse plus its edge walls (not a single box on A). Press on A's middle and drag to cover x 0..4, z 0..4: red boxes on all 30 wall segments. Release: `Workspace/Build` is empty. Ctrl+Z: 1 `Floor` + 6 `Wall` with the original attributes. Ctrl+Y: empty again.
- [x] **4. All: edge of the rectangle, all 4 directions.** Drag over tiles x 0..1, z 0..1, once from each corner (↘ ↙ ↗ ↖, Ctrl+Z between). Each time: A, wall x = 0 and wall z = 0 each become `From` 2 `To` 4; B (one line past the edge) and the walls x = 20, z = 20 are unchanged; the floor covers the other 21 tiles. 6 `Wall` parts.
- [x] **5. Walls only: border kept, floor untouched.** Drag over x 0..4, z 0..4: red boxes on A and B only (10), none on the border walls. Release: 1 `Floor` + 4 `Wall`; the `Floor` part is the same instance (not rebuilt), still MinX 0, MinZ 0, MaxX 4, MaxZ 4.
- [x] **6. Walls only: wall line erase.** Hover A: 1 red box on the hovered segment. Press on B at z ≈ 2 and drag along it to z ≈ 18: B's boxes grow segment by segment. Release: B gone (5 `Wall` parts), floor untouched.
- [x] **7. Walls only: nothing to erase = no undo entry.** Hover tile (0, 0): red tile, no wall box. Click it: nothing changes (1 `Floor` + 6 `Wall`). Ctrl+Z undoes the action before it (e.g. removes the last wall you drew), not an "Erase".
- [x] **8. Floors only: walls ignored.** Hover over wall A: no red wall box. Press on A's middle and drag over x 0..4, z 0..4: no wall boxes at any point. Release: 0 `Floor` parts; all 6 `Wall` parts keep the same `Axis`/`Line`/`From`/`To`/`Offset` and positions.
- [x] **9. Overlap with other alignments.** Draw a 3×3 room with **Inner Edge** walls (standing on the floor). Floors only, drag over its whole floor: the floor goes, the walls stay exactly where they were. Ctrl+Z, switch to **All**, click its corner tile: the tile and the 2 wall segments along it go; the rest of each wall keeps `Offset` and position.
- [x] **10. Abuse mid-drag.** All, drag over the room, then close the panel before releasing: nothing erased, every red preview gone; reopen the panel: still **Erase: All**. Walls only, press on A and drag, then select Studio's Move tool before releasing: nothing erased, previews gone. If you can click the filter button mid-drag (Studio may end the drag when the mouse leaves the viewport; if so write "not reachable"): the release erases only what the label shown at release allows.
- [x] **11. Undo chain + toggle is not an undo step.** In a row: Walls only drag x 0..1, z 0..4 (A becomes `From` 2 `To` 4); Floors only click (4, 4); All click (2, 2). Click the filter button twice. Ctrl+Z ×3: back to 1 `Floor` + 6 `Wall` (the button clicks are not undone and the label stays put). Ctrl+Y ×3 redoes all three.
- [x] **12. Persistence.** Set the filter to **Walls only**, erase A with a line drag, save, close and reopen the place: the button reads **Erase: All** (Config start), A is still gone, Ctrl+Z history is empty. Open a place built before step 8 (walls from steps 4–7): All click on a tile next to an old wall erases the tile and that segment.
- [x] **13. Hand deletion.** Delete wall A in the Explorer, then All hover tile (1, 1): red tile only, no box where A was. Delete the whole `Workspace/Build` folder, then hover and click in each filter: no preview boxes, nothing happens.
- [x] **14. Stress.** One 50×50 floor drag plus 10 inner walls of 50 segments (5 along X, 5 along Z). All: sweep the hover across the floor and drag a full 50×50 rectangle: the preview keeps up with the mouse without visible stutter; the release empties `Workspace/Build` in one step; one Ctrl+Z restores everything.

The brush (`Config.EraseMode = "Brush"`) follows the filter too but is still untested; it isn't checked here.
