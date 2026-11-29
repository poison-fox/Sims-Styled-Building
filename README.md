# Sims-Styled-Building

A Roblox Studio plugin for building walls and floors on a grid, in the style of The Sims / Bloxburg. Built with Rojo and written in Luau.

**Status:** v0 in development. Not usable yet.

## v0 features (planned)
- Floor tool: drag a rectangle of tiles on a fixed 4-stud grid.
- Wall tool: drag axis-aligned walls along grid edges, with Centered or EdgeAligned placement.
- Erase tool: click a wall or floor to delete it.
- Duplicate floors and walls are skipped with a warning.

## Development
Tools are pinned in `rokit.toml` (Rojo, Selene, StyLua, Lune). Install them with `rokit install`.

Before committing, run the gate:

```sh
selene src && stylua --check src tests && lune run tests
```

## License
MIT. See [LICENSE](LICENSE).
