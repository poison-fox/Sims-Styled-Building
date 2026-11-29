# Roadmap

What each upcoming step will build. The manual Studio checks for each step are in `TESTING.md`.
When a step is built, shrink its section to a short "Built as planned" or "Changed: …" note and record any decisions in `HANDOFF.md`.

## Steps 1–4
Built. See `CLAUDE.md` for the spec and `HANDOFF.md` for decisions.

## Step 5: EdgeAligned mode
- `Config.AlignmentMode` (`"Centered"` | `"EdgeAligned"`, default Centered).
- Panel: a toggle button under Floor / Wall labelled **Align: Centered** / **Align: Edge**.
- `Core/Walls` (pure, Lune-tested): floor-side detection per edge.
  - X edge at (x, z) touches tiles (x, z−1) and (x, z); Z edge at (x, z) touches tiles (x−1, z) and (x, z).
  - Each edge gets a side: `+`, `−`, or `center` (floor on neither or both sides → Centered).
  - Wall is offset half its thickness **away from the floor**, so its inner face is flush with the floor edge.
  - Runs are split where the side changes, so one drag can become several correctly-aligned parts.
- Wall parts get a `Side` attribute so positions and data survive reloading the place.
- Wall preview shows the aligned position live while dragging.
- Alignment is decided at placement; existing walls are never re-aligned (mode switch or later floors don't move them). Optional re-alignment is in IDEAS.md.
- Not included: corner fixing (corners in Edge mode won't meet perfectly).

## Step 6: Erase tool
- Panel: an **Erase** button (one active tool at a time, like Floor / Wall).
- `Tools/EraseTool`: raycast against `Workspace/Build` only (preview parts are never hit).
  - Hovering a floor: a red preview box over the **one tile** under the mouse.
  - Hovering a wall: a red preview box over the **one 4-stud edge segment** under the mouse.
- Clicking erases just that tile / segment:
  - Floor: the clicked part is removed and its remaining tiles are re-merged into rectangles (e.g. 3×3 minus middle → 4-part ring).
  - Wall: the clicked part is removed and its remaining edges become separate runs on each side of the gap, keeping their original alignment (`Side`).
- Each erase is one Ctrl+Z step; data stays in sync through the existing folder watcher.
- `Core` (pure, Lune-tested): "which tile / edge did the hit point land on" and "what's left of a rect / run after removing one piece".
- Not included: drag-to-erase an area.

## Step 7: Duplicate skipping + warnings
- Skipping already works (steps 3–4); `placeFloors` / `placeWalls` return what was skipped.
- `Core` (pure, Lune-tested): build the warning text from the skipped count (singular / plural, floors vs walls).
- `warn()` in the Output window, e.g. `Sims Build: skipped 4 tiles that already have a floor` / `skipped 2 wall segments that already have a wall`.
- `UI/Panel`: a status line at the bottom of the panel showing the same message; clears after a few seconds (duration in Config).
- A drag that is entirely duplicates places nothing and still warns; a drag with no duplicates shows nothing.

## After step 7: v0 wrap-up
- Run the "v0 done" checklist in `TESTING.md`.
- Update HANDOFF.md (done / next / known bugs / decisions) and README.md (status, how to build and install the plugin).
- Out of scope throughout (goes to IDEAS.md if requested): undo beyond Studio's Ctrl+Z, corner fixing, wall re-alignment, choosing the output folder.
