# Custom Odoo 18 Addons (`addons/`)

Houses custom Odoo 18 Community modules (Python models, XML views, security access files, and XML or CSV seed data) mounted into the `web` container at /mnt/extra-addons. Do not duplicate standard Odoo apps already bundled in the container image; use this folder for custom behavior, Seed Modules, and Community equivalents of the Enterprise capabilities evaluated in `info/hallazgos.md` (Studio customizations, Helpdesk, Planning / Field Service, and CFDI 4.0 workflows).

## Local commands

```bash
# Scaffold a new module
docker compose exec web odoo scaffold <module> /mnt/extra-addons

# Install (-i) or upgrade (-u) against the infratec database
docker compose restart web
docker compose exec web odoo -d infratec -i <module> --stop-after-init
docker compose restart web

# Run module tests (when tests exist)
docker compose exec web odoo -d infratec --test-enable --test-tags /<module> --stop-after-init
```

## Conventions specific to this folder
- **Seed Modules (data-only preloading):** include an empty `__init__.py`, a `__manifest__.py` declaring `depends` on the target standard Odoo apps and listing data files, and XML records wrapped in `<data noupdate="1">` with stable external IDs (or model-named CSV files for bulk imports).
- **Discovering technical names:** enable Developer Mode in Odoo web (Ajustes -> Activar el modo desarrollador) to inspect exact `model` and `field` names before writing XML or Python.
- **External modules:** ask the user before adding third-party or OCA addons; if an external module is copied into `addons/`, delete any nested `.git` directory inside it so Git tracks its files instead of creating a broken submodule.
- **Sync after install:** export `db_dump/init.sql` and update `info/bitacora.md` whenever installing or upgrading a module changes database state.

## Standards
@../standards/code-style.md
@../standards/testing.md
@../standards/database-and-orm.md
