# Guía Exacta de Datos Migrables a la Base de Datos Existente (`infratec`)

Documento de referencia basado en [hallazgos.md](hallazgos.md) y en la inspección directa de la base de datos PostgreSQL `infratec` actual (**Odoo 18 Community Edition**).

---

## 1. Estado Actual de la Base de Datos `infratec`

Antes de migrar cualquier registro, esto es lo que **ya existe** hoy en PostgreSQL:

| Tabla / Modelo | Registros actuales | Detalle observado |
| :--- | :---: | :--- |
| `res_company` (`res.company`) | `1` | `id=1`, nombre actual `My Company`, moneda `MXN` (`currency_id=33`), país México (`156`) |
| `res_users` (`res.users`) | `5` | `luisyroy7@gmail.com` (`id=2`, Admin) + usuarios del sistema (`OdooBot`, `public`, templates) |
| `res_partner` (`res.partner`) | `6` | Solo socios internos del sistema/admin (`0` clientes y `0` proveedores) |
| `crm_stage` (`crm.stage`) | `4` | Ya existen: `1: Nuevo`, `2: Calificado`, `3: Propuesta`, `4: Ganado` |
| `product_category` (`product.category`) | `3` | Solo base: `All`, `Saleable`, `Expenses` |
| `product_template` / `product_product` | `0` | Vacío |
| `crm_lead` (`crm.lead`) | `0` | Vacío |
| `sale_order` (`sale.order`) | `0` | Vacío |
| `account_move` (`account.move`) | `0` | Vacío |
| `stock_warehouse` / `stock_location` | `1` / `16` | Almacén `WH` (`My Company`) y ubicación `WH/Existencias` (`id=8`) ya existen |
| `stock_quant` (`stock.quant`) | `0` | Vacío (sin existencias iniciales) |
| `account_tax` (`account.tax`) | `33` | Incluye `16%` venta (`id=12`), `16%` compra (`id=22`), IEPS y retenciones MX |
| `account_payment_term` | `10` | Incluye `Pago inmediato` (`id=1`), `15 días` (`id=2`), `30 días` (`id=4`) |
| `uom_uom` | `25+` | Incluye `Unidades` (`id=1`), `Horas` (`id=4`), `m` (`id=6`), `L` (`id=11`) |
| `purchase_order`, `hr_employee`, `project_project` | **No existen** | Tablas ausentes porque `purchase`, `hr` y `project` aún no están instalados |

---

## 2. Clasificación Exacta de Datos Migrables

Los datos extraídos de [hallazgos.md](hallazgos.md) se dividen en **tres bloques** según el estado actual de la base de datos:
- **Bloque A:** Migrables **de inmediato** (los modelos y tablas ya existen en `infratec`).
- **Bloque B:** Migrables **después de instalar módulos estándar Community** (`purchase`, `purchase_stock`, `hr`, `project`, `hr_timesheet`, `sale_project`, `sale_timesheet`).
- **Bloque C:** Migrables **solo después de implementar módulos custom en `addons/` o OCA** (equivalentes a Studio, Helpdesk, Field Service/Planning y CFDI 4.0).

---

## Bloque A — Datos Migrables INMEDIATAMENTE a la BD Actual

### A.1 Actualización de Compañía (`res.company`)
- **Registro existente `id=1`:**
  - `name`: `Infratech Soluciones` *(actualmente `My Company`)*
  - `currency_id`: `MXN` *(ya configurado)*
  - `country_id`: `México` *(ya configurado)*
  - `vat`: RFC de pruebas SAT `EKU9003173C9` *(solo para entorno de pruebas; no usar RFC/CSD productivos en Git)*

### A.2 Categorías de Producto (`product.category`)
Migrar las **6 categorías** documentadas en `hallazgos.md` §3.7:
1. `Consumibles`
2. `Material eléctrico`
3. `Refacciones HVAC`
4. `Refacciones eléctricas`
5. `Refacciones mecánicas`
6. `Servicios técnicos`

### A.3 Contactos: Clientes, Contactos de Cliente y Proveedor (`res.partner`)
Todos los siguientes registros son migrables directamente a `res.partner`:

