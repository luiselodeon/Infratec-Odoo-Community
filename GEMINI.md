# Infratec (Infratech Soluciones) — Odoo 18 Community

Containerized **Odoo 18 Community Edition** + **PostgreSQL 16** ERP environment for **Infratech Soluciones (Infratec)** (HVAC, electrical, and industrial equipment sales, installation, and maintenance). Built for an academic ERP implementation project with Git-versioned custom modules (`addons/`) and shared PostgreSQL snapshots (`db_dump/init.sql`).

## Architecture
Two Docker Compose services (`docker-compose.yml`): `web` (`odoo:18.0` on `http://localhost:8069`) and `db` (`postgres:16`, database `infratec`). Standard Odoo apps activated in the web UI write directly to PostgreSQL volumes (`Web -> DB`), whereas custom modules in `addons/` load into PostgreSQL via Odoo CLI (`Code -> DB`). Full domain context, Enterprise-vs-Community gaps, and hazards live in `scratchpad.md` and `info/hallazgos.md`.

## Commands
- Start stack: `docker compose up -d`
- View Odoo logs: `docker compose logs -f web`
- Restart after addon edits: `docker compose restart web`
- Install / upgrade addon: `docker compose exec web odoo -d infratec -i <module> --stop-after-init` (use `-u` to upgrade)
- Export DB snapshot: `docker compose exec -T db pg_dump -U odoo -d infratec --clean --if-exists > db_dump/init.sql`
- Reload DB from snapshot (destructive — ask first): `docker compose down -v && docker compose up -d`

## Directory map
- `addons/` - Custom Odoo 18 modules and Seed Modules (see `addons/GEMINI.md`)
- `config/` - Odoo runtime configuration (`config/odoo.conf`)
- `db_dump/` - Git-versioned PostgreSQL snapshot (`db_dump/init.sql`, generated via `pg_dump`)
- `info/` - ERP evaluation report and functional findings (`info/hallazgos.md`, read-only reference)
- `docker-compose.yml` - Local Odoo 18 + PostgreSQL 16 stack definition
- `save-db.sh` - Helper script to export DB snapshot and commit changes
- `bitacora.md` - Change log of database modifications
- `README.md` - Setup, local access details, Docker-Git sync guide, and Seed Module walkthrough

## Standards (repo-wide)
@./standards/git-and-workflow.md
@./standards/security.md

## Rules index
Before creating or editing a file that matches a glob below, read its rule file first.

| Glob | Rule |
|---|---|
| `docker-compose.yml`, `config/*.conf` | `.gemini/rules/docker-and-config.md` |
| `db_dump/*.sql` | `.gemini/rules/database-dump.md` |
| `*.sh` | `.gemini/rules/shell-scripts.md` |

## Working notes
Read `scratchpad.md` before cross-module or architectural work.

## Context maintenance
When a change alters structure, stack, commands, conventions or module boundaries
(new/moved/removed modules, dependency or tooling changes, CI/infra changes, new patterns):
1. Update the affected `GEMINI.md`, `.gemini/rules/` and `standards/` in the same change (a new rule must be wired: Rules index or scoped import).
2. Update `scratchpad.md` (relevant section + one line in its Change log).
3. Do not edit standards marked `Source: decision` without asking; flag the conflict instead.
For a full resync, use the `context-architect-gemini` skill in SYNC mode (or `/sync-context`).
