#!/bin/sh
MSG="${1:-chore(db): actualiza snapshot de base de datos}"

mkdir -p db_dump
echo "Exportando base de datos desde Docker..."
docker compose exec -T db pg_dump -U odoo -d odoo_escolar --clean --if-exists > db_dump/init.sql

if git diff --quiet db_dump/init.sql && [ -z "$(git ls-files --others --exclude-standard db_dump/init.sql)" ]; then
  echo "No hubo cambios nuevos en la base de datos."
  exit 0
fi

git add db_dump/init.sql
git commit -m "$MSG"
git push