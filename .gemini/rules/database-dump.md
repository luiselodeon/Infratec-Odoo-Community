---
paths:
  - "db_dump/*.sql"
---

# Database Dump Rules
- Treat `db_dump/init.sql` as a generated artifact (~20+ MB); never edit SQL lines manually.
- Regenerate snapshots only with `docker compose exec -T db pg_dump -U odoo -d infratec --clean --if-exists > db_dump/init.sql` (or via the `pre-commit` hook / `save-db.sh`).
- Update `info/bitacora.md` whenever a new snapshot records schema, app activation, or seed changes.
- Deeper DB and ORM policy: see `standards/database-and-orm.md`.
