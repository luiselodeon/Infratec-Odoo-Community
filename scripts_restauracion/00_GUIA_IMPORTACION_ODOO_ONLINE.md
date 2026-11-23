# Guía Paso a Paso de Importación Manual en Odoo Online — Infratech Soluciones (Infratec)

Esta carpeta contiene **13 archivos CSV interconectados mediante `External IDs` (`id`)** para restaurar toda la operación de **Infratech Soluciones** en una instancia gratuita de **Odoo Online** (o en Odoo local desde la interfaz web) manteniendo la trazabilidad completa entre **Contactos ↔ Inventario ↔ Compras ↔ CRM ↔ Ventas ↔ Facturación ↔ Proyectos/Horas ↔ Helpdesk ↔ Studio**.

---

## 0. Preparación Inicial en Odoo Online (3 minutos)

1. **Aplicaciones a activar al crear tu base de datos en Odoo Online:**
   - `Contactos` (`Contacts`)
   - `CRM`
   - `Ventas` (`Sales`)
   - `Facturación` / `Contabilidad` (`Invoicing` / `Accounting` con localización **México**)
   - `Inventario` (`Inventory`)
   - `Compras` (`Purchase`)
   - `Proyectos` (`Project`)
   - `Registro de horas` (`Timesheets`)
   - `Planeación` (`Planning` — incluye *Servicio externo* en Odoo Online v19)
   - `Soporte al cliente` (`Helpdesk`)
   - `Empleados` (`Employees`)
   - `Studio` *(opcional, solo si vas a recrear la app `Gestión de Equipos Infratech` y las pestañas personalizadas)*
2. **Datos de la Empresa (`Ajustes > Empresas > Mi Compañía`):**
   - **Nombre:** `Infratech Soluciones`
   - **Moneda:** `MXN`
   - **País:** `México`
   - **RFC de pruebas SAT:** `EKU9003173C9` (Régimen: `601 - General de Ley Personas Morales`).
3. **Activar Unidades de Medida (`Inventario > Configuración > Ajustes`):**
   - Marca la casilla **Unidades de medida y embalajes** (*Units of Measure*) y haz clic en **Guardar** (necesario para importar productos en metros `m` y servicios en `Horas`).

> **Cómo importar cualquier archivo en Odoo Online:**
> En la vista de lista o kanban del módulo correspondiente, haz clic en el ícono de **engranaje (`⚙ Acciones`)** arriba a la izquierda (o en el menú `Favoritos`) → **`Importar registros`** → **`Subir archivo de datos`** → selecciona el `.csv` → en el panel izquierdo (**Formato**), verifica **`Separador de miles: Ninguno`** (o `Coma`) y **`Separador de decimales: Punto`** → haz clic en **`Probar`** y luego en **`Importar`**.

---

## Orden Estricto de Importación (1 al 13)

### Paso 1A: Empresas (Clientes Corporativos y Proveedor)
- **Archivo:** `01_contactos_clientes_proveedores.csv`
- **Dónde importarlo:** App **`Contactos`** → `⚙` → `Importar registros`.
- **Qué crea:**
  - Las **10 empresas cliente** (`comp_el_fogon`, `comp_hosp_metro`, `comp_almacenes_norte`, etc.) con `company_type = company`.
  - El cliente fiscal **`FRIGORIFICOS DEL BAJIO`** (`partner_frigorificos`).
  - El proveedor **`Refacciones Industriales del Bajío`** (`partner_prov_rib`).

### Paso 1B: Contactos Individuales (Enlazados a su Empresa)
- **Archivo:** `01b_contactos_personas.csv`
- **Dónde importarlo:** App **`Contactos`** → `⚙` → `Importar registros` *(después de haber importado el Paso 1A)*.
- **Qué crea y conecta:**
  - Los **10 contactos comerciales** (`partner_mariana_solis`, `partner_carlos_mendoza`, `partner_roberto_tellez`, etc.) con `company_type = person`, automáticamente anidados dentro de su empresa gracias a la columna `parent_id/id`.

---

### Paso 2: Categorías de Producto
- **Archivo:** `02_inventario_categorias.csv`
- **Dónde importarlo:** App **`Inventario`** → `Configuración` → `Categorías de productos` → `⚙` → `Importar registros`.
- **Qué crea:** Las 6 categorías (`Consumibles`, `Material eléctrico`, `Refacciones HVAC`, `Refacciones eléctricas`, `Refacciones mecánicas`, `Servicios técnicos`).

---

### Paso 3: Catálogo de Productos, Refacciones y Servicios Técnicos
- **Archivo:** `03_inventario_productos_y_servicios.csv`
- **Dónde importarlo:** App **`Inventario`** → `Productos` → `Productos` → `⚙` → `Importar registros`.
- **Nota sobre columnas de Studio (`x_studio_...`):**
  - Si **aún no has creado** los campos personalizados en Studio (`Marca`, `Modelo`, `Número de serie`, `Tipo de equipo`, `Tipo de mantenimiento`, `Diagnóstico técnico`, `Próximo mantenimiento`), en la pantalla de importación simplemente deja esas 7 últimas columnas como **`No importar`** (o créalos antes con Studio).
- **Qué conecta:**
  - Crea los **14 productos almacenables** (`is_storable = 1`) enlazados a su categoría (`categ_id/id`) y **con `Refacciones Industriales del Bajío` (`partner_prov_rib`) ya asignado en su pestaña Compras (`seller_ids/partner_id/id`)** con su costo real. Así puedes comprar cualquier refacción del catálogo de inmediato.
  - Crea los **7 servicios técnicos** (`[SER-DIAG-001]`, `[SRV-TRASLADO]`, `Servicio externo`, `[SER-INST-ELEC-001]`, etc.) con sus precios de venta.
  - **Impuestos (`16%`):** Se omiten en el CSV para evitar ambigüedad con los múltiples impuestos `16%` de `l10n_mx` (Odoo asigna automáticamente el `16%` de venta y `16%` de compra configurados por defecto en *Contabilidad > Ajustes > Impuestos predeterminados*).

---

### Paso 4A: Departamentos (`Operaciones` y `Research & Development`)
- **Archivo:** `04_departamentos.csv`
- **Dónde importarlo:** App **`Empleados`** → `Configuración` → `Departamentos` → `⚙` → `Importar registros`.
- **Qué crea:** `Operaciones` (`dept_operaciones`) y `Research & Development` (`dept_rd`). *(`Administración` ya viene creado por defecto en Odoo, por lo que no se duplica.)*

### Paso 4B: Empleados
- **Archivo:** `04b_empleados.csv`
- **Dónde importarlo:** App **`Empleados`** → `⚙` → `Importar registros` *(después del Paso 4A)*.
- **Qué crea:** Los **6 empleados reales de Infratech** (`emp_andrea_torres`, `emp_carlos_mendoza`, `emp_jose_perez`, `emp_luis_hernandez`, `emp_marco_rivas`, `emp_sofia_garza`) enlazados a sus departamentos sin basura demo.

---

### Paso 5: Inventario Inicial en `WH/Existencias` (148 unidades)
- **Archivo:** `05_inventario_stock_inicial.csv`
- **Dónde importarlo:** App **`Inventario`** → `Operaciones` → `Ajustes de inventario` *(Físico)* → `⚙` → `Importar registros`.
- **Acción después de importar:**
  - Selecciona las 14 líneas importadas y haz clic en el botón superior **`Aplicar todo`** (o `Aplicar`).
- **Resultado:** Tu almacén `WH/Existencias` tendrá exactamente las **148.00 unidades iniciales** del reporte (`Motor 1/4 HP = 2`, `Relevador térmico = 3`, `Termostato digital = 3`, etc.).

---

### Paso 6: Órdenes de Compra (`P00001` y `P00002`) — ¡Prueba la interconexión con Inventario!
- **Archivo:** `06_compras_ordenes.csv`
- **Dónde importarlo:** App **`Compras`** → `Órdenes` → `Solicitudes de cotización` → `⚙` → `Importar registros`.
  - *(Si no has creado las columnas de Studio `x_studio_...`, déjalas en `No importar`).*
- **Acción después de importar (flujo en vivo):**
  1. Abre **`P00001`** (`$ 13,700.00` + IVA = **`$ 15,892.00 MXN`** con `Refacciones Industriales del Bajío`).
  2. Haz clic en **`Confirmar orden`**.
  3. Haz clic arriba en el botón inteligente **`Recepción (1)`** (`WH/IN/00001`) y presiona **`Validar`**.
- **Resultado interconectado:** Si regresas a **`Inventario > Productos`**, verás que tus existencias subieron solas de **148 a 168 unidades** (`Motor 1/4 HP: 2 → 7`, `Relevador térmico: 3 → 13`, `Termostato digital: 3 → 8`).

---

### Paso 7: Oportunidades CRM (10 oportunidades)
- **Archivo:** `07_crm_oportunidades.csv`
- **Dónde importarlo:** App **`CRM`** → `Ventas` → `Mi flujo` → `⚙` → `Importar registros`.
- **Qué conecta:** Crea las **10 oportunidades** distribuidas en `Nuevo` (`$305k`), `Calificado` (`$245k`), `Propuesta` (`$545k`) y `Ganado` (`$1,110k`), enlazadas directamente a cada contacto del Paso 1 (`partner_id/id`).

---

### Paso 8: Cotizaciones y Órdenes de Venta (`S00001` a `S00012`)
- **Archivo:** `08_ventas_cotizaciones_y_ordenes.csv`
- **Dónde importarlo:** App **`Ventas`** → `Órdenes` → `Cotizaciones` → `⚙` → `Importar registros`.
- **Qué conecta:**
  - Enlaza cada cotización con su **Cliente (`partner_id/id`)**, con su **Oportunidad CRM (`opportunity_id/id`)** y con los **Productos/Servicios reales del catálogo (`order_line/product_id/id`)**.
  - Incluye **`S00001`** (`$522,000.00`), **`S00003`** (`$110,200.00`), **`S00005`** (`$719,200.00`), **`S00006`** (`$150,800.00`), **`S00009`** (`$55,680.00`) y **`S00012`** (`FRIGORIFICOS DEL BAJIO` por **`$1,696.50 MXN`** con Diagnóstico, Traslado y 0.25 h de Servicio externo).
- **Acción recomendada después de importar:**
  - Abre `S00005`, `S00008`, `S00010` y **`S00012`** y haz clic en **`Confirmar`** para pasarlas a estado **`Orden de venta`**.
  - En `S00001` y `S00003` puedes hacer clic en **`Enviar por correo electrónico`** (o `Marcar como cotización enviada`) para dejarlas en **`Cotización enviada`**.

---

### Paso 9: Factura de Cliente (`INV/2026/00001`)
Tienes **dos formas** de crearla en Odoo Online:
- **Opción A (Recomendada — 100% interconectada desde Ventas):**
  1. Abre la orden confirmada **`S00012`** (`FRIGORIFICOS DEL BAJIO`).
  2. En la línea de `Servicio externo`, pon `Entregado = 0.25` (o registra las `0.25 h` en el Paso 10).
  3. Haz clic en **`Crear factura`** → **`Factura regular`** → **`Confirmar`**. Quedará ligada al botón inteligente de `S00012` por **`$ 1,696.50 MXN`**.
- **Opción B (Importación directa por CSV):**
  - Importa `09_facturacion_clientes.csv` en **`Facturación > Clientes > Facturas`**.

---

### Paso 10A: Proyecto `Servicio externo`
- **Archivo:** `10a_proyectos.csv`
- **Dónde importarlo:** App **`Proyectos`** → `⚙` → `Importar registros`.
- **Qué crea:** El proyecto **`Servicio externo`** con `Hojas de horas` y `Facturable` activados (`Interno` ya viene creado por defecto en Odoo).

### Paso 10B: Tareas de los Proyectos
- **Archivo:** `10b_tareas.csv`
- **Dónde importarlo:** App **`Proyectos`** → `Tareas` → `⚙` → `Importar registros` *(o dentro de `Mis tareas`, después del Paso 10A)*.
- **Qué crea:** `Gestión de Inventarios` y `Facturación y Cierre de Órdenes` (en `Interno`), y `Mantenimiento Preventivo` (en `Servicio externo`).

### Paso 10C: Registro de Horas (`Timesheets`)
- **Archivo:** `10_proyectos_tareas_y_horas.csv`
- **Dónde importarlo:** App **`Registro de horas`** (`Timesheets`) → `Horas registradas` → `Todas las horas` → `⚙` → `Importar registros` *(verificando `Separador de miles: Ninguno` y `Separador de decimales: Punto` en el panel izquierdo)*.
- **Qué conecta:** Carga las horas de septiembre y octubre 2026 enlazadas a cada empleado del Paso 4B (`Andrea Torres` 10h, `Carlos Mendoza` 8.5h, `José Pérez` 6.25h, `Luis Hernández` 27.5h, `Marco Rivas` 54h, `Sofía Garza` 42h), incluyendo el registro de **`0.25 h`** de `FRIGORIFICOS DEL BAJIO`.

---

### Paso 11: Tickets de Soporte al Cliente (`Helpdesk`)
- **Archivo:** `11_helpdesk_tickets.csv`
- **Dónde importarlo:** App **`Soporte al cliente`** (`Helpdesk`) → `Tickets` → `Todos los tickets` → `⚙` → `Importar registros`.
- **Qué conecta:** Crea los **6 tickets de soporte** enlazados al equipo `Atención al cliente` y a los clientes del Paso 1 (`Ing. Carlos Mendoza`, `Ing. Roberto Téllez`, `Arq. Valeria Garza`, `Mariana Solís`, `Patricia Cuevas`, `Jorge Hernández`), por lo que aparecerán en la ficha de cada cliente.

---

### Paso 12: Recursos y Materiales de Planeación
- **Archivo:** `13_planeacion_materiales.csv`
- **Dónde importarlo:** App **`Planeación`** (`Planning`) → `Configuración` → `Materiales` (o `Recursos`) → `⚙` → `Importar registros`.
- **Qué crea:** Los 5 recursos materiales (`Cámara Termográfica Industrial`, `Kit de Diagnóstico...`, `Bomba de Vacío...`, `Van de Servicio #1` y `Van de Servicio #2`).

---

### Paso 13 (Opcional): App Studio `Gestión de Equipos Infratech`
- **Archivo:** `12_studio_equipos.csv`
- **Dónde importarlo:** Si creas con **Odoo Studio** la app `Gestión de Equipos Infratech` con sus 4 etapas (`Operativo`, `Requiere mantenimiento`, `En reparación`, `Fuera de servicio`), importa este archivo en la vista lista de **`Equipos`**.
- **Qué conecta:** Carga los 4 equipos (uno en cada etapa, incluyendo el **`Tablero eléctrico principal`** de `Schneider Electric`) enlazados a los técnicos responsables del Paso 4 (`emp_marco_rivas`, `emp_sofia_garza`, `emp_luis_hernandez`, `emp_jose_perez`).