1. **Empresas cliente y contactos comerciales (10 de CRM/Ventas):**
   - `Cadena de Restaurantes El Fogón` *(nombre parcial en captura)* — contacto `Mariana Solís`
   - `Hotel Boutique Quinta Real` *(parcial)* — contacto `Gerardo Ortiz`
   - `Edificio Corporativo Torre Nova` — contacto `Arq. Valeria Garza`
   - `Panificadora Industrial San José` — contacto `Patricia Cuevas`
   - `Supermercados La Canasta` — contacto `Jorge Hernández`
   - `Hospital Metropolitano` — contacto `Ing. Carlos Mendoza` *(teléfono aprox. `+52 55 4123 8901`)*
   - `Planta Manufacturera Queretana` *(parcial)* — contacto `Lic. Fernando Rivas`
   - `Laboratorios Farmacéuticos Biosa` *(parcial)* — contacto `Dra. Claudia Vázquez`
   - `Centro Logístico Almacenes del Norte` — contacto `Ing. Roberto Téllez`
   - `Impresora Textil del Bajío` *(parcial)* — contacto `Ing. Marco/Mario Saldaña` *(confirmar nombre de pila)*
2. **Cliente fiscal validado (1):**
   - `FRIGORIFICOS DEL BAJIO`
   - Dirección: `Av. de la Luz 1500, C.P. 76120, Querétaro (MX), México`
   - `vat` (RFC): `FBA150310A...` *(advertencia: los últimos caracteres son ilegibles en captura; completar manualmente antes de validar CFDI)*
3. **Proveedor validado (1):**
   - `Refacciones Industriales del Bajío` *(con `supplier_rank = 1` y término de pago `30 días`)*

### A.4 Catálogo de Productos y Servicios (`product.template`)
Migrar **15 productos/refacciones/mano de obra** + **servicios técnicos documentados** (todos con impuesto de venta `16%` id `12` y compra `16%` id `22`):

| Referencia / Nombre | Tipo en Odoo | UoM (`uom_uom`) | Costo estándar (`standard_price`) | Precio venta (`list_price`) | Nota de fidelidad (`hallazgos.md`) |
| :--- | :--- | :--- | ---: | ---: | :--- |
| `Banda de transmisión A-42` | Almacenable (`consu` con `is_storable=True` en v18) | `Unidades` | `$ 210.00` | Por definir | Exacto |
| `Cable eléctrico industrial 10 AWG` | Almacenable | `m` | `~$ 27.00` | Por definir | Costo aproximado en captura |
| `Cable eléctrico industrial 12 AWG` | Almacenable | `m` | `$ 18.00` | Por definir | Exacto |
| `Contactor eléctrico 32A` | Almacenable | `Unidades` | `$ 280.00` | Por definir | Exacto |
| `Filtro HVAC 20x20` | Almacenable | `Unidades` | `$ 120.00` | Por definir | Exacto |
| `Fusible industrial 30A` | Almacenable | `Unidades` | `~$ 55.00–65.00` | Por definir | Rango en captura; fijar valor único antes de importar |
| `Interruptor termomagnético 40A` | Almacenable | `Unidades` | `$ 190.00` | Por definir | Exacto |
| `Kit de limpieza HVAC` | Almacenable | `Unidades` | `$ 220.00` | Por definir | Exacto |
| `Lubricante industrial 1L` | Almacenable | `Unidades` | `$ 140.00` | Por definir | Exacto |
| `Motor de ventilador 1/4 HP` | Almacenable | `Unidades` | `$ 1,250.00` | Por definir | Exacto |
| `Relevador térmico` | Almacenable | `Unidades` | `$ 420.00` | Por definir | Exacto |
| `Rodamiento industrial 6204` | Almacenable | `Unidades` | `$ 160.00` | Por definir | Exacto |
| `Sensor de temperatura` | Almacenable | `Unidades` | `$ 300.00` | Por definir | Exacto |
| `Termostato digital` | Almacenable | `Unidades` | `$ 650.00` | Por definir | Exacto |
| `Mano de obra técnica especializada` | Servicio | `Horas` | `~$ 200.00–280.00` | Por definir | Rango en captura; fijar valor único |
| `[SER-DIAG-001] Diagnóstico técnico en sitio` | Servicio | `Unidades` | — | `$ 850.00` | Exacto (`S00012`) |
| `[SRV-TRASLADO] Cargos por traslado` | Servicio (`Servicios técnicos`) | `Unidades` | `$ 180.00` | `$ 450.00` | Exacto (`S00012` / §3.4) |
| `Servicio externo` | Servicio | `Horas` | — | `$ 650.00` | Exacto (`S00012`) |
| `[SER-INST-ELEC-001] Instalación eléctrica especializada` | Servicio | `Unidades` | — | Por definir | Nombre/código exacto (§3.10.A) |
| `Instalación de aire acondicionado` | Servicio | `Unidades` | — | Por definir | Nombre exacto (§3.10.A) |
| `Mantenimiento preventivo HVAC` | Servicio | `Unidades` | — | Por definir | Nombre exacto (§3.10.A) |

