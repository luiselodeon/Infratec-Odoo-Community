# Plan de Implementación de Módulos en Odoo 18 Community — Infratech Soluciones (Infratec)

Guía paso a paso derivada de los hallazgos documentados en [hallazgos.md](hallazgos.md) y contrastada contra el estado real del servicio **Odoo 18 Community Edition** + **PostgreSQL 16** de este repositorio (base de datos `infratec`).

---

## 1. Diagnóstico Inicial del Entorno Existente

Antes de instalar o desarrollar módulos, se verificó el estado actual de la base de datos `infratec` en Docker (`odoo:18.0` + `postgres:16`):

- **Módulos ya instalados (70 en total), relevantes para el proyecto:**
  - Comercial y CRM: `contacts`, `crm`, `sale_management`, `sale_crm`, `sales_team`.
  - Almacén y entregas: `stock`, `stock_account`, `sale_stock`, `barcodes`, `uom`.
  - Contabilidad base y localización MX: `account`, `account_payment`, `l10n_mx` (plan de cuentas, diarios, moneda `MXN` e impuestos mexicanos como `16%` venta/compra).
  - Colaboración y agenda: `mail`, `calendar`, `resource`.
- **Módulos estándar disponibles pero NO instalados aún (`uninstalled`):**
  - `purchase`, `purchase_stock` (Compras y recepciones automáticas en inventario).
  - `hr` (Empleados y departamentos).
  - `project`, `hr_timesheet`, `sale_project`, `sale_timesheet` (Proyectos, tareas y registro de horas ligado a órdenes de venta).
  - `maintenance` (Mantenimiento de equipos) y `fleet` (Flotilla vehicular).
- **Módulos de la evaluación Enterprise que NO existen en Odoo Community (`uninstallable`):**
  - `helpdesk` (*Soporte al cliente*).
  - `industry_fsm` (*Servicio externo / Field Service*).
  - `planning` (*Planeación*).
  - `web_studio` (*Odoo Studio*).
  - `l10n_mx_edi` (*Timbrado CFDI 4.0 con PAC y campos SAT completos*; `l10n_mx` en Community solo incluye contabilidad base e impuestos, no timbrado ni campos `Uso CFDI` / `UNSPSC`).

---

## 2. Mapa de Módulos a Implementar (Hallazgos → Odoo 18 Community)

| Necesidad del negocio (`hallazgos.md`) | Módulo evaluado (Enterprise) | Estado actual en `infratec` | Solución a implementar en Odoo 18 Community | Fase |
| :--- | :--- | :--- | :--- | :---: |
| Clientes, proveedores y oportunidades | `Contacts`, `CRM` | Instalado | Configuración de compañía, etapas (ya creadas) y permisos | 1 y 2 |
| Cotizaciones y órdenes de venta | `Sales` (`sale_management`) | Instalado | Configurar términos, impuestos `16%` y reglas de acceso para técnicos | 2 |
| Control de refacciones y almacén | `Inventory` (`stock`) | Instalado | Configurar categorías, ubicaciones (`WH/Existencias`) y costos | 2 |
| Abastecimiento a proveedores | `Purchase` | No instalado | Instalar `purchase` y `purchase_stock` (nativos Community) | 1 |
| Directorio de técnicos y personal | `Employees` (`hr`) | No instalado | Instalar `hr` (nativo Community) | 1 |
| Horas trabajadas y facturables | `Timesheets` | No instalado | Instalar `project`, `hr_timesheet`, `sale_project`, `sale_timesheet` | 1 |
| Solicitudes, incidencias y garantías | `Helpdesk` | `uninstallable` | **Opción A:** `helpdesk_mgmt` (OCA) · **Opción B:** módulo custom en `addons/` | 3 |
| Visitas en sitio y planeación | `Planning` + `Servicio externo` | `uninstallable` | Base con `project` + `sale_timesheet` + extensión en `addons/` (traslados, materiales, firma) o OCA `fieldservice` | 3 |
| Campos técnicos, control compras y app Equipos | `Odoo Studio` | `uninstallable` | Módulo custom en `addons/` (modelos, vistas XML, seguridad y automatizaciones Python) | 3 |
| Facturación electrónica CFDI 4.0 | `Accounting` + `l10n_mx_edi` | Solo `account` + `l10n_mx` | Conector PAC + campos SAT vía OCA (`l10n-mexico`) o módulo propio en `addons/` | 4 |

