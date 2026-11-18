# Proyecto Escolar: Odoo Community con Docker y Versionado de Base de Datos

Este repositorio contiene la configuración contenerizada de **Odoo 18 Community Edition** junto con **PostgreSQL 16**, diseñada para desarrollar módulos personalizados y versionar tanto el código fuente como el estado de la base de datos en Git de forma automatizada.

correo: luisyroy7@gmail.com
contraseña: admin_master_123
---

## 1. Arquitectura y Estructura del Repositorio

```text
proyecto-odoo/
├── docker-compose.yml       # Orquestación de contenedores (Odoo + PostgreSQL)
├── config/
│   └── odoo.conf            # Configuración del servidor Odoo y rutas de addons
├── addons/                  # Módulos personalizados desarrollados para el proyecto
├── db_dump/
│   └── init.sql             # Snapshot SQL de la base de datos versionado en Git
├── scripts/
│   ├── setup-hooks.sh       # Instalador del hook pre-commit para el equipo
│   └── deploy-module.sh     # Script para instalar/actualizar módulo, commit y push
├── .gitignore               # Exclusión de archivos temporales y compilados
└── README.md                # Documentación del proyecto
```

### Licencia y Alcance
* **Odoo Community Edition (LGPLv3):** Uso 100% gratuito y legal para desarrollo, modificación y despliegue.
* **Sincronización Código vs. Base de Datos:** 
  * Todo código en `./addons` se sincroniza en tiempo real con `/mnt/extra-addons` dentro del contenedor.
  * Todos los cambios realizados en la base de datos desde Odoo (registros, vistas editadas, automatizaciones) deben documentarse primero en `bitacora.md`. Así, al hacer `git add` y `git commit` sobre `bitacora.md`, el hook `pre-commit` exporta automáticamente los cambios de PostgreSQL a `db_dump/init.sql` y los guarda en el mismo commit.

---

## 2. Archivos de Configuración Base

### `docker-compose.yml`
```yaml
services:
  web:
    image: odoo:18.0
    depends_on:
      - db
    ports:
      - "8069:8069"
    volumes:
      - odoo-web-data:/var/lib/odoo
      - ./config:/etc/odoo
      - ./addons:/mnt/extra-addons
    environment:
      - HOST=db
      - USER=odoo
      - PASSWORD=odoo_pass_escolar

  db:
    image: postgres:16
    environment:
      - POSTGRES_DB=odoo_escolar
      - POSTGRES_PASSWORD=odoo_pass_escolar
      - POSTGRES_USER=odoo
      - PGDATA=/var/lib/postgresql/data/pgdata
    volumes:
      - odoo-db-data:/var/lib/postgresql/data/pgdata
      - ./db_dump/init.sql:/docker-entrypoint-initdb.d/init.sql

volumes:
  odoo-web-data:
  odoo-db-data:
```

### `config/odoo.conf`
```ini
[options]
addons_path = /mnt/extra-addons
admin_passwd = admin_master_123
db_host = db
db_port = 5432
db_user = odoo
db_password = odoo_pass_escolar
```

### `.gitignore`
```gitignore
__pycache__/
*.py[cod]
*$py.class
.DS_Store
Thumbs.db
.env
```

---

## 3. Instalación y Primer Arranque

### Si estás iniciando el proyecto desde cero:
1. Crea un archivo vacío inicial en `db_dump/init.sql` para evitar que Docker cree una carpeta por error:
   ```bash
   mkdir -p addons config db_dump scripts
   touch db_dump/init.sql
   ```
2. Levanta los contenedores:
   ```bash
   docker compose up -d
   ```
3. Entra a `http://localhost:8069` y crea la base de datos con los siguientes datos exactos:
   * **Master Password:** `admin_master_123`
   * **Database Name:** `odoo_escolar`
   * **Email / Password:** Tus credenciales de administrador.

### Si acabas de clonar este repositorio (`git clone`):
1. Levanta los contenedores (PostgreSQL ejecutará automáticamente `db_dump/init.sql` al crear el volumen por primera vez):
   ```bash
   docker compose up -d
   ```
2. Instala los Git Hooks locales para activar el respaldo automático en cada commit:
   ```bash
   bash scripts/setup-hooks.sh
   ```
3. Abre `http://localhost:8069` e inicia sesión con las credenciales ya configuradas en el proyecto.

---

## 4. Automatización del Versionado de Base de Datos (`pre-commit`)

Dado que Git no copia los hooks dentro de `.git/hooks/` al clonar un repositorio, incluimos un script de instalación rápida (`scripts/setup-hooks.sh`) que configura el archivo `.git/hooks/pre-commit`.

### `scripts/setup-hooks.sh`
```bash
#!/bin/bash
cat << 'EOF' > .git/hooks/pre-commit
#!/bin/sh
if [ "$(docker compose ps -q db)" ]; then
  echo "[pre-commit] Exportando base de datos 'odoo_escolar' a db_dump/init.sql..."
  mkdir -p db_dump
  docker compose exec -T db pg_dump -U odoo -d odoo_escolar --clean --if-exists > db_dump/init.sql
  git add db_dump/init.sql
  echo "[pre-commit] Snapshot SQL agregado al commit."
else
  echo "[pre-commit] Advertencia: El contenedor 'db' no está corriendo. No se actualizó init.sql."
fi
EOF

chmod +x .git/hooks/pre-commit
echo "Hook pre-commit instalado y activado correctamente."
```

