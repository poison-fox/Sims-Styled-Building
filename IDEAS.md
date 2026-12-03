# Ideas (out of v0 scope)

Requests that are outside the v0 scope in CLAUDE.md go here instead of being built.

- **Choose the output folder** (requested 2026-11-29): let the user pick where built parts go (any folder/model in the place) instead of the fixed `Workspace/Build`. v0 keeps one fixed folder, named by `Config.BuildFolderName`.
- **Optional wall re-alignment** (requested 2026-11-29): a Config option to choose whether existing walls re-align automatically when floors next to them change or the alignment mode is switched. v0: walls keep the alignment they were placed with, never re-aligned.
- **Choose the erase style freely** (requested 2026-11-29): switch between **rectangle** erase (v0 default) and **brush** erase (hold and sweep; every tile / wall segment passed over is erased on release) from the panel. The brush is already written (`src/Tools/EraseBrushTool.luau`) and selectable with `Config.EraseMode = "Brush"`, but hasn't been tested in Studio.
- **Remember the erase filter between sessions** (requested 2026-12-03): save the Erase: All / Walls only / Floors only choice with `plugin:SetSetting` so it survives a plugin reload. Step 8 resets it to `Config.EraseFilter`.
- **Brush in Floors only reaches floors behind walls** (noted 2026-12-03): the brush uses the first ray hit, so a wall in front of a floor hides it. Could ignore walls in the raycast when the filter is Floors only.
- **Distinct Walls-only rectangle preview** (noted 2026-12-03): in Walls only the rectangle outline looks the same as in All; the user asked whether it should look different (undecided).
