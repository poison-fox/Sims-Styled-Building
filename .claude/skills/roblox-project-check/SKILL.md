---
name: "roblox-project-check"
description: "Check that a Roblox/Rojo project and its toolchain are ready to work on, and offer to fix what's missing. Use when the user asks if everything is ready, setup check, or starts a new Roblox project."
---

Check the current project folder and toolchain. Be terse. Don't change anything until the user agrees.

## 1. Tools (run each; capture version or "missing")
- `git --version`
- `rojo --version`
- `selene --version`
- `stylua --version`
- `lune --version`
- If `rokit.toml`, `aftman.toml` or `foreman.toml` exists, note which manager pins the tools; if tools are installed but no manager file exists, flag it as a recommendation.

## 2. Git
- `git config user.name` and `git config user.email` are set. If the email isn't a `users.noreply.github.com` address and the repo is public, warn that it will be visible on commits.
- The folder is a git repo (`git rev-parse --is-inside-work-tree`).
- A remote exists (`git remote -v`). Missing = recommendation, not failure.
- The current branch name (`git branch --show-current`).
- Uncommitted changes (`git status --short`) — just report the count.

## 3. Project files
Required:
- `CLAUDE.md` exists and contains a `Gate:` line.
- `default.project.json` (or another `*.project.json`) exists — skip this check if the project hasn't been scaffolded yet, and say so.

Recommended:
- `.gitignore` containing `*.rbxm`, `*.rbxl`, `*.rbxlx`.
- `.gitattributes` containing `* text=auto eol=lf` (StyLua expects LF).
- `selene.toml` with `std = "roblox"`, and `stylua.toml`.
- `LICENSE` and `README.md` (required if the repo is public / open source).
- `HANDOFF.md`, `TESTING.md`, `IDEAS.md` if CLAUDE.md mentions them.

## 4. Environment
- Warn if the project path contains `OneDrive`, `Dropbox`, `iCloud` or `Google Drive` — sync can corrupt `.git`.

## 5. Gate
- If tools and config exist, run the `Gate:` command from CLAUDE.md and report pass/fail. If it fails only because the project has no code yet, say so instead of calling it a failure.

## 6. Report
Reply with three groups, one line per item:
- ✅ Ready
- ❌ Required, missing or broken (with the one-line fix)
- ⚠️ Recommended

Then remind the user of what can't be checked from the terminal:
- Roblox Studio installed and logged in
- The Rojo plugin installed in Studio (if they use `rojo serve`)
- A separate test place (.rbxl) for testing

End by offering to create the missing files (`.gitignore`, `.gitattributes`, `selene.toml`, `stylua.toml`, MIT `LICENSE`, `README.md`, a `Gate:` line). Ask for the name to put in the LICENSE. Don't install tools or change git config yourself; give the commands instead.