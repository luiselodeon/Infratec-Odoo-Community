> Source: decision (interview 2026-11-17) | observed (scan)

# Code style standard

## Policy
- Follow standard Odoo 18 Community conventions (PEP 8 and OCA module layout) for Python, XML, and CSV files in `addons/` (decision).
- Keep comments minimal: explain non-obvious rationale only; avoid redundant commentary on self-evident code (decision).
- Write project documentation, user-facing Odoo labels, field strings, and help text in Spanish (decision).
- Follow Odoo 18 product schema changes: use `<field name="type">consu</field>` with `<field name="is_storable" eval="True"/>` for storable goods instead of legacy Odoo 17 `type="product"` (observed).
- Keep shell scripts POSIX-compatible (`#!/bin/sh` or `#!/bin/bash`), use LF line endings, and target the `infratec` database (decision).

## Observed in repo
- `.gitattributes` enforces automatic LF text normalization (`* text=auto`).
- No Python or shell linter config is installed yet (`addons/` is currently empty; `save-db.sh` is the only shell script).

## Verification
Review new Python modules for PEP 8 compliance and confirm Odoo loads XML and Python cleanly on module install or upgrade (`-i` or `-u`).
