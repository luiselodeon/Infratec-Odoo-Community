# Infratec (Infratech Soluciones) — Odoo Community con Docker

Repositorio del entorno contenerizado en **Odoo 18 Community Edition** + **PostgreSQL 16** para el proyecto ERP de **Infratech Soluciones (Infratec)** (*"Equipos que hacen tu negocio funcionar"*), con versionado en Git de módulos personalizados (`addons/`) y respaldos de base de datos (`db_dump/init.sql`).

> Proyecto intersemestral — *Implementación de Sistemas Integrados* (Universidad Anáhuac Querétaro).
> **Documentación del análisis ERP:** [Reporte de Evaluación completo](Reporte%20de%20Evaluaci%C3%B3n%20de%20Odoo%20para%20la%20Implementaci%C3%B3n%20de%20un%20ERP%20en%20una%20Industria%20Espec%C3%ADfica.md) · [Hallazgos, módulos, campos y datos de prueba](hallazgos.md)

---

## 1. Sobre Infratec (Infratech Soluciones)

**Infratech Soluciones (Infratec)** es una empresa de servicios técnicos dedicada a la **venta, instalación y mantenimiento** (preventivo y correctivo) de:
- Sistemas de aire acondicionado y refrigeración (HVAC)
- Equipos eléctricos
- Maquinaria comercial y equipos industriales

Atiende a plantas industriales, hospitales, centros de distribución con cadena de frío, comercios y oficinas (región del Bajío). Su propuesta de valor es la rapidez de respuesta y la continuidad operativa del cliente, combinando tres fuentes de ingreso: **venta de equipos**, **mano de obra técnica en sitio** y **refacciones**.

**Flujo operativo principal cubierto por el ERP:**
```text
Cliente → Solicitud/Ticket → Diagnóstico → Cotización → Asignación de técnico → Visita → Uso de refacciones → Cierre del servicio → Facturación (CFDI 4.0)
```

**Alcance funcional evaluado en Odoo:** CRM, Ventas, Soporte al cliente (Helpdesk), Planeación / Servicio externo, Registro de horas (Timesheets), Inventario, Compras, Facturación electrónica mexicana (CFDI 4.0) y personalizaciones con Studio (información técnica, control interno de compras y gestión de equipos). El detalle de campos, datos capturados y hallazgos está en [hallazgos.md](hallazgos.md).

> **Nota de edición:** La evaluación funcional documentada en el reporte se realizó en Odoo Online (Enterprise, con Studio, Helpdesk y Planning/Servicio externo). Este repositorio provee el entorno local gratuito en **Odoo 18 Community Edition (LGPLv3)** para desarrollar y versionar módulos personalizados equivalentes en `addons/`.

---

## 2. Acceso Local y Estructura del Repositorio

- **URL local:** `http://localhost:8069`
- **Base de datos:** `infratec`
- **Correo:** `luisyroy7@gmail.com`
- **Contraseña / Master Password:** `admin_master_123`

```text
Infratec Odoo Community/
├── docker-compose.yml       # Contenedores Odoo 18 + PostgreSQL 16 (BD: infratec)
├── config/
│   └── odoo.conf            # Configuración de Odoo y ruta /mnt/extra-addons
├── addons/                  # Módulos personalizados sincronizados en tiempo real
├── db_dump/
│   └── init.sql             # Snapshot SQL de PostgreSQL versionado en Git
├── hallazgos.md             # Módulos implementados, campos, datos y hallazgos clave
├── Reporte de Evaluación... # Documento fuente de evaluación ERP
├── save-db.sh               # Exporta BD desde Docker y sube cambios a Git
└── README.md
```

---

## 3. Instalación y Arranque

### Arranque inicial (primera vez / BD vacía)
1. Asegúrate de que exista `db_dump/init.sql` (aunque esté vacío) y levanta los servicios:
   ```bash
   docker compose up -d
   ```
2. Entra a `http://localhost:8069` y crea la base de datos:
   - **Master Password:** `admin_master_123`
   - **Database Name:** `infratec`
   - **Email / Password:** credenciales del proyecto.

### Al clonar el repositorio (`git clone`)
1. Levanta los contenedores (PostgreSQL carga automáticamente `db_dump/init.sql` al inicializar el volumen):
   ```bash
   docker compose up -d
   ```
2. Configura el hook `pre-commit` (sección 4) para exportar la base de datos automáticamente antes de cada commit.
3. Inicia sesión en `http://localhost:8069`.

---

## 4. Versionado de Base de Datos y Flujo de Módulos

### Activar Apps en la Web vs. Modificar `addons/`

En Odoo existen dos formas distintas de "agregar o actualizar un módulo", y cada una sigue un flujo diferente respecto a la base de datos:

