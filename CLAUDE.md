# Sims/Bloxburg-style Build Plugin

Roblox Studio plugin for building walls, floors, doors and anything on a grid. Built with Rojo, written in Luau.

## Rules for Claude Code
- Work one build step at a time. Stop after each step so the user can test in Studio.
- If something is ambiguous, ask instead of guessing.
- All tunable values (e.g. tile size, grid origin, part sizes, colors, materials, alignment mode, folder name) live in `src/Config.luau`.
- Store floors and walls as simple data (tile / edge coordinates) and generate parts from that data. Parts carry attributes so the data can be rebuilt from the place.
- Use `--!strict` where practical.
- `src` layout:
  - `init.server.luau` (entry), `Config.luau`
  - `Core/`: pure logic (e.g. grid math, tile/edge data, merging, wall alignment, duplicate detection). No Roblox APIs, no requires between Core modules, so Lune can test it.
  - `Studio/` (parts, data sync, previews), `Tools/` (one module per tool), `UI/` (panel).
- Don't break existing attribute data; if the format must change, migrate old data and tell the user.
- Every action that creates or deletes parts must be undoable.
- Never silence a selene warning or skip a test to pass the gate without asking.
- **HANDOFF.md:** read at the start of every session; update at the end of a session or when asked (done, next, known bugs, decisions).
  - Only record facts about the project itself (code, repo, docs, decisions). Never record things specific to one person's computer: installed or missing tools, OS, folder location (e.g. OneDrive), local paths, or editor setup. Those differ per contributor and go stale.

  ## Agents (always)
For every ROADMAP step or code change:
1. planner → plan first
2. implement
3. tester → tests + TESTING.md checks
4. reviewer (+ perf-reviewer if drags/previews/building/syncing changed) → fix until PASS
5. handoff-writer → update docs
Skip only for doc-only or one-line changes.

## Tooling
- Tools are pinned in `rokit.toml`; `selene.toml` and `stylua.toml` are set up.
- **Build plugin:** `rojo build default.project.json --plugin SimsStyledBuilding.rbxm`, then the user restarts Studio.
- **Gate:** `selene src && stylua --check src tests && lune run tests`
  - Run `stylua src tests` before the gate. A step is only done when the gate passes.
  - Lune tests live in `tests/` (`init.luau` runs every `*Spec.luau`). Add or update tests for every Core change.
  - `tests/RequiresSpec` checks every `require(script...)` path in `src` resolves.
- Studio-only code (plugin, mouse, parts) is tested manually by the user. The Roblox Studio MCP can read the Output window.

## Workflow
- **Agents (always, for every ROADMAP step or code change):** `planner` → implement → `tester` → `reviewer` (+ `perf-reviewer` if drags, previews, part building or folder syncing changed) → fix until PASS → `handoff-writer`. Skip only for doc-only or one-line changes.
- **Git:** after the user confirms a step works in Studio, commit with a short message like `feat: door tool - v1` or `fix: wall cap - v1`. Never commit untested work unless asked.
- **ROADMAP.md:** what each upcoming step will build, agreed with the user. Read it before starting a step; when built, shrink its section to "Built as planned" / "Changed: …".
- **TESTING.md:** manual Studio checklist per step. Add or update the checks when building a step, and tell the user which to run.
  - **10–15 checks per step, max.** Fewer, sharper checks that try to break the feature, not confirm the happy path.
  - Pick checks by risk: what this step's code is most likely to get wrong (new math at boundaries, state that can desync, Studio behaviour Lune can't test). Don't repeat what Lune tests already prove.
  - One check can cover several things: e.g. "drag 1×1 in each direction, then Ctrl+Z twice: …" tests size, direction and undo at once.
  - Across the section, cover at least one each of: an edge case (1 tile, exactly at a limit), abuse (switch tool / close panel mid-drag), an overlap with existing parts, undo/redo, save–close–reopen.
  - Each check states the exact action and the exact expected result (part count, names, positions, status text). No vague checks like "works correctly".
  - Every check implicitly includes: no errors or warnings in the Output window.
- **HANDOFF.md:** read at the start of every session; update at the end of a session or when asked (done, next, known bugs, decisions).
- **IDEAS.md:** out-of-scope requests, with the date.

## Scope

Build only what's in the current milestone in ROADMAP.md. Anything else goes to IDEAS.md.