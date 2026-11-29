# Manual Studio Test Checklist

Lune can't run Studio APIs, so check these by hand in a separate test place (.rbxl).
Checks for each step are added when that step is built. Watch the Output window for errors during every check.

## Step 1: Rojo project + toolbar button + dock panel
Build: `rojo build default.project.json --plugin SimsStyledBuilding.rbxm`, then restart Studio (or reopen the place).
- [x] Plugins tab shows a **Sims Build** toolbar with a **Build** button.
- [x] Clicking **Build** opens an empty dock panel titled **Sims Build** (docked right by default).
- [x] Clicking **Build** again closes it; the button is highlighted only while the panel is open.
- [x] Closing the panel with its own X un-highlights the button.
- [x] No errors from the plugin in the Output window.

## Step 2: Grid snapping + preview part
Rebuild the plugin, restart Studio. Preview is active while the panel is open (moves under the Floor tool in step 3).
- [x] With the panel open, moving the mouse over the viewport shows a translucent blue 4×4×1 tile that snaps tile-by-tile (no smooth sliding).
- [x] A small blue ball sits on the grid corner nearest the mouse.
- [x] Alignment: add a Part sized 4, 1, 4 at Position 2, 0.5, 2. Hovering over it, the preview tile overlaps it exactly, and the ball lands on its corners.
- [x] Pointing the mouse at the sky hides the preview; pointing back at the ground shows it again.
- [x] Closing the panel removes the preview; reopening brings it back.
- [x] Selecting a Studio tool (e.g. Move) while the panel is open hides the preview without errors.
- [x] Preview parts don't appear in Workspace in the Explorer and aren't saved with the place.
- [x] No errors in the Output window.

## Step 3: Floor tool
Rebuild the plugin, restart Studio, open the panel.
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
_Not built yet._

## Step 5: EdgeAligned mode
_Not built yet._

## Step 6: Erase tool
_Not built yet._

## Step 7: Duplicate skipping + warnings
_Not built yet._

## v0 done
- [ ] Draw a room with floors and four walls in Centered mode.
- [ ] Draw a room with floors and four walls in EdgeAligned mode.
- [ ] Duplicate floors and walls are skipped with a warning.
- [ ] Erase removes walls and floors.
- [ ] No errors in the Output window.