| Aspecto | Activar / Actualizar Apps Estándar (Interfaz Web) | Crear / Editar Módulos Propios (`./addons/`) |
| :--- | :--- | :--- |
| **¿Qué es?** | Instalar aplicaciones oficiales preinstaladas en la imagen de Docker (Ventas, Inventario, CRM, Facturación). | Programar pantallas, campos, reglas en Python o archivos de datos XML que Odoo no trae por defecto. |
| **¿Se toca `addons/`?** | **No.** Esas apps ya viven dentro del contenedor. | **Sí.** Se crea una carpeta con `__manifest__.py`, `.py` y `.xml`. |
| **Dirección del flujo** | **Web → Base de Datos:** Al dar clic en *Activar*, Odoo crea las tablas en PostgreSQL automáticamente. | **Código → Base de Datos:** Escribes los archivos localmente y ejecutas `-i` / `-u` para que Odoo actualice PostgreSQL. |
| **Sincronización Git** | Requiere exportar `db_dump/init.sql` manualmente o con `save-db.sh`. | Se versiona tanto el código en `addons/` como el volcado en `db_dump/init.sql`. |

### Hook `pre-commit` (exportación automática de `db_dump/init.sql`)
Crea y ejecuta `scripts/setup-hooks.sh` en tu entorno local para instalar `.git/hooks/pre-commit`:

```bash
#!/bin/bash
cat << 'EOF' > .git/hooks/pre-commit
#!/bin/sh
if [ "$(docker compose ps -q db)" ]; then
  echo "[pre-commit] Exportando base de datos 'infratec' a db_dump/init.sql..."
  mkdir -p db_dump
  docker compose exec -T db pg_dump -U odoo -d infratec --clean --if-exists > db_dump/init.sql
  git add db_dump/init.sql
  echo "[pre-commit] Snapshot SQL agregado al commit."
else
  echo "[pre-commit] Advertencia: El contenedor 'db' no está corriendo. No se actualizó init.sql."
fi
EOF
chmod +x .git/hooks/pre-commit
```

### ¿Qué hacer si hiciste cambios en Docker pero `git status` aparece vacío?

**Por qué ocurre:**
1. Git **no monitorea** los volúmenes internos de Docker (`odoo-db-data` ni `odoo-web-data`), ya que viven fuera de la carpeta del proyecto.
2. El hook `pre-commit` **solo se ejecuta cuando ya existe al menos un archivo modificado en el área de preparación (*staging*) de Git**. Si solo activaste una app o cambiaste configuraciones desde el navegador, ningún archivo local cambió y el hook nunca se dispara.

**Solución A: Exportación manual antes de hacer commit**
Trae primero el estado de PostgreSQL hacia `db_dump/` para que Git detecte el cambio:

```bash
# 1. Exportar el estado actual de la base de datos
docker compose exec -T db pg_dump -U odoo -d infratec --clean --if-exists > db_dump/init.sql

# 2. Agregar, confirmar y subir
git add db_dump/init.sql
git commit -m "feat(db): instala nuevo modulo o configuracion desde Odoo web"
git push
```

**Solución B: Script automatizado `save-db.sh`**
Usa (o crea) `save-db.sh` en la raíz para exportar, detectar cambios reales en SQL, hacer commit y subir a Git en un solo comando:

```bash
#!/bin/bash
# Uso: bash save-db.sh "mensaje del commit"

MSG="${1:-chore(db): actualiza snapshot de base de datos}"

mkdir -p db_dump
echo "Exportando base de datos desde Docker..."
docker compose exec -T db pg_dump -U odoo -d infratec --clean --if-exists > db_dump/init.sql

if git diff --quiet db_dump/init.sql && [ -z "$(git ls-files --others --exclude-standard db_dump/init.sql)" ]; then
  echo "No hubo cambios nuevos en la base de datos."
  exit 0
fi

git add db_dump/init.sql
git commit -m "$MSG"
git push
echo "Cambios de base de datos guardados y subidos a Git."
```

### Ciclo de trabajo para módulos en `addons/`
`addons/` se usa para programar funcionalidad que Odoo Community no incluye por defecto (modelos `.py`, vistas `.xml`, reglas o datos semilla):

1. **Crear plantilla del módulo:**
   ```bash
   docker compose exec web odoo scaffold mi_modulo /mnt/extra-addons
   ```
2. **Instalar (`-i`) o actualizar (`-u`) en PostgreSQL:**
   ```bash
   docker compose exec web odoo -d infratec -i mi_modulo --stop-after-init
   docker compose restart web
   ```
3. **Commit y push** (con el hook activo se actualiza `db_dump/init.sql` automáticamente):
   ```bash
   git add . && git commit -m "feat(addons): agrega mi_modulo" && git push
   ```

