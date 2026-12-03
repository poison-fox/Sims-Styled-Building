# Sims/Bloxburg-style Build Plugin

Roblox Studio plugin for building walls and floors on a grid. Built with Rojo, written in Luau.

## Rules for Claude Code
- Work one build step at a time. Stop after each step so the user can test in Studio.
- If something is ambiguous, ask instead of guessing.
- All tunable values (tile size, grid origin, part sizes, colors, materials, alignment mode, folder name) live in `src/Config.luau`.
- Store floors and walls as simple data (tile / edge coordinates) and generate parts from that data. Parts carry attributes so the data can be rebuilt from the place.
- Use `--!strict` where practical.
- `src` layout:
  - `init.server.luau` (entry), `Config.luau`
  - `Core/`: pure logic (grid math, tile/edge data, merging, wall alignment, duplicate detection). No Roblox APIs, no requires between Core modules, so Lune can test it.
  - `Studio/` (parts, data sync, previews), `Tools/` (one module per tool), `UI/` (panel).

## Tooling
- Tools are pinned in `rokit.toml`; `selene.toml` and `stylua.toml` are set up.
- **Build plugin:** `rojo build default.project.json --plugin SimsStyledBuilding.rbxm`, then the user restarts Studio.
- **Gate:** `selene src && stylua --check src tests && lune run tests`
  - Run `stylua src tests` before the gate. A step is only done when the gate passes.
  - Lune tests live in `tests/` (`init.luau` runs every `*Spec.luau`). Add or update tests for every Core change.
  - `tests/RequiresSpec` checks every `require(script...)` path in `src` resolves.
- Studio-only code (plugin, mouse, parts) is tested manually by the user. The Roblox Studio MCP can read the Output window.

## Workflow
- **Git:** after the user confirms a step works in Studio, commit with a short message like `feat: door tool - v1` or `fix: wall cap - v1`. Never commit untested work unless asked.
- **ROADMAP.md:** what each upcoming step will build, agreed with the user. Read it before starting a step; when built, shrink its section to "Built as planned" / "Changed: …".
- **TESTING.md:** manual Studio checklist per step. Add or update the checks when building a step, and tell the user which to run.
- **HANDOFF.md:** read at the start of every session; update at the end of a session or when asked (done, next, known bugs, decisions).
- **IDEAS.md:** out-of-scope requests, with the date.

## Scope

Build only what's in the current milestone in ROADMAP.md. Anything else goes to IDEAS.md.