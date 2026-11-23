> Source: decision (interview 2026-11-17) | observed (scan)

# Database and ORM standard

## Policy
- Never hand-edit `db_dump/init.sql`; regenerate it exclusively via `pg_dump`, `.git/hooks/pre-commit`, or `save-db.sh` against the `infratec` database (decision).
- Use `noupdate="1"` by default on `<data>` blocks in XML seed modules so module upgrades preserve manual edits made from the Odoo web UI; switch to `noupdate="0"` only when code must intentionally overwrite DB records (decision).
- Prefer Odoo ORM models and XML/CSV data records over raw SQL when creating or mutating business data (decision).
- Record every persistent database change (installed apps, schema updates, seed loads) in `bitacora.md` (decision).
- Use `docker compose down -v` followed by `docker compose up -d` only with explicit user approval, since `-v` wipes the `odoo-db-data` and `odoo-web-data` volumes and reloads from `db_dump/init.sql` (decision).

## Observed in repo
- PostgreSQL 16 runs in service `db` (`POSTGRES_DB=infratec`, `POSTGRES_USER=odoo`) and mounts `db_dump/init.sql` into `/docker-entrypoint-initdb.d/init.sql` for first-boot initialization.
- `db_dump/init.sql` is ~20.6 MB and versioned in Git as the shared database snapshot.
- Live operational records for **Infratech Soluciones** (CRM opportunities, projects, tasks, employee timesheets, purchase orders, and customer/vendor invoices) are actively queried and mutated through the **Infratec MCP server** (`ai_tool_mcp_retrieve_initial_context`, `ai_tool_search`, `ai_tool_get_fields`, `ai_tool_create_records`, `ai_tool_update_records`), which enforces Odoo ORM field dependencies and confirmation prompts without raw SQL.

## Verification
```bash
docker compose exec -T db pg_dump -U odoo -d infratec --clean --if-exists > db_dump/init.sql
```
