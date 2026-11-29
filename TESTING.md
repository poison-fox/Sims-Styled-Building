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
_Not built yet._

## Step 3: Floor tool
_Not built yet._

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
