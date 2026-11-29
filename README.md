# Sims-Styled-Building

A Roblox Studio plugin for building walls and floors on a grid, in the style of The Sims / Bloxburg. Built with Rojo and written in Luau.

**Status:** v0 in development. Floor and wall tools work; EdgeAligned walls, Erase and duplicate warnings are next (see [ROADMAP.md](ROADMAP.md)).

## v0 features
- Floor tool: drag a rectangle of tiles on a fixed 4-stud grid; each drag becomes as few parts as possible.
- Wall tool: drag axis-aligned walls along grid edges; each straight wall is one part. Centered or EdgeAligned placement (EdgeAligned planned).
- Erase tool (planned): click to remove a single floor tile or wall segment.
- Floors and walls that already exist are skipped (warning planned).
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
