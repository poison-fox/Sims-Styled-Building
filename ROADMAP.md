# Roadmap

What each upcoming step will build. The manual Studio checks for each step are in `TESTING.md`.
When a step is built, shrink its section to a short "Built as planned" or "Changed: …" note and record any decisions in `HANDOFF.md`.

## Steps 1–4
Built. See `CLAUDE.md` for the spec and `HANDOFF.md` for decisions.

## Step 5: EdgeAligned mode
Built as planned. Toggle starts from `Config.AlignmentMode`.

## Step 5b: InnerEdge mode (added by request)
Built and tested.
- Third alignment mode: like EdgeAligned but the wall shifts **into** the floor (outer face flush with the floor edge). Same centered fallbacks.
- Panel toggle cycles **Align: Centered → Align: Outer Edge → Align: Inner Edge**.
- Walls now store `Offset` (shift direction: +1 / -1 / 0) instead of `Side`. Step 5 walls (`Side`) load as `Offset = -Side`; step 4 walls (neither) load as Centered.

## Step 6: Erase tool
Changed (user requests): press on a **wall** to erase along that wall only (floors untouched, snaps like the Wall tool); press elsewhere for **rectangle** erase. Drag a rectangle of tiles; release erases floor tiles inside it and wall segments strictly inside it (border walls kept). Red preview: the rectangle plus a box on each wall segment that will go. The brush version is kept behind `Config.EraseMode = "Brush"` (untested; UI choice in IDEAS.md). Removed parts are unparented so Ctrl+Z restores them. Tested.

## Step 7: Duplicate skipping + warnings
- Skipping already works (steps 3–4); `placeFloors` / `placeWalls` return what was skipped.
- `Core` (pure, Lune-tested): build the warning text from the skipped count (singular / plural, floors vs walls).
- `warn()` in the Output window, e.g. `Sims Build: skipped 4 tiles that already have a floor` / `skipped 2 wall segments that already have a wall`.
- `UI/Panel`: a status line at the bottom of the panel showing the same message; clears after a few seconds (duration in Config).
- A drag that is entirely duplicates places nothing and still warns; a drag with no duplicates shows nothing.

## After step 7: v0 wrap-up
- Run the "v0 done" checklist in `TESTING.md`.
- Update HANDOFF.md (done / next / known bugs / decisions) and README.md (status, how to build and install the plugin).
- Out of scope throughout (goes to IDEAS.md if requested): an undo system beyond Studio's Ctrl+Z, corner fixing, wall re-alignment, choosing the output folder.
