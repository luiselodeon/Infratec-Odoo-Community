---
paths:
  - "*.sh"
---

# Shell Script Rules
- Use `#!/bin/sh` or `#!/bin/bash` with LF line endings (`.gitattributes`) so scripts work across Windows Git Bash, WSL, and Linux.
- Target PostgreSQL database `infratec` and user `odoo`; verify there is an actual diff on `db_dump/init.sql` before staging or committing.
- Never embed production secrets in scripts; do not auto-push without explicit user intent.
- Deeper conventions: see `standards/code-style.md` and `standards/git-and-workflow.md`.
