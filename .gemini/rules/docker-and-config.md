---
paths:
  - "docker-compose.yml"
  - "config/*.conf"
---

# Docker and Odoo Config Rules
- Keep container service names `web` (Odoo 18.0 on port 8069) and `db` (PostgreSQL 16 on port 5432), database name `infratec`, and extra addons mount `/mnt/extra-addons` aligned between `docker-compose.yml` and `config/odoo.conf`.
- Keep the `db_dump/init.sql` bind mount to `/docker-entrypoint-initdb.d/init.sql` intact so fresh clones auto-seed PostgreSQL.
- Never commit production credentials or mirror local credential values into context files; see `standards/security.md`.
- Always confirm with the user before running `docker compose down -v`; see `standards/database-and-orm.md`.
