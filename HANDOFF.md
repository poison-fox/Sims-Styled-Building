# HANDOFF — Sims-Styled-Building
_Updated: 2026-11-29 · Milestone: v0, step 0 of 7 (setup done, no code yet)_

Roblox Studio plugin for Sims/Bloxburg-style building (walls + floors on a grid). Rojo + Luau.
Repo: https://github.com/poison-fox/Sims-Styled-Building (public, open source)
Full v0 spec, rules, tooling and gate are in `CLAUDE.md`.

## Done
- `/roblox-project-check` run: git 2.56.1, Rojo 7.7.1, Selene 0.32.0, StyLua 2.6.0, Lune 0.11.1 all installed (in `~/.local/bin`).
- Git: noreply email set, remote `origin` set, branch `main`.
- Added: `rokit.toml` (pins the versions above), `selene.toml` (`std = "roblox"`), `stylua.toml` (tabs, 120 cols, LF), `TESTING.md` (step sections, filled per step), `IDEAS.md`, MIT `LICENSE` (poison-fox), `README.md`.
- Selene/StyLua configs checked on a scratch file. `rokit.toml` is untested (Rokit not installed).
- Local commits not pushed yet.

## Next
1. Push to GitHub: `git push`.
2. (Optional) Install Rokit, then `rokit install`.
3. Build step 1: Rojo project + toolbar button + empty dock panel. Prompt:
   > Read CLAUDE.md and HANDOFF.md, then do build step 1 only: set up the Rojo project and a plugin that adds a toolbar button which opens an empty dock panel. Tell me how to build it and load it in Studio, then stop so I can test.

## Known issues / gotchas
- Gate fails until `src/` and `tests/` exist (`selene src`: file not found). Expected; step 1 creates them.
- Project lives in OneDrive — sync can corrupt `.git`. Move it out (e.g. `C:\dev\`) if odd git errors appear.
- Lune may not resolve Roblox-style `script.Parent` requires — keep pure logic modules testable.
- `gh` CLI not installed.

## Decisions
- v0 = walls + floors only; Studio-only dev tool (not in-game).
- Walls edge-based, axis-aligned only. Alignment modes: Centered / EdgeAligned (inner side = side with a floor; no floor or floors on both sides → Centered).
- Duplicates skipped with a warning. Erase tool included. No undo or corner fix in v0.
- Rokit chosen as tool manager; versions pinned to what's installed.
- StyLua style: tabs, 120 columns, double quotes, LF.
- Use HANDOFF.md + fresh sessions instead of long continued sessions (saves tokens).
