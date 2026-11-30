# Ideas (out of v0 scope)

Requests that are outside the v0 scope in CLAUDE.md go here instead of being built.

- **Choose the output folder** (requested 2026-11-29): let the user pick where built parts go (any folder/model in the place) instead of the fixed `Workspace/Build`. v0 keeps one fixed folder, named by `Config.BuildFolderName`.
- **Optional wall re-alignment** (requested 2026-11-29): a Config option to choose whether existing walls re-align automatically when floors next to them change or the alignment mode is switched. v0: walls keep the alignment they were placed with, never re-aligned.
- **Choose the erase style freely** (requested 2026-11-29): switch between **rectangle** erase (v0 default) and **brush** erase (hold and sweep; every tile / wall segment passed over is erased on release) from the panel. The brush is already written (`src/Tools/EraseBrushTool.luau`) and selectable with `Config.EraseMode = "Brush"`, but hasn't been tested in Studio.