---

## 3. Plan Paso a Paso de Implementación

### Paso 0: Preparación, Respaldo y Reglas de Seguridad
1. **Verificar que la pila Docker esté activa:**
   ```bash
   docker compose up -d
   docker compose ps
   ```
2. **Respaldar la base de datos antes de cada cambio relevante** (regla del proyecto):
   ```bash
   docker compose exec -T db pg_dump -U odoo -d infratec --clean --if-exists > db_dump/init.sql
   ```
3. **Configurar la empresa principal en la UI web** (`Ajustes > Empresas > My Company`):
   - Renombrar `My Company` a **`Infratech Soluciones`**.
   - Verificar moneda **`MXN`**, país **México** y dirección fiscal.
   - Mantener **entorno de pruebas** separado de datos/certificados reales (no guardar CSD reales ni contraseñas en `db_dump/init.sql`).

---

### Paso 1: Instalar los Módulos Estándar Faltantes (Nativos Community)
Estos módulos ya vienen en la imagen `odoo:18.0` y cubren Compras, Empleados, Proyectos/Horas y apoyo a Equipos/Vehículos sin requerir código externo.

1. **Instalar vía CLI dentro del contenedor `web`:**
   ```bash
   docker compose exec web odoo -d infratec -i purchase,purchase_stock,hr,project,hr_timesheet,sale_project,sale_timesheet,maintenance,fleet --stop-after-init
   docker compose restart web
   ```
   - `purchase` + `purchase_stock`: habilita órdenes de compra y recepciones automáticas (`WH/IN/...`) que actualizan `WH/Existencias`.
   - `hr`: habilita `Empleados` y `Departamentos`.
   - `project` + `hr_timesheet` + `sale_project` + `sale_timesheet`: habilita proyectos (`Interno`, `Servicio Externo`), tareas y partes de horas facturables vinculados a líneas de `sale.order`.
   - `maintenance` *(opcional recomendado)*: da soporte estándar a mantenimientos preventivos/correctivos internos.
   - `fleet` *(opcional)*: permite administrar `Van de Servicio #1` y `Van de Servicio #2`.
2. **Exportar snapshot y registrar en bitácora:**
   - Actualizar `db_dump/init.sql` con `pg_dump` y documentar la instalación en `bitacora.md`.

---

### Paso 2: Configurar los Módulos Estándar (Según `hallazgos.md`)
Realizar la configuración funcional desde la interfaz web (`http://localhost:8069`):

1. **Roles y matriz de permisos (`Ajustes > Usuarios y empresas > Usuarios`):**
   - Definir perfiles equivalentes a los 5 roles del reporte: *Dirección*, *Ventas / Coordinación*, *Técnicos de campo*, *Almacén y compras*, *Contabilidad*.
   - **Hallazgo crítico a prevenir:** no asignar permisos de *Administrador* a todos los usuarios (provoca duplicación de registros) y validar que los técnicos que cierren visitas/horas vinculadas a ventas tengan permisos suficientes sin disparar el error `Personal Order Lines` (ajustar regla de registro `ir.rule` si aplica).
2. **CRM:**
   - Confirmar las 4 etapas ya existentes en `crm_stage`: `Nuevo`, `Calificado`, `Propuesta`, `Ganado`.
3. **Ventas e Inventario:**
   - Crear las 6 categorías de producto: `Consumibles`, `Material eléctrico`, `Refacciones HVAC`, `Refacciones eléctricas`, `Refacciones mecánicas`, `Servicios técnicos`.
   - Verificar almacén `WH` y ubicación `WH/Existencias`.
   - Verificar impuestos por defecto: `16%` venta (`account_tax` id `12`) y `16%` compra (`account_tax` id `22`).
   - Verificar términos de pago (`Inmediato`, `30 días`).
