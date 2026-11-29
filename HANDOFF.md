# HANDOFF — Sims-Styled-Building
_Updated: 2026-11-29 · Milestone: v0, step 0 of 7 (setup done, no code yet)_

Roblox Studio plugin for Sims/Bloxburg-style building (walls + floors on a grid). Rojo + Luau.
Repo: https://github.com/poison-fox/Sims-Styled-Building (public, open source)
Full v0 spec, rules, tooling and gate are in `CLAUDE.md`.

## Done
- Git configured; repo created and pushed (1 commit on `main`).
- In repo: `CLAUDE.md` (v0 spec, workflow, gate), `.gitignore`, `.gitattributes` (LF endings).
- Skills saved: `wrapup` (now generic: uses the gate from CLAUDE.md), `roblox-project-check` (setup check).
- Tools: Rojo, Selene, StyLua, Lune installed (not verified by the skill yet).

## Next
1. In Claude Code: run `/roblox-project-check`.
2. Add MIT `LICENSE` and `README.md`, commit, push.
3. Build step 1: Rojo project + toolbar button + empty dock panel. Prompt:
   > Read CLAUDE.md. Create empty TESTING.md and IDEAS.md, then do build step 1 only: set up the Rojo project and a plugin that adds a toolbar button which opens an empty dock panel. Tell me how to build it and load it in Studio, then stop so I can test.

## Known issues / gotchas
- Project lives in OneDrive (`C:\Users\user\OneDrive\Documents\Sims-Styled-Building`) — sync can corrupt `.git`; move it out if odd git errors appear.
- Lune may not resolve Roblox-style `script.Parent` requires — keep pure logic modules testable.
- GitHub push: use the `users.noreply.github.com` email to avoid the private-email error.

## Decisions
- v0 = walls + floors only; Studio-only dev tool (not in-game).
- Walls edge-based, axis-aligned only. Alignment modes: Centered / EdgeAligned (inner side = side with a floor; no floor or floors on both sides → Centered).
- Duplicates skipped with a warning. Erase tool included. No undo or corner fix in v0.
- v1 later: rooms, doors/windows, paint, adjustable grid, multiple stories, Sims-style bottom bar.
- Use HANDOFF.md + fresh sessions instead of long continued sessions (saves tokens).