> **Nota sobre módulos externos copiados en `addons/`:** Si descargaste un módulo de internet, lo pegaste en `addons/` y Git no rastrea su contenido interno, verifica que no tenga una carpeta oculta `.git/` adentro. Si la tiene, bórrala con `rm -rf addons/nombre_modulo/.git` para que Git lo trate como archivos normales y no como un submódulo vacío.

---

## 5. Precarga Automática de Registros sin Captura Manual (`Seed Module`)

Para que ciertos módulos oficiales (Inventario, Ventas, CRM, etc.) aparezcan poblados automáticamente con registros específicos sin tener que capturarlos a mano en la interfaz web, crea un **módulo de datos** dentro de `addons/`.

### Paso 1: Estructura de carpetas
Crea la siguiente estructura dentro de `./addons/`:

```text
addons/
└── datos_escolares/
    ├── __init__.py
    ├── __manifest__.py
    └── data/
        └── registros_iniciales.xml
```

- **`__init__.py`**: Debe quedar completamente vacío.
- **`__manifest__.py`**: Declara en `'depends'` los módulos oficiales cuyas tablas vas a llenar:

```python
{
    'name': 'Datos Iniciales del Proyecto Escolar',
    'version': '1.0',
    'category': 'Hidden',
    'summary': 'Precarga registros iniciales en módulos estándar de Odoo',
    'depends': ['base', 'product', 'sale_management', 'stock'],
    'data': [
        'data/registros_iniciales.xml',
    ],
    'installable': True,
    'application': False,
}
```

### Paso 2: Definir los registros en `data/registros_iniciales.xml`
Cada etiqueta `<record>` inserta una fila en la tabla (`model`) indicada. El atributo `id` actúa como identificador único para evitar duplicados al actualizar el módulo:

```xml
<?xml version="1.0" encoding="utf-8"?>
<odoo>
    <!-- noupdate="1" protege ediciones hechas desde la web al actualizar el módulo. -->
    <!-- Cambia a noupdate="0" si deseas que el XML siempre sobrescriba la base de datos. -->
    <data noupdate="1">
        <!-- 1. Categoría de Producto -->
        <record id="categoria_equipo_red" model="product.category">
            <field name="name">Equipo de Redes</field>
        </record>

        <!-- 2. Producto vinculado a esa categoría -->
        <record id="producto_router_01" model="product.template">
            <field name="name">Router Empresarial Gigabit</field>
            <field name="type">consu</field>
            <field name="is_storable" eval="True"/>
            <field name="list_price">2450.00</field>
            <field name="standard_price">1600.00</field>
            <field name="categ_id" ref="categoria_equipo_red"/>
        </record>

        <!-- 3. Cliente / Proveedor -->
        <record id="cliente_campus_01" model="res.partner">
            <field name="name">Laboratorio de Redes Campus</field>
            <field name="email">laboratorio@ejemplo.edu.mx</field>
            <field name="phone">4421234567</field>
            <field name="customer_rank">1</field>
        </record>
    </data>
</odoo>
```

### Paso 3: Instalar o actualizar el módulo y respaldar en Git

```bash
# 1. Instalar (-i) o actualizar (-u) el módulo de datos en PostgreSQL
docker compose restart web
docker compose exec web odoo -d infratec -i datos_escolares --stop-after-init
docker compose restart web

# 2. Exportar el nuevo estado de la base de datos y subir todo a Git
docker compose exec -T db pg_dump -U odoo -d infratec --clean --if-exists > db_dump/init.sql
git add addons/datos_escolares db_dump/init.sql
git commit -m "feat(data): agrega modulo de precarga de registros iniciales"
git push
```

### Trucos para encontrar nombres técnicos y cargas masivas
- **Inspeccionar `model` y `field`:** En Odoo web ve a **Ajustes → Activar el modo desarrollador**. Al pasar el cursor sobre el nombre de cualquier campo en cualquier formulario, aparecerá una etiqueta negra con el nombre técnico exacto del modelo y del campo.
- **Carga masiva con CSV:** Si necesitas precargar decenas o cientos de registros, puedes colocar archivos `.csv` dentro de `data/` nombrados exactamente como el modelo (por ejemplo, `data/product.template.csv`) y listarlos en la llave `'data'` de `__manifest__.py`.

---

## 6. Comandos Útiles

| Acción | Comando |
| :--- | :--- |
| **Levantar contenedores** | `docker compose up -d` |
| **Ver logs de Odoo** | `docker compose logs -f web` |
| **Reiniciar tras editar código** | `docker compose restart web` |
| **Recargar BD desde `db_dump/init.sql` (tras `git pull`)** | `docker compose down -v && docker compose up -d` |
| **Respaldo completo con adjuntos (`.zip`)** | `http://localhost:8069/web/database/manager` → **Backup** |