4. **Proyectos y Registro de horas (base de Servicio externo):**
   - Activar en `Proyectos > Configuración`: **Hojas de horas** y **Facturable**.
   - Crear proyecto **`Servicio Externo`** (facturable, vinculado a órdenes de venta; horas sin línea de orden quedan como *No facturables*) y proyecto **`Interno`**.

---

### Paso 3: Implementar Equivalentes Community a los Módulos Enterprise (`addons/`)
En Odoo 18 Community no existen Studio, Helpdesk, Planning ni Field Service. Para cubrir exactamente lo validado en `info/hallazgos.md`, crear un módulo propio en `addons/` (p. ej. `addons/infratec_field_service/` o modularizado por área) o evaluar módulos OCA previa aprobación del equipo.

> **Nota sobre OCA:** Si se opta por módulos de terceros/OCA (como `helpdesk_mgmt` o `fieldservice`), se debe pedir aprobación previa según `standards/security.md` y eliminar cualquier carpeta `.git/` interna si se copian en `addons/`.

#### 3.1 Reemplazo de Odoo Studio (`addons/infratec_custom/`)
Implementar en Python + XML + `security/ir.model.access.csv`:

1. **Extensión de Productos (`product.template`):**
   - Pestaña `Información técnica` en formulario y 4 columnas extra en vista lista de servicios:
     - `x_brand` (`Marca`, Char — en lista)
     - `x_model` (`Modelo`, Char — en lista)
     - `x_serial_number` (`Número de serie`, Char)
     - `x_equipment_type` (`Tipo de equipo`, Selection: *Equipo eléctrico*, *Aire acondicionado*, etc. — en lista)
     - `x_maintenance_type` (`Tipo de mantenimiento`, Selection: *Instalación*, *Preventivo*, *Correctivo*, *Diagnóstico* — en lista)
     - `x_technical_diagnosis` (`Diagnóstico técnico`, Text)
     - `x_next_maintenance` (`Próximo mantenimiento`, Date)
2. **Extensión de Compras (`purchase.order`):**
   - Pestaña `Control interno`:
     - `x_urgency` (`Urgencia de compra`, Selection: *Baja*, *Media*, *Alta*)
     - `x_purchase_reason` (`Motivo de compra`, Text)
     - `x_requesting_area` (`Área solicitante`, Selection: *Mantenimiento*, etc.)
     - `x_material_type` (`Tipo de material`, Selection: *HVAC*, *Consumible*, etc.)
     - `x_required_date` (`Fecha requerida`, Date)
     - `x_critical_stock` (`Compra por stock crítico`, Boolean)
   - **Regla de aprobación en código (`button_confirm`):** si `x_urgency == 'high'`, exigir aprobación de usuario perteneciente a `purchase.group_purchase_manager` y publicar nota en el chatter antes de pasar a `Orden de compra`.
3. **App propia `Gestión de Equipos Infratech`:**
   - Modelo de etapas `infratec.equipment.stage` (`Operativo`, `Requiere mantenimiento`, `En reparación`, `Fuera de servicio`).
   - Modelo principal `infratec.equipment` heredando `mail.thread` y `mail.activity.mixin` con vista Kanban, Lista y Formulario:
     - Campos: `name`, `stage_id`, `installation_date`, `technician_id` (`hr.employee`), `tag_ids` (`Many2many`), `brand`, `model`, `serial_number`, `location`, `equipment_type`, `last_maintenance`, `next_maintenance`, `under_warranty` (`Boolean`), `warranty_end_date`, `technical_notes`, `image_1920`.
   - **Automatización en `write()`:** al cambiar `stage_id` de `Operativo` a `Requiere mantenimiento`, crear automáticamente una actividad (`mail.activity`) con vencimiento al día siguiente (`fields.Date.today() + timedelta(days=1)`), asignada al responsable y con el mensaje: *"Revisar el equipo y programar la visita de mantenimiento correspondiente."*
   - Definir permisos completos en `security/ir.model.access.csv`.

