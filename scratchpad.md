<!-- context-sync
last_synced_commit: de79d4a1d729c49f27f55a3c94049b4390c78c91
last_synced_at: 2026-11-23T00:39:59+00:00
generated_by: context-architect-gemini
-->
# Scratchpad - Infratec Odoo Community

Living architecture notes for Gemini and humans. Updated on every structural change (see "Context maintenance" in `GEMINI.md`). Keep under ~200 lines; push detail into `standards/` or scoped `GEMINI.md` files.

## System overview
Local containerized ERP workspace for **Infratech Soluciones (Infratec)** (Universidad Anáhuac Querétaro — *Implementación de Sistemas Integrados*). Supports sales, installation, and preventive/corrective maintenance of HVAC, electrical, and industrial machinery across three revenue streams: equipment sales, on-site labor, and spare parts. While the original functional evaluation ran on Odoo Online (Enterprise), this repository provides a free **Odoo 18 Community Edition** stack to build and version equivalent modules and seed data locally.

## Stack
- Runtime / ERP: Odoo 18.0 Community Edition (Docker image `odoo:18.0`, Python + XML + CSV addons) + live Odoo instance (`Infratech Soluciones`) managed via the **Infratec MCP server** (`ai_tool_*`)
- Database: PostgreSQL 16 (Docker image `postgres:16`, DB `infratec`, user `odoo`)
- Containerization: Docker Compose (`docker-compose.yml`) with named volumes `odoo-web-data` and `odoo-db-data`
- Tooling / automation: **Infratec MCP server** (`ai_tool_mcp_retrieve_initial_context`, `ai_tool_search`, `ai_tool_get_fields`, `ai_tool_get_models`, `ai_tool_read_group`, `ai_tool_create_records`, `ai_tool_update_records`), local `.git/hooks/pre-commit` SQL dump hook, `save-db.sh`, `.gitattributes` LF normalization (no CI or linter configured yet)

## Module map
| Path | Responsibility | Depends on | Notes |
|---|---|---|---|
| `addons/` | Custom Odoo 18 modules and Seed Modules | `web` container, `db` | Scoped `addons/GEMINI.md`; currently empty |
| `config/` | Odoo server config (`config/odoo.conf`) | `docker-compose.yml` | Rule `.gemini/rules/docker-and-config.md` |
| `db_dump/` | Shared PostgreSQL snapshot (`db_dump/init.sql`) | `db` container | ~20.6 MB generated file; rule `.gemini/rules/database-dump.md` |
| `info/` | ERP evaluation report and `info/hallazgos.md` | none | Static functional reference (moved from root) |
| `scripts_restauracion/` | Interconnected CSV files + guide for manual Odoo Online web import | `info/hallazgos.md` | Baseline seed data complemented by live Infratec MCP server mutations |
| `save-db.sh` | One-command DB dump + Git commit/push script | `db` container, Git | Rule `.gemini/rules/shell-scripts.md`; has known DB name bug |
| `info/bitacora.md` | Human-readable DB modification log | none | Moved from root; update on persistent DB changes |

## Data flow & contracts
End-to-end ERP business flow targeted by Infratec:
```text
Client -> Ticket / Request -> Diagnosis -> Quotation -> Technician Assignment -> On-site Visit -> Spare Parts -> Service Closure -> Invoicing (CFDI 4.0)
```

Three synchronization / operational paths:
```text
Live MCP Operations (Infratec MCP) --[ai_tool_*]--> Active Infratech Soluciones Odoo DB (CRM, Projects, Tasks, Timesheets, Purchases, Invoicing)
Standard apps (Odoo Web UI)        --> PostgreSQL volume (odoo-db-data) --[pg_dump / save-db.sh]--> db_dump/init.sql --> Git
Custom modules (addons/)           --[odoo -i / -u]--> PostgreSQL       --[pre-commit / pg_dump]--> db_dump/init.sql + addons/ --> Git
```

## Entry points
- `Infratec MCP server` - Primary operational interface (`ai_tool_*`) for querying and mutating live Odoo records (`crm.lead`, `project.project`, `project.task`, `account.analytic.line`, `purchase.order`, `account.move`)
- `docker-compose.yml` - Starts `web` (`http://localhost:8069`) and `db` (PostgreSQL 16, auto-loads `db_dump/init.sql` on fresh volume)
- `config/odoo.conf` - Configures extra addons path (/mnt/extra-addons), DB connection host/port/user, and master password key
- `.git/hooks/pre-commit` - Auto-exports `db_dump/init.sql` when `db` is running and Git has staged changes
- `README.md` - Primary setup, Docker-Git workflow, and Seed Module reference
- `info/hallazgos.md` - Detailed modules, fields, sample data, and Enterprise-vs-Community gaps

