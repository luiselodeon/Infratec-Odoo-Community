> Source: decision (interview 2026-11-17) | observed (scan)

# Testing standard

## Policy
- Verify every custom module change inside the Docker container by running Odoo install (`-i`) or upgrade (`-u`) with `--stop-after-init` and confirming zero traceback or XML parse errors in `web` logs (decision).
- Write automated Odoo `TransactionCase` (or `HttpCase`) unit tests only for critical business logic (calculations, workflow state transitions, security rules, or data integrity constraints) (decision).
- Place module tests under the module's `tests/` directory following Odoo's `test_*.py` naming convention and `@tagged` decorators (decision).
- Do not declare custom addon work done until the module installs or upgrades cleanly against the `infratec` database and any relevant automated tests pass (decision).

## Observed in repo
- No automated test suite or CI workflow exists yet; Odoo 18 ships its built-in test runner inside the `web` container.

## Verification
```bash
docker compose exec web odoo -d infratec -u <module> --stop-after-init
docker compose exec web odoo -d infratec --test-enable --test-tags /<module> --stop-after-init
```