#### 3.2 Reemplazo de Helpdesk (`Soporte al cliente`)
- **Opción recomendada (mínimo desarrollo):** instalar `helpdesk_mgmt` (OCA v18) si el equipo aprueba módulos OCA.
- **Opción propia en `addons/`:** crear modelo `infratec.ticket` con etapas (`Nuevo`, `En progreso`, `Cerrado`), prioridad `0–3` estrellas, `user_id` (`Asignado a`), `partner_id` (`Cliente`), `phone`, `tag_ids`, `description`, `sla_deadline` y botón para generar cotización (`sale.order`) o tarea en `Servicio Externo`.

#### 3.3 Reemplazo de Servicio Externo y Planeación en Campo
Aprovechando `project` + `hr_timesheet` + `sale_timesheet` (instalados en el Paso 1), agregar en `addons/` únicamente las piezas faltantes frente a Enterprise:
- Campos en `project.task` para visita en sitio: `partner_id`, `equipment_id` (`infratec.equipment`), `under_warranty`, `worksheet_notes`, `customer_signature` (`Binary`), `service_state` (`Borrador`, `Programado`, `En progreso`, `Completado`), y vínculo a vehículo/herramienta asignada (`fleet.vehicle` o recursos).
- Acción en cierre de tarea para agregar automáticamente a la `sale.order` ligada el cargo de traslado (`[SRV-TRASLADO]`) y las refacciones consumidas (generando salida de almacén si aplica) y enviar copia PDF del reporte al cliente.
- Vistas `calendar` y `gantt`/lista por técnico en `project.task` (Odoo Community incluye `calendar`, `kanban`, `list` y `pivot` de forma nativa; la vista `gantt` nativa es Enterprise, por lo que en Community se usa `calendar` + `kanban`).

---

### Paso 4: Facturación Electrónica Mexicana (CFDI 4.0)
En `infratec` ya está instalado `l10n_mx` (contabilidad MX), pero **no incluye** el timbrado CFDI 4.0 (`l10n_mx_edi` es Enterprise). Para alcanzar el flujo validado en `hallazgos.md`:

1. **Definir la estrategia CFDI 4.0 en Community:**
   - **Alternativa A (académica/rápida):** integrar un módulo OCA de localización EDI MX compatible con v18 (previa aprobación) o un módulo en `addons/` con campos fiscales (`Uso CFDI`, `Régimen fiscal`, `Forma de pago`, `Método de pago`, `Clave UNSPSC`, `Objeto de impuesto`) y conexión por API REST/SOAP al PAC de pruebas (`Solución Factible` u otro PAC en modo sandbox).
   - **Alternativa B (si el alcance escolar no exige timbrado real en Community):** agregar solo los campos informativos SAT en `res.partner`, `product.template` y `account.move` y dejar documentado el conector PAC como integración externa.
2. **Requisitos previos obligatorios (hallazgo del reporte):**
   - Contar con **CSD de prueba del SAT** (p. ej. RFC de prueba `EKU9003173C9`) y contrato/sandbox de **PAC** fuera de Git (nunca subir llaves privadas reales al repositorio).

---

### Paso 5: Verificación, Pruebas y Sincronización Git
1. Instalar/actualizar cada módulo custom con:
   ```bash
   docker compose exec web odoo -d infratec -i <modulo> --stop-after-init
   docker compose exec web odoo -d infratec --test-enable --test-tags /<modulo> --stop-after-init
   docker compose restart web
   ```
2. Ejecutar una prueba punta a punta en la interfaz web (`Cliente → Ticket → Cotización → Tarea/Visita + Horas → Salida de refacción → Factura`) validando que un usuario con rol *Técnico* pueda completar su flujo sin errores de permisos.
3. Exportar el estado final de PostgreSQL y documentar en `bitacora.md`:
   ```bash
   docker compose exec -T db pg_dump -U odoo -d infratec --clean --if-exists > db_dump/init.sql
   ```