> **Nota técnica Odoo 18:** En Odoo 18 el antiguo `detailed_type='product'` se migró a `type='consu'` con `is_storable=True` para productos almacenables y `type='service'` para servicios.

### A.5 Inventario Inicial en `WH/Existencias` (`stock.quant`)
Se pueden migrar exactamente los **14 saldos iniciales** (total **`148.00`** unidades al `22/09/2026`):
- `Banda de transmisión A-42`: `4.00`
- `Cable eléctrico industrial 10 AWG`: `35.00 m`
- `Cable eléctrico industrial 12 AWG`: `50.00 m`
- `Contactor eléctrico 32A`: `5.00`
- `Filtro HVAC 20x20`: `8.00`
- `Fusible industrial 30A`: `10.00`
- `Interruptor termomagnético 40A`: `6.00`
- `Kit de limpieza HVAC`: `5.00`
- `Lubricante industrial 1L`: `7.00`
- `Motor de ventilador 1/4 HP`: `2.00`
- `Relevador térmico`: `3.00`
- `Rodamiento industrial 6204`: `6.00`
- `Sensor de temperatura`: `4.00`
- `Termostato digital`: `3.00`

> **Regla crítica para evitar duplicación:** Si posteriormente se migra y recibe la orden de compra **`P00001`** (`WH/IN/00001`), el stock subirá automáticamente a `168.00` unidades (`Motor 7`, `Relevador 13`, `Termostato 8`). **No** cargar `168.00` como inventario inicial si también se va a registrar la recepción de `P00001`.

### A.6 Oportunidades CRM (`crm.lead`)
Las **10 oportunidades** son migrables directamente usando las 4 etapas ya existentes (`crm_stage` ids `1`–`4`):

| `name` (Oportunidad) | `partner_id` (Contacto) | `stage_id` | `expected_revenue` (MXN) | `priority` |
| :--- | :--- | :--- | ---: | :---: |
| Cadena de Restaurantes El Fogón | Mariana Solís | `Nuevo` (`1`) | `185000` *(aprox.)* | `2` (`★★☆`) |
| Hotel Boutique Quinta Real | Gerardo Ortiz | `Nuevo` (`1`) | `48000` *(aprox.)* | `1` (`★☆☆`) |
| Edificio Corporativo Torre Nova | Arq. Valeria Garza | `Nuevo` (`1`) | `72000` *(aprox.)* | `1` (`★☆☆`) |
| Panificadora Industrial San José | Patricia Cuevas | `Calificado` (`2`) | `130000` *(aprox.)* | `2` (`★★☆`) |
| Supermercados La Canasta | Jorge Hernández | `Calificado` (`2`) | `115000` *(aprox.)* | `1` (`★☆☆`) |
| Hospital Metropolitano | Ing. Carlos Mendoza | `Propuesta` (`3`) | `450000` *(aprox.)* | `3` (`★★★`) |
| Planta Manufacturera Queretana | Lic. Fernando Rivas | `Propuesta` (`3`) | `95000` *(aprox.)* | `2` (`★★☆`) |
| Laboratorios Farmacéuticos Biosa | Dra. Claudia Vázquez | `Ganado` (`4`) | `280000` *(aprox.)* | `3` (`★★★`) |
| Centro Logístico Almacenes del Norte | Ing. Roberto Téllez | `Ganado` (`4`) | `620000` *(aprox.)* | `3` (`★★★`) |
| Impresora Textil del Bajío | Ing. Marco/Mario Saldaña | `Ganado` (`4`) | `210000` | `2` (`★★☆`) |

### A.7 Órdenes de Venta y Cotizaciones (`sale.order` + `sale.order.line`)
- **Totalmente migrable con líneas exactas (`S00012`):**
  - Cliente: `FRIGORIFICOS DEL BAJIO` · Fecha: `2026-09-23` · Impuesto `16%` en todas las líneas:
    1. `[SER-DIAG-001]` × `1.00` Unidades × `$ 850.00`
    2. `[SRV-TRASLADO]` × `1.00` Unidades × `$ 450.00`
    3. `Servicio externo` × `0.25` Horas × `$ 650.00`
  - Subtotal: `$ 1,462.50` · IVA: `$ 234.00` · Total: `$ 1,696.50 MXN`.
- **Parcialmente migrables (`S00001`–`S00010`):**
  - Se conocen clientes, estados y totales de **`S00001`** (`Ing. Carlos Mendoza`, `$ 522,000.00`, `Cotización enviada`), **`S00003`** (`Lic. Fernando Rivas`, `30 días`, subtotal `~$ 95,000.00`, total `$ 110,200.00`, `Cotización enviada`), **`S00006`** (`Patricia Cuevas`, `~$ 150,800.00`, `Cotización`), **`S00009`** (`Gerardo Ortiz`, `~$ 55,680.00`, `Cotización`) y **`S00005` / `S00008`** (`Ing. Roberto Téllez`, `~$ 719,200.00`, `Orden de venta`).
  - **Restricción:** En `hallazgos.md` no figuran las líneas de producto individuales de `S00001`–`S00010` ni los importes de las órdenes de `Dra. Claudia Vázquez`, `Ing. Marco/Mario Saldaña`, `Jorge Hernández`, `Arq. Valeria Garza` y `Mariana Solís`. Para migrarlas a `sale.order` con integridad contable se debe definir al menos una línea de producto/servicio por orden.

### A.8 Factura de Cliente (`account.move`)
- **`INV/2026/00001`** (originada desde `S00012`):
  - Cliente: `FRIGORIFICOS DEL BAJIO` · Fecha: `2026-09-23` · Moneda: `MXN`
  - Líneas: `[SER-DIAG-001]` (`$ 850.00`), `[SRV-TRASLADO]` (`$ 450.00`), `Servicio externo` (`0.25 h × $ 650.00 = $ 162.50`) + IVA `16%` (`$ 234.00`) = **`$ 1,696.50 MXN`**.
  - *Nota:* Los atributos CFDI (`Uso CFDI G03`, `Forma de pago 03`, `Método PUE`) aún no tienen columna en `account_move` hasta agregar extensión CFDI (Bloque C).

---

## Bloque B — Datos Migrables tras Instalar Módulos Estándar Community

Requieren instalar primero: `purchase`, `purchase_stock`, `hr`, `project`, `hr_timesheet`, `sale_project`, `sale_timesheet` (Paso 1 de [plan_implementacion_modulos.md](plan_implementacion_modulos.md)).

### B.1 Departamentos, Empleados y Usuarios (`hr.department`, `hr.employee`, `res.users`)
- **Departamentos (3):** `Administración`, `Operaciones`, `Research & Development`.
- **Empleados propios de Infratech (6):**
  1. `Andrea Torres` (Inventarios)
  2. `Carlos Mendoza` (Compras/Ventas)
  3. `José Pérez`
  4. `Luis Hernández` (Técnico de Campo)
  5. `Marco Rivas` (Técnico)
  6. `Sofía Garza` (Técnico Especialista)
- **Usuarios (`res.users`):** crear cuentas para los operadores/asignados visibles en los datos (`Luis Alberto Arias Llaguno`, `David Ceballos`, `Ana Sofía`, `Jesús`), definiendo sus roles sin otorgar permisos globales de Administrador.

### B.2 Órdenes de Compra (`purchase.order` + `purchase.order.line`)
- **`P00001`** (migrable al 100% con sus 3 líneas exactas):
  - Proveedor: `Refacciones Industriales del Bajío` · Términos: `30 días` · Fecha recepción: `2026-09-22` (`WH/IN/00001`) · Impuesto `16%` compra (`id=22`):
    1. `Motor de ventilador 1/4 HP` × `5.00` × `$ 1,250.00` = `$ 6,250.00`
    2. `Relevador térmico` × `10.00` × `$ 420.00` = `$ 4,200.00`
    3. `Termostato digital` × `5.00` × `$ 650.00` = `$ 3,250.00`
  - Subtotal: `$ 13,700.00` · IVA: `$ 2,192.00` · Total: `$ 15,892.00 MXN`.
- **`P00002`:** Solo consta que fue un reemplazo urgente de motor en campo; falta producto exacto, cantidad y monto para migrarla completa.

### B.3 Proyectos, Tareas y Horas (`project.project`, `project.task`, `account.analytic.line`)
- **Proyectos (2):** `Interno` y `Servicio Externo` (facturable).
- **Tareas confirmadas:** `Gestión de Inventarios`, `Facturación y Cierre de Órdenes` (en `Interno`); `Mantenimiento Preventivo` (en `Servicio Externo`).
- **Partes de horas (`account.analytic.line`):**
  - Totales exactos documentados (para cargar como resumen histórico o cierre mensual si se desea conservar el acumulado):
    - `Andrea Torres`: `8h` (sept 2026) + `2h` (oct 2026) = `10h`
    - `Carlos Mendoza`: `6h 30min` (sept) + `2h` (oct) = `8h 30min`
    - `José Pérez`: `6h 15min` (sept)
    - `Sofía Garza`: `~30h` (sept) + `12h` (oct) = `42h` (total confirmado `42h`)
    - Registro ligado a `S00012`: `0.25 h` (`15 min`) el `2026-09-23` para `FRIGORIFICOS DEL BAJIO`.
  - **Incompletos en captura (requieren validación manual antes de migrar):** `Luis Hernández` (`~20h–30h 30min` sept + `2h` oct) y `Marco Rivas` (`~4xh` sept + `12h` oct).

---

## Bloque C — Datos Migrables tras Implementar Módulos Custom (`addons/`) u OCA

Estos datos **no tienen tabla o columna** en Odoo 18 Community estándar hasta desarrollar o instalar los módulos del Paso 3 y Paso 4 de [plan_implementacion_modulos.md](plan_implementacion_modulos.md):

1. **Campos técnicos en Productos (`Información técnica`):**
   - Registro `[SER-INST-ELEC-001]`: `Marca = Schneider Electric`, `Modelo = EasyPact ...100`, `Tipo de equipo = Equipo eléctrico`, `Tipo de mantenimiento = Instalación`, `Diagnóstico técnico` y `Próximo mantenimiento = 2027-09-20`.
   - Valores de ejemplo adicionales (`Siemens`, `Aire acondicionado`, `Preventivo`, `Correctivo`, `Diagnóstico`).
2. **Campos de Control Interno en Compras:**
   - Para `P00001`: `Urgencia = Alta`, `Área = Mantenimiento`, `Tipo = HVAC`, `Fecha requerida = 2026-09-25`, `Stock crítico = True` + motivo textual.
   - Para `P00002`: `Urgencia = Alta`, `Área = Mantenimiento`, `Tipo = Consumible`, `Fecha requerida = 2026-09-25`, `Stock crítico = True` + nota `@Ana Sofía, Aprobado`.
3. **App `Gestión de Equipos Infratech` (4 equipos, uno por etapa):**
   - Etapas: `Operativo`, `Requiere mantenimiento`, `En reparación`, `Fuera de servicio`.
   - Registro con detalle completo: **`Tablero eléctrico principal`** (etapa `Requiere mantenimiento`, `Marca: Schneider Electric`, `Modelo: EasyPact ...100`, `Tipo: Equipo eléctrico`, `Garantía vigente: False`). Los otros 3 equipos solo cuentan con conteo (1 por etapa) en `hallazgos.md`.
