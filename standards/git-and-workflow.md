> Source: decision (interview 2026-11-17) | observed (scan)

# Git and workflow standard

## Policy
- Use Conventional Commits in Spanish (e.g., `feat(addons): ...`, `feat(db): ...`, `chore(db): ...`, `fix: ...`) on `main` or per-module feature branches (decision).
- Allowed without asking: read and edit repo files, restart the `web` container, run `odoo -i` or `-u`, and export snapshots with `pg_dump` (decision).
- Ask first before running: `git push`, `docker compose down -v` (destroys Docker volumes), or adding external/OCA modules to `addons/` (decision).
- When changes happen only inside the Odoo web UI (activating standard apps or editing settings), export PostgreSQL to `db_dump/init.sql` before committing; `.git/hooks/pre-commit` does not trigger when Git staging is empty (observed).
- Log meaningful database schema, module installation, or seed-data changes in `bitacora.md` (decision).

## Observed in repo
- Local `.git/hooks/pre-commit` runs `pg_dump -U odoo -d infratec --clean --if-exists > db_dump/init.sql` and stages `db_dump/init.sql` whenever the `db` container is running and a commit has staged files.
- `save-db.sh` exists at root as a one-command export + commit + push helper (currently has a known DB name mismatch; see `scratchpad.md`).
- Day-to-day ERP record creation and updates are currently executed against the live **Infratech Soluciones** instance via the **Infratec MCP server** (`ai_tool_*`), while `scripts_restauracion/` stores the portable 13-CSV import baseline for Odoo Online / Web UI restoration.

## Verification
Confirm `git status` includes both code changes and updated `db_dump/init.sql` (plus `bitacora.md` when DB state changed) before committing.