---

## 5. Flujo Completo de Trabajo al Agregar o Modificar un Módulo

Este es el ciclo completo desde que creas o modificas un módulo en `addons/` hasta que los cambios en código **y** en base de datos quedan publicados en GitHub.

```text
[1. Crear/Editar módulo en ./addons o hacer cambios en Odoo]
               │
               ▼
[2. Instalar/Actualizar módulo en contenedor Odoo (si aplica)]
   (Actualiza tablas, vistas y registros en PostgreSQL)
               │
               ▼
[3. Documentar los cambios de la base de datos en bitacora.md]
   (Asegura un registro histórico y genera un cambio rastreable)
               │
               ▼
[4. Ejecutar git add & git commit]
               │
               ▼
[5. Hook pre-commit se dispara automáticamente]
   ├── Ejecuta pg_dump dentro del contenedor 'db'
   ├── Sobrescribe db_dump/init.sql
   └── Ejecuta git add db_dump/init.sql
               │
               ▼
[6. Ejecutar git push]
   └── Sube código, bitacora.md + init.sql actualizado a GitHub
```

### Paso a paso manual:
1. **Genera la plantilla de tu módulo** dentro de `addons/`:
   ```bash
   docker compose exec web odoo scaffold mi_nuevo_modulo /mnt/extra-addons
   ```
2. **Desarrolla tu lógica** en `addons/mi_nuevo_modulo/` (modelos `.py`, vistas `.xml`, datos semilla o automatizaciones).
3. **Instala o actualiza el módulo directamente por CLI** para que Odoo aplique los cambios en PostgreSQL sin tener que entrar manualmente al menú de Aplicaciones:
   ```bash
   docker compose exec web odoo -d odoo_escolar -i mi_nuevo_modulo --stop-after-init
   docker compose restart web
   ```
   *(Si el módulo ya estaba instalado y solo lo modificaste, cambia `-i` por `-u`)*:
   ```bash
   docker compose exec web odoo -d odoo_escolar -u mi_nuevo_modulo --stop-after-init
   docker compose restart web
   ```
4. **Haz Commit y Push** (el hook `pre-commit` hará el volcado de la base de datos por ti):
   ```bash
   git add .
   git commit -m "feat(addons): agrega y activa mi_nuevo_modulo"
   git push origin main
   ```

### Atajo Automatizado (`scripts/deploy-module.sh`)
Para ejecutar los pasos 3 y 4 en un solo comando cada vez que termines un módulo o cambio, crea este script:

```bash
#!/bin/bash
# Uso: bash scripts/deploy-module.sh <nombre_modulo> "<mensaje_commit>"

MODULO=$1
MENSAJE=$2

if [ -z "$MODULO" ] || [ -z "$MENSAJE" ]; then
  echo "Uso: bash scripts/deploy-module.sh <nombre_modulo> \"<mensaje_commit>\""
  exit 1
fi

echo "1/4 Aplicando módulo '$MODULO' en la base de datos odoo_escolar..."
docker compose exec web odoo -d odoo_escolar -u "$MODULO" --stop-after-init

echo "2/4 Reiniciando servicio web de Odoo..."
docker compose restart web

echo "3/4 Preparando archivos y ejecutando commit (disparando pre-commit hook)..."
git add addons/ config/ docker-compose.yml
git commit -m "$MENSAJE"

echo "4/4 Subiendo cambios al repositorio remoto..."
git push

echo "¡Listo! Módulo y estado de base de datos sincronizados en Git."
```

*Ejemplo de uso:*
```bash
bash scripts/deploy-module.sh gestion_escolar "feat: agrega modelo de calificaciones y automatización de alertas"
```

---

## 6. Comandos Útiles de Mantenimiento

| Acción | Comando |
| :--- | :--- |
| **Levantar el entorno en segundo plano** | `docker compose up -d` |
| **Ver logs de Odoo en tiempo real** | `docker compose logs -f web` |
| **Reiniciar Odoo tras editar Python/XML** | `docker compose restart web` |
| **Recargar la BD desde `db_dump/init.sql` (tras un `git pull`)** | `docker compose down -v && docker compose up -d` |
| **Exportar respaldo completo con imágenes (`.zip`)** | Entrar a `http://localhost:8069/web/database/manager` → **Backup** |


La carpeta addons/ se usa únicamente si en tu proyecto escolar van a programar funciones que Odoo no trae por defecto (por ejemplo: crear una pantalla nueva para registrar préstamos de laboratorio, agregar un campo extra a los clientes o escribir una regla en Python).En este segundo caso, el flujo es de Código $\rightarrow$ Base de Datos:Primero escribes los archivos del módulo (.py y .xml) en tu carpeta local addons/.Después, le dices a Odoo que lea esos archivos y actualice la base de datos (ya sea entrando a Aplicaciones $\rightarrow$ Actualizar lista de aplicaciones $\rightarrow$ Instalar/Actualizar, o corriendo el comando -u mi_modulo desde la terminal).Al hacer eso, Odoo traduce tu código a tablas y vistas dentro de PostgreSQL.