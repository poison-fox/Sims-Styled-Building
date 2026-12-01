# Sims-Styled-Building

A Roblox Studio plugin for building walls and floors on a grid, in the style of The Sims / Bloxburg. Built with Rojo and written in Luau.

**Status:** v0 complete: floor, wall (three alignment modes), erase and duplicate warnings, all tested in Studio. Ideas for later are in [IDEAS.md](IDEAS.md).

## Features (v0)
- Floor tool: drag a rectangle of tiles on a fixed 4-stud grid; each drag becomes as few parts as possible.
- Wall tool: drag axis-aligned walls along grid edges; each straight wall is one part. Alignment: Centered, Outer Edge (outside the floor) or Inner Edge (inside the floor).
- Erase tool: press on a wall and drag along it to remove just those wall segments, or drag a rectangle elsewhere to remove the floor tiles and inner walls in it (walls on its border stay); the rest of each part is rebuilt.
  - *Experimental:* a brush-style erase (`src/Tools/EraseBrushTool.luau`, enabled with `Config.EraseMode = "Brush"`) exists in code but has never been tested in Studio. The rectangle erase above is the supported one.
- Floors and walls that already exist are skipped, with a warning in the Output window and the panel.
- Everything goes in `Workspace/Build`.

## Install
1. Install the tools pinned in `rokit.toml` (Rojo, Selene, StyLua, Lune): `rokit install`.
2. Build the plugin into Studio's local Plugins folder:
   ```sh
   rojo build default.project.json --plugin SimsStyledBuilding.rbxm
   ```
3. Restart Studio. Open the **Plugins** tab and click **Build** (in the **Sims Build** toolbar).

## Development
Before committing, run the gate:

```sh
stylua src tests
selene src && stylua --check src tests && lune run tests
```

Project docs: `CLAUDE.md` (spec and rules), `ROADMAP.md` (upcoming steps), `TESTING.md` (manual Studio checks), `HANDOFF.md` (current state), `IDEAS.md` (later).

## License
MIT. See [LICENSE](LICENSE).
