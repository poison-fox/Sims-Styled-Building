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
Built as planned and tested. Text from `Core/Warnings` (prefix `Config.WarningPrefix`); panel status line clears after `Config.StatusSeconds`; erasing never warns.

## After step 7: v0 wrap-up
Done 2026-11-29: "v0 done" checklist passed, docs updated. v0 is complete.

## Next version (v1)
Further candidates are in `IDEAS.md` (choose output folder, optional wall re-alignment, erase style toggle). Still out of scope: corner fixing, doors/windows, rooms, paint, multiple stories, roofs, stairs.

## Step 8: Erase filter (requested 2026-12-03)
Changed: pressing on a wall starts a wall line erase only in **Walls only**; in All and Floors only every press starts a rectangle (All always erases floors and walls). In All the rectangle also erases walls on its edge (Walls only still keeps them). Tested in Studio. Panel button under Align cycles **Erase: All → Walls only → Floors only**, starting from `Config.EraseFilter`. The experimental brush honours it too (limitation: in Floors only a wall in front of a floor hides that floor). The filter isn't saved; it resets on plugin reload.