## Key decisions
- **Odoo 18 conventions & Spanish docs** (2026-11-17) - PEP 8 / OCA layout in `addons/`, minimal non-obvious comments, Spanish user-facing strings/docs (`standards/code-style.md`).
- **Practical Docker verification** (2026-11-17) - Verify `-i` / `-u` cleanly inside Docker; write `TransactionCase` tests for critical logic (`standards/testing.md`).
- **Security boundaries** (2026-11-17) - Never copy credential values into context files; require `ir.model.access.csv` per custom model; ask before adding third-party/OCA addons (`standards/security.md`).
- **DB snapshot & seed discipline** (2026-11-17) - Never hand-edit `db_dump/init.sql`, default to `noupdate="1"` in seed XML, log changes in `bitacora.md` (`standards/database-and-orm.md`).
- **Workflow & autonomy** (2026-11-17) - Conventional Commits in Spanish; ask before `git push`, `docker compose down -v`, or adding external modules (`standards/git-and-workflow.md`).
- **Context files in English, `scratchpad.md` committed** (2026-11-17) - Chosen for token efficiency and team sharing.

## Hazards & gotchas
- **`save-db.sh` database name bug:** line 6 still passes `-d odoo_escolar` instead of `-d infratec` and will fail until updated.
- **`README.md` stale doc links:** top-level links in `README.md` still point to root filenames instead of `info/hallazgos.md` and the report inside `info/` (files were moved into `info/` in the working tree).
- **Empty `git status` after UI changes:** Git does not watch Docker volumes (`odoo-db-data`, `odoo-web-data`), and `.git/hooks/pre-commit` only triggers when at least one file is already staged. Export `db_dump/init.sql` first.
- **Enterprise vs. Community gap:** Odoo 18 Community omits native Odoo Studio, Helpdesk, Planning / Field Service, and Enterprise Accounting evaluated in `info/hallazgos.md`; replicating them requires custom modules in `addons/` or approved OCA modules.
- **Local dev credentials in tracked files:** `docker-compose.yml`, `config/odoo.conf`, and `README.md` contain academic local credentials (`POSTGRES_PASSWORD`, `PASSWORD`, `admin_passwd`, `db_password`). Do not copy values into context files or reuse them in production.
- **No Odoo module file-type rule yet:** `addons/` is currently empty, so module-file globs would be stale. Create and wire an Odoo module rule inside `.gemini/rules/` once the first Python or XML module lands in `addons/`.
- **Infratec MCP server & CSV decimal-scaling pitfalls:** Calling `ai_tool_mcp_retrieve_initial_context` once at the start of every conversation is mandatory before other MCP calls. Readonly workflow fields (`state` on `purchase.order`, `sale.order`, and `account.move`) cannot be mutated directly via `ai_tool_update_records`, whereas `stock.quant` inventory adjustments CAN be applied via MCP by writing to `qty_available` on `product.template` (which triggers `_set_qty_available` -> `action_apply_inventory`). The legacy ×100 decimal-scaled prices/quantities and the 25 `stock.quant` on-hand quantities (`247.00` units total in `WH/Existencias`) were normalized and applied via MCP (`info/inconsistencias_erp.md`).

## Open questions / assumptions
- No custom HTTP or REST API exists yet (API design standard intentionally omitted; add via SYNC if custom controllers are introduced).
- Decide whether to fix `save-db.sh` (`odoo_escolar` -> `infratec`), update `README.md` links to `info/`, and expand `.gitignore` (for local Gemini env files, Python caches, etc.).
- Confirm purchase orders, sales orders, and invoices in the Odoo Web UI (`state` is `readonly=true` via MCP).

## Change log
<!-- newest first; keep ~15 entries, fold older ones into "Earlier history" -->
- 2026-11-22: Added 6 CRM-linked projects (`project.project` `IDs 6–11`) with 12 tasks (`project.task` `IDs 21–32`), linked `sale_line_id`/`sale_order_id`/`reinvoiced_sale_order_id` and `sale.order.line.project_id` across all 9 CRM projects (`IDs 3–11`), and created 14 concurrent sales orders (`S00025`–`S00038`) and 10 concurrent project-linked purchase orders (`P00011`–`P00020`) via Infratec MCP.
- 2026-11-22: Audited all live ERP modules into `info/inconsistencias_erp.md`, executed Phase 1 via Infratec MCP (normalized ×100 prices/quantities across products, supplier pricelists, `S00001`–`S00012`, CRM leads, and employees; fixed UNSPSC codes, CFDI zip codes/payment methods, PO/SO invoice line links, Helpdesk assignees, and timesheet SO links/daily splits), and applied all 25 inventory adjustments (`247.00` units on hand in `WH/Existencias`) via `product.template.qty_available`.
- 2026-11-22: Documented live ERP management via the Infratec MCP server (`ai_tool_*`) across `GEMINI.md`, `standards/`, `scratchpad.md`, and `info/bitacora.md` (moved from root); added `.gitignore` for `.env`; populated tasks, timesheets, CRM leads, purchase orders (`P00001`–`P00010`), and customer/vendor invoices (`account.move` IDs 1–13) via MCP.
- 2026-11-22: Added `scripts_restauracion/` with 13 interconnected CSV files and `00_GUIA_IMPORTACION_ODOO_ONLINE.md` for manual Odoo Online restoration.
- 2026-11-17: Initial Gemini context architecture created (`GEMINI.md`, `addons/GEMINI.md`, 5 standards, 3 wired rules, `scratchpad.md`).
