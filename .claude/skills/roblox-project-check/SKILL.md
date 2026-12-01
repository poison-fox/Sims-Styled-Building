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
- If `rokit.toml`, `aftman.toml` or `foreman.toml` exists, note which manager pins the tools, then compare each installed version with the pinned one. A mismatch is ❌ with the fix `rokit install` (or `aftman install` / `foreman install`).
- If tools are installed but no manager file exists, flag it as a recommendation.

## 2. Git
- The folder is a git repo (`git rev-parse --is-inside-work-tree`).
- `git config user.name` and `git config user.email` are set. If the email isn't a `users.noreply.github.com` address and the repo is public, warn that it will be visible on commits. Don't print the email itself; just say whether it is a noreply address.
- A remote exists (`git remote -v`). Missing = recommendation, not failure.
- The current branch name (`git branch --show-current`).
- Uncommitted changes (`git status --short`): just report the count.

## 3. Project files
Required:
- `CLAUDE.md` exists and defines a gate: a line containing `Gate:` in any form (`Gate:`, `**Gate:**`, `- **Gate:**`). The command is the text in backticks on that line.
- `default.project.json` (or another `*.project.json`) exists. Skip this check if the project hasn't been scaffolded yet, and say so.

Recommended:
- `.gitignore` containing `*.rbxm`, `*.rbxl`, `*.rbxlx`.
- `.gitattributes` containing `* text=auto eol=lf` (StyLua expects LF).
- `selene.toml` with `std = "roblox"`, and `stylua.toml`.
- `LICENSE` and `README.md` (required if the repo is public / open source).
- Every doc CLAUDE.md mentions (for example `HANDOFF.md`, `ROADMAP.md`, `TESTING.md`, `IDEAS.md`) exists.

## 4. Environment
- Warn if the project path contains `OneDrive`, `Dropbox`, `iCloud` or `Google Drive`: sync can corrupt `.git`. Suggest moving the repo to a non-synced folder (for example `C:\dev\`) and relying on the git remote as the backup.

## 5. Studio
- If Roblox Studio MCP tools are available (`list_roblox_studios`), call it and report whether a Studio instance is connected and which place it has open. If the tools aren't available, list Studio under the reminders in step 7.

## 6. Gate
- If tools and config exist, run any pre-gate step CLAUDE.md names (for example a formatter), then the gate command, and report pass/fail. If it fails only because the project has no code yet, say so instead of calling it a failure.

## 7. Report
Reply with three groups, one line per item:
- ✅ Ready
- ❌ Required, missing or broken (with the one-line fix)
- ⚠️ Recommended

Then remind the user of what can't be checked from the terminal:
- Roblox Studio installed and logged in (skip if step 5 confirmed a connected Studio)
- The Rojo plugin installed in Studio (if they use `rojo serve`)
- A separate test place (.rbxl) for testing

End by offering to create the missing files (`.gitignore`, `.gitattributes`, `selene.toml`, `stylua.toml`, MIT `LICENSE`, `README.md`, a `Gate:` line). Ask for the name to put in the LICENSE. Don't install tools or change git config yourself; give the commands instead.
