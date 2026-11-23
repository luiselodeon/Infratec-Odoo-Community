> Source: decision (interview 2026-11-17) | observed (scan)

# Security standard

## Policy
- Never copy passwords, tokens, master passwords, or login credentials into `GEMINI.md`, `standards/`, `.gemini/rules/`, or `scratchpad.md`; refer to variable or config key names only (decision).
- Define explicit `ir.model.access.csv` access control rules for every new custom Odoo model introduced in `addons/` (decision).
- Ask the user for explicit approval before adding third-party or OCA modules to `addons/` or installing new Python dependencies (decision).
- Do not commit production credentials, live customer PII, or real SAT CFDI certificates/keys into `db_dump/init.sql` or config files (decision).
- Keep `.gemini/.env` (if ever created) excluded via `.gitignore` so API keys are never tracked by Git (decision).

## Observed in repo
- Local academic/dev credentials are stored in `docker-compose.yml` (`POSTGRES_PASSWORD`, `PASSWORD`), `config/odoo.conf` (`admin_passwd`, `db_password`), and `README.md`. Treat them as local-only development values and never mirror their values into context files.
- A root `.gitignore` exists and currently ignores `.env` (local Gemini env files and Python caches are not yet listed).

## Verification
Check `git diff` before staging to ensure no secrets were added to context files and every new `addons/` model declares `ir.model.access.csv`.
