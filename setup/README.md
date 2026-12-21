# Project Template

Reusable boilerplate workspace with an agent commit-progression skill, local keylogger log directory, starter source folder, `CHANGELOG.md`, and `README.md`.

## Folder Structure

- `.agents/skills/commit-progression-changelog-builder/` — Agent skill (`SKILL.md` and `scripts/update_changelog.py`) for two-commit Git progression, `CHANGELOG.md` updates, and GitHub push.
- `keylogger/Windows/logs/` — Directory where project session `.log` files are stored.
- `src/` — Starter application source directory (`index.html`).
- `CHANGELOG.md` — Commit-by-commit progression and keylogger report log (newest entries first).
- `README.md` — Project overview and workflow instructions.

## Creating a New Project from This Template

1. Copy this folder to your new project directory:
   ```powershell
   Copy-Item -Recurse .\project-template ..\my-new-project
   cd ..\my-new-project
   ```
2. Initialize Git and set your remote repository:
   ```powershell
   git init
   git remote add origin <your-github-repo-url>
   ```
3. Stage your files and run the agent skill:
   ```powershell
   git add .
   ```
   Then ask the agent:
   > Use `/commit-progression-changelog-builder` to commit my staged changes, update `CHANGELOG.md` with a 3-4 line progression summary and keylogger report, and push to GitHub.