4. **Tickets de Soporte / Helpdesk (3 legibles de 6):**
   - `Fuga de agua en bandeja de condensados - Quirófano 2` (`★★★`, `En progreso`, `Luis Alberto Arias Llaguno`, `Ing. Carlos Mendoza`).
   - `Falla en transferencia automática (ATS) durante prueba semanal de planta de emergencia` (`★★★`, `En progreso`, `David Ceballos`, `Ing. Roberto Téllez`).
   - `Ruido anormal por vibración en compresor de Chiller Torre A` (`★★☆`, `En progreso`, `Ana Sofía`, `Arq. Valeria Garza`).
5. **Recursos / Materiales y Visita en Sitio (Planeación / Servicio Externo):**
   - Materiales/vehículos: `Cámara Termográfica Industrial` (`Sofía Garza`), `Van de Servicio #1` (`Marco Rivas`), `Van de Servicio #2` *(si se instala `fleet`, las vans pueden migrarse en `fleet.vehicle`)*.
   - Visita validada: `FRIGORIFICOS DEL BAJIO - Técnico` (hoja `Instalación CONGELADOR`, ligada a `S00012`, `Bajo garantía = False`).
6. **Datos fiscales CFDI 4.0:**
   - Clave UNSPSC `72151207`, Claves de unidad SAT `H87` y `LH`, Objeto de impuesto `02`, Uso CFDI `G03`, Régimen fiscal `General de Ley Personas Morales`, Forma/Método de pago `03` / `PUE`, serie global `GINV/` y CSD de prueba SAT (`EKU9003173C9`).

---

## 3. Datos que NO Deben Migrarse (o Requieren Depuración Previa)

1. **Registros demo de Odoo Enterprise:** `Michael Williams` y los 2 empleados demo adicionales con fotografía.
2. **Registros con captura ilegible en `hallazgos.md` sin fuente original:**
   - Líneas y montos faltantes de `S00002`, `S00004`, `S00007`, `S00010` y resto de las 10 cotizaciones sin total visible.
   - 3 tickets adicionales sin título legible (clientes `Mariana Solís`, `Patricia Cuevas`, `Jorge Hernández`).
   - Recurso `Kit ...` (nombre truncado) y el recurso adicional sin nombre de la lista `Materiales`.
   - Últimos caracteres faltantes del RFC de `FRIGORIFICOS DEL BAJIO` (`FBA150310A...`) y número de serie de `[SER-INST-ELEC-001]`.
   - Horas borrosas de `Luis Hernández` (`~20h–30h 30min`) y `Marco Rivas` (`~4xh`).
3. **Credenciales y certificados productivos:** No migrar llaves CSD reales, contraseñas de PAC ni datos personales reales de clientes a `db_dump/init.sql`.

---

## 4. Orden Recomendado y Mecanismo de Carga en Este Repositorio

Para respetar las claves foráneas de Odoo y mantener la migración reproducible en Git:

1. **Orden estricto de carga:**
   `Compañía (res.company)` → `Categorías (product.category)` → `Contactos y Proveedor (res.partner)` → `Productos y Servicios (product.template)` → `Inventario inicial (stock.quant)` *(o `P00001` + recepción, sin duplicar)* → `Oportunidades (crm.lead)` → `Empleados y Usuarios (hr.employee / res.users)` → `Proyectos y Tareas` → `Órdenes de Venta (sale.order)` → `Facturas (account.move)` → `Datos custom (addons/)`.
2. **Mecanismo recomendado en este repo (Seed Module):**
   - Empaquetar los datos maestros limpios (Bloques A y B) dentro de un módulo de solo datos en `addons/` (p. ej. `addons/infratec_seed/`) usando archivos CSV por modelo o XML con `<data noupdate="1">` e IDs externos estables, tal como indica `addons/GEMINI.md`.
   - Para datos transaccionales únicos (cotizaciones históricas, facturas o importación puntual desde Excel), usar la función estándar **Importar registros (CSV/XLSX)** en la interfaz web de Odoo y luego exportar `db_dump/init.sql` con `pg_dump`.
