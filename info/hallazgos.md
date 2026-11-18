# Hallazgos de Implementación y Evaluación de Odoo — Infratech Soluciones (Infratec)

Documento técnico derivado del [Reporte de Evaluación de Odoo para la Implementación de un ERP en una Industria Específica](Reporte%20de%20Evaluaci%C3%B3n%20de%20Odoo%20para%20la%20Implementaci%C3%B3n%20de%20un%20ERP%20en%20una%20Industria%20Espec%C3%ADfica.md) (incluyendo el texto y las 52 capturas de evidencia de la instancia evaluada).

---

## 1. Contexto de la Prueba y Entorno Evaluado

- **Empresa evaluada:** **Infratech Soluciones** (*"Equipos que hacen tu negocio funcionar"*), giro de venta, instalación y mantenimiento de sistemas HVAC/aire acondicionado, equipos eléctricos, maquinaria comercial y equipos industriales.
- **Instancia de evaluación:** `https://infratech-soluciones.odoo.com` (Odoo Online / Enterprise en versión de prueba, localización mexicana v19 con Odoo Studio y Field Service integrado en Planeación).
- **Proyecto académico:** *Implementación de Sistemas Integrados*, Universidad Anáhuac Querétaro (Prof. Arturo Vega Armenta; equipo: David Ceballos Mata, Ana Sofía Ruiz Castillo, Luis Alberto Arias Llaguno, Jesús Elías Avila Sauza; fecha: 24/09/2026).
- **Flujo punta a punta demostrado:**
  `Cliente → Solicitud/Ticket → Diagnóstico → Cotización → Asignación de técnico → Visita → Uso de refacciones → Cierre del servicio → Facturación (CFDI 4.0)`
- **Aplicaciones instaladas visibles en el menú principal (20 apps):** `Conversaciones`, `Calendario`, `Actividades pendientes`, `Gestión de Equipos Infratech` *(custom Studio)*, `Contactos`, `CRM`, `Ventas`, `Tableros`, `Facturación`, `Proyectos`, `Registro de horas`, `Planeación`, `Soporte al cliente`, `Sitio web`, `Compras`, `Inventario`, `Código de barras`, `Empleados`, `Aplicaciones` y `Ajustes`.

> **Brecha relevante frente a este repositorio (`Odoo 18 Community`):** La prueba se ejecutó sobre Odoo Enterprise (Plan Personalizado). En Odoo Community no vienen incluidos de forma nativa **Odoo Studio**, **Helpdesk**, **Planning / Servicio externo** ni la versión Enterprise de **Accounting**; para replicarlos en este repo se requerirán módulos de terceros (p. ej. OCA) o desarrollo propio en `addons/`.

> **Nota sobre capturas de evidencia:** Varios valores del reporte provienen únicamente de capturas embebidas con baja resolución nativa (`250–610 px` de ancho). Los dígitos o textos parcialmente legibles se señalan explícitamente con `~` o nota aclaratoria; no se infirieron datos no visibles.

---

## 2. Resumen de Módulos Implementados y Dificultad

| Necesidad del negocio | Módulo Odoo | Dificultad observada | Integraciones validadas |
| :--- | :--- | :---: | :--- |
| Administración de clientes y oportunidades | **CRM** | Baja | Embudo hacia Ventas |
| Cotizaciones y órdenes de servicio | **Sales (Ventas)** | Media | Recibe horas y traslados desde Planeación; alimenta Facturación |
| Solicitudes, incidencias y garantías | **Helpdesk (Soporte al cliente)** | Baja | Cola centralizada de incidencias por prioridad y técnico |
| Visitas en instalaciones del cliente | **Servicio externo** *(en Planeación)* | Media | Genera líneas de traslado y horas directo en orden de venta |
| Programación y asignación de técnicos | **Planning (Planeación)** | Media | Vinculado con Empleados, Materiales y Timesheets |
| Control de horas trabajadas y facturables | **Timesheets (Registro de horas)** | Media | Liga horas a proyectos, tareas y órdenes de venta |
| Control de refacciones y materiales | **Inventory (Inventario)** | Baja | Actualización automática de stock al validar recepciones |
| Abastecimiento a proveedores | **Purchase (Compras)** | Baja | Genera recepción automática (`WH/IN/...`) que actualiza Inventory |
| Facturación electrónica SAT (CFDI 4.0) | **Accounting (Facturación)** | Alta | Toma conceptos desde orden de venta sin recaptura; timbrado PAC |
| Campos técnicos, controles y app de equipos | **Studio** | Media | Extensiones en Productos, Compras, app propia, automatización y aprobación |

---

## 3. Detalle por Módulo: Campos, Configuración y Datos Capturados

### 3.1 CRM
- **Configuración y campos usados:** Tablero Kanban `Flujo` con 4 etapas (`Nuevo`, `Calificado`, `Propuesta`, `Ganado`), prioridad por estrellas (1 a 3), ingreso esperado, contacto/cliente, vendedor asignado (`Luis Alberto Arias Llaguno`) y actividades.
- **Datos capturados (10 oportunidades):**

| Etapa (total visible) | Oportunidad | Contacto | Monto aprox. (MXN) | Prioridad |
| :--- | :--- | :--- | ---: | :---: |
| **Nuevo** (`$ 305k`) | Cadena de Restaurantes El Fogón *(parcial)* | Mariana Solís *(parcial)* | `~$ 185,000` | ★★☆ |
| **Nuevo** | Hotel Boutique Quinta Real *(parcial)* | Gerardo Ortiz | `~$ 48,000` | ★☆☆ |
| **Nuevo** | Edificio Corporativo Torre Nova | Arq. Valeria Garza *(parcial)* | `~$ 72,000` | ★☆☆ |
| **Calificado** (`$ 245k`) | Panificadora Industrial San José | Patricia Cuevas | `~$ 130,000` | ★★☆ |
| **Calificado** | Supermercados La Canasta | Jorge Hernández | `~$ 115,000` | ★☆☆ |
| **Propuesta** (`~$ 545k`) | Hospital Metropolitano | Ing. Carlos Mendoza | `~$ 450,000` | ★★★ |
| **Propuesta** | Planta Manufacturera Queretana *(parcial)* | Lic. Fernando Rivas | `~$ 95,000` | ★★☆ |
| **Ganado** (`$ 1,110k`) | Laboratorios Farmacéuticos Biosa *(parcial)* | Dra. Claudia Vázquez *(parcial)* | `~$ 280,000` | ★★★ |
| **Ganado** | Centro Logístico Almacenes del Norte | Ing. Roberto Téllez | `~$ 620,000` | ★★★ |
| **Ganado** | Impresora Textil del Bajío *(parcial)* | Ing. Marco/Mario Saldaña *(parcial)* | `$ 210,000` | ★★☆ |

---

### 3.2 Sales (Ventas)
- **Campos configurados:** `Número`, `Fecha de creación`, `Cliente`, `Vendedor`, `Términos de pago` (p. ej. `30 días`, `Inmediato`), `Uso CFDI` (`Gastos en general`), `Forma de pago`, `Política de pago`, `CFDI para público en general`, `Líneas de la orden` (producto, descripción, cantidad, entregado, facturado, unidad, precio unitario, impuesto `16%`, importe).
- **Datos capturados:**
  - **10 cotizaciones/órdenes iniciales (`S00001`–`S00010`)** asignadas a `Luis Alberto Arias Llaguno` (3 en estado `Orden de venta`, 2 en `Cotización enviada`, 5 en `Cotización`), incluyendo:
    - **`S00001`** (`Ing. Carlos Mendoza`): `$ 522,000.00` — `Cotización enviada`.
    - **`S00003`** (`Lic. Fernando Rivas`): 2 líneas con IVA 16%, términos `30 días`, uso `Gastos en general`, subtotal `~$ 95,000.00`, IVA `~$ 15,200.00`, **Total `$ 110,200.00`** — `Cotización enviada` (con envío de PDF por chatter).
    - **`S00006`** (`Patricia Cuevas`): `~$ 150,800.00` — `Cotización`.
    - **`S00009`** (`Gerardo Ortiz`): `~$ 55,680.00` — `Cotización`.
    - **`S00005` / `S00008`** (`Ing. Roberto Téllez`): `~$ 719,200.00` — `Orden de venta`.
    - Resto de clientes listados (`Dra. Claudia Vázquez`, `Ing. Marco/Mario Saldaña`, `Jorge Hernández`, `Arq. Valeria Garza`, `Mariana Solís`) con importes de captura ilegibles por baja resolución.
  - **Orden ligada a servicio de campo — `S00012`** (cliente `FRIGORIFICOS DEL BAJIO`, uso `Gastos en general`, fecha `23 sept`):
    1. `[SER-DIAG-001] Diagnóstico técnico en sitio` — `1.00 Unidades` × `$ 850.00` + 16% = `$ 850.00` *(sin IVA)*
    2. `[SRV-TRASLADO] Cargos por traslado` *(zona metropolitana de Querétaro)* — `1.00 Unidades` × `$ 450.00` + 16% = `$ 450.00`
    3. `Servicio externo` — `0.25 Horas` × `$ 650.00` + 16% = `$ 162.50` *(entregado y facturado desde visita)*

---

### 3.3 Helpdesk (Soporte al cliente)
- **Configuración y campos usados:** Equipo **`Atención al cliente`**, etapas (`Nuevo`, `En progreso`), prioridad (0 a 3 estrellas), `Asignado a`, `Cliente`, `Teléfono`, `Etiquetas`, `Descripción` y tablero de métricas (`Mis tickets`, `Tickets cerrados`, `Tasa de éxito de SLA`).
- **Datos capturados (6 tickets):**
  - **`Fuga de agua en bandeja de condensados - Quirófano 2`** | Prioridad `★★★` | Asignado: `Luis Alberto Arias Llaguno` | Cliente: `Ing. Carlos Mendoza` (`+52 55 4123 8901` aprox.) | Etapa: `En progreso`.
  - **`Falla en transferencia automática (ATS) durante prueba semanal de planta de emergencia`** | Prioridad `★★★` | Asignado: `David Ceballos` | Cliente: `Ing. Roberto Téllez` | Etapa: `En progreso`.
  - **`Ruido anormal por vibración en compresor de Chiller Torre A`** | Prioridad `★★☆` | Asignado: `Ana Sofía` | Cliente: `Arq. Valeria Garza` | Etapa: `En progreso`.
  - 3 tickets adicionales asignados a `Ana Sofía` (cliente `Mariana Solís`, `★★★`, `Nuevo`), `Jesús` (cliente `Patricia Cuevas`, `★★☆`) y `Luis Alberto Arias Llaguno` (cliente `Jorge Hernández`, `☆☆☆`, `Nuevo`) cuyos títulos resultaron ilegibles en la captura de lista.

---

### 3.4 Servicio externo (integrado en Planeación)
- **Opciones activadas en Ajustes (7 configuraciones):**
  1. `Facturación`: activada → proyecto **`Servicio externo`**.
  2. `Cargos por traslado`: activada → producto **`[SRV-TRASLADO] Cargos por traslado`**.
  3. `Productos`: activada (`Oculta los precios en el reporte del cliente`: **desactivada**).
  4. `Hojas de trabajo`: activada (plantillas personalizadas).
  5. `Reporte del cliente`: activada (firma del cliente y envío de copia por correo).
  6. `Geolocalización`: activada (inicio y fin de intervención).
  7. `Cotizaciones`: activada (crear cotizaciones desde intervenciones).
- **Configuración del proyecto `Servicio externo` (sección `Facturación del tiempo`):**
  - `Registro de horas`: **Activada** · `Facturable`: **Activada**.
  - Política operativa: las horas sin vínculo a una línea de orden de venta se registran como **No facturables**.
- **Producto configurado para traslado:**
  - Referencia: **`SRV-TRASLADO`** | Nombre: **`Cargos por traslado`** | Tipo: Servicio (facturación basada en entrega) | Categoría: **`Servicios técnicos`** | Precio de venta: **`$ 450.00 MXN`** (+ `16%` IVA = **`$ 522.00`**) por `Unidades` | Costo interno: **`$ 180.00 MXN`** (combustible y desgaste).
- **Turno / intervención validada:**
  - Título: **`FRIGORIFICOS DEL BAJIO - Técnico`** | Estado: `Borrador → Programado → En progreso → Completado`.
  - Campos llenados: `Recurso` (`José ...`, Técnico de servicio), `Función` (`Técnico`), `Cliente` (`FRIGORIFICOS DEL BAJIO`), `Hoja de trabajo` (`Instalación CONGELADOR`), `Orden de venta` (`S00012 - Servicio externo`), `Bajo garantía` (`False`), `Empresa` (`Infratech Soluciones`).

---

### 3.5 Planning (Asignación de Personal)
- **Vistas evaluadas:** Gantt semanal y mensual (con barras de ocupación), Calendario mensual y Tablero Kanban.
- **Recursos en vista `Materiales` (5 registros):** `Cámara Termográfica Industrial` (resp. `Sofía Garza`), `Kit ...` *(parcial, resp. `Marco Rivas`)*, 1 recurso adicional *(resp. `Luis Hernández`)*, `Van de Servicio #1` (resp. `Marco Rivas`) y `Van de Servicio #2`.
- **Directorio de `Empleados` (9 fichas en 3 departamentos: `Administración`, `Operaciones`, `Research & Development`):**
  - **6 empleados propios de Infratech:** `Andrea Torres` (Inventarios), `Carlos Mendoza` (Compras/Ventas), `José Pérez`, `Luis Hernández` (Técnico de Campo), `Marco Rivas` (Técnico), `Sofía Garza` (Técnico Especialista).
  - **3 fichas demo de Odoo:** `Michael Williams` y 2 registros demo adicionales con fotografía.

---

### 3.6 Timesheets (Registro de horas)
- **Campos del formulario `Nuevo registro`:** `Proyecto` (p. ej. `Servicio Externo`), `Tarea` (p. ej. `Mantenimiento Preventivo`), `Artículo de la orden de venta` (p. ej. `No facturable`), `Descripción`, `Empleado`, `Fecha` (`24 sept`), `Tiempo utilizado`.
- **Vistas y reportes configurados:** Cuadrícula semanal, Tabla, Calendario y reportes pivote (`Por empleado`, `Por proyecto`, `Por tarea`, `Por tipo de facturación`).
- **Proyectos y tareas visibles en reportes (sept–oct 2026):**
  - Proyecto **`Interno`** (10 tareas, entre ellas `Gestión de Inventarios` y `Facturación y Cierre de Órdenes`).
  - Proyecto **`Servicio Externo`** (tareas `Mantenimiento Preventivo`, `Ninguno`, entre otras).
- **Horas por empleado (reporte pivote sept–oct 2026):**
  - `Andrea Torres`: `8h` (sept) + `2h` (oct) = **`10h`**
  - `Carlos Mendoza`: `6h 30min` (sept) + `2h` (oct) = **`8h 30min`**
  - `José Pérez`: `6h 15min` (sept) = **`6h 15min`**
  - `Luis Hernández`: `~20h–30h 30min` *(dígito inicial borroso)* (sept) + `2h` (oct)
  - `Marco Rivas`: `~4xh` (sept) + `12h` (oct)
  - `Sofía Garza`: `~30h` (sept) + `12h` (oct) = **`42h`**
  - Total confirmado de **octubre 2026: `30h`** (septiembre 2026: `~11xh 15min`).

---

### 3.7 Inventory (Inventario)
- **Configuración:** Categorías configuradas: `Consumibles` (3), `Material eléctrico` (2), `Refacciones HVAC` (4), `Refacciones eléctricas` (3), `Refacciones mecánicas` (2) y `Servicios técnicos` (1). Ubicación de almacén: `WH/Existencias`.
- **Movimientos iniciales (`22/09/2026`):** 14 ajustes de inventario desde `Inventory adjustment` → `WH/Existencias`, referencia `Cantidad de producto actualizada (Ana Sofía)`, estado `Hecho`.
- **Catálogo y evolución de existencias (antes y después de compra `P00001` / recepción `WH/IN/00001`):**

| Producto | Inicial | Final | Unidad | Costo unit. (MXN) | Valor final (MXN) |
| :--- | ---: | ---: | :--- | ---: | ---: |
| Banda de transmisión A-42 | 4.00 | 4.00 | Unidades | $ 210.00 | $ 840.00 |
| Cable eléctrico industrial 10 AWG | 35.00 | 35.00 | m | ~$ 27.00 | ~$ 945.00 |
| Cable eléctrico industrial 12 AWG | 50.00 | 50.00 | m | $ 18.00 | $ 900.00 |
| Contactor eléctrico 32A | 5.00 | 5.00 | Unidades | $ 280.00 | $ 1,400.00 |
| Filtro HVAC 20x20 | 8.00 | 8.00 | Unidades | $ 120.00 | $ 960.00 |
| Fusible industrial 30A | 10.00 | 10.00 | Unidades | ~$ 55–65 | ~$ 550–650 |
| Interruptor termomagnético 40A | 6.00 | 6.00 | Unidades | $ 190.00 | $ 1,140.00 |
| Kit de limpieza HVAC | 5.00 | 5.00 | Unidades | $ 220.00 | $ 1,100.00 |
| Lubricante industrial 1L | 7.00 | 7.00 | Unidades | $ 140.00 | $ 980.00 |
| Mano de obra técnica especializada *(alta posterior)* | — | 0.00 | Horas | ~$ 200–280 | $ 0.00 |
| **Motor de ventilador 1/4 HP** | 2.00 | **7.00** *(+5)* | Unidades | $ 1,250.00 | $ 8,750.00 |
| **Relevador térmico** | 3.00 | **13.00** *(+10)* | Unidades | $ 420.00 | $ 5,460.00 |
| Rodamiento industrial 6204 | 6.00 | 6.00 | Unidades | $ 160.00 | $ 960.00 |
| Sensor de temperatura | 4.00 | 4.00 | Unidades | $ 300.00 | $ 1,200.00 |
| **Termostato digital** | 3.00 | **8.00** *(+5)* | Unidades | $ 650.00 | $ 5,200.00 |
| **Total (14 → 15 ítems)** | **148.00** | **168.00** | — | — | **~$ 30,4xx.00** *(+$ 13,700)* |

---

### 3.8 Purchase (Compras)
- **Proveedor creado:** **`Refacciones Industriales del Bajío`**.
- **Campos estándar utilizados:** `Proveedor`, `Referencia de proveedor`, `Términos de pago` (`30 días`), `Fecha límite de la orden`, `Entrega esperada`, `Entregar a` (`Infratech Soluciones: Recepciones`), `Impuestos excl.` (`16%`), `Estado de entrega`.
- **Órdenes registradas:**
  - **`P00001`** (estado `Orden de compra`, `Recibido totalmente`):
    - `5` × `Motor de ventilador 1/4 HP` a `$ 1,250.00` = `$ 6,250.00`
    - `10` × `Relevador térmico` a `$ 420.00` = `$ 4,200.00`
    - `5` × `Termostato digital` a `$ 650.00` = `$ 3,250.00`
    - **Subtotal:** `$ 13,700.00` · **IVA 16%:** `$ 2,192.00` · **Total:** `$ 15,892.00`.
    - **Recepción automática:** **`WH/IN/00001`** validada en estado `Hecho` (`22 sept`), actualizando el stock de los 3 artículos sin ajuste manual.
  - **`P00002`**: reemplazo urgente de motor detectado en campo; utilizada para probar el flujo de aprobación de Studio (sección 3.10).

---

### 3.9 Accounting / Facturación (Localización Mexicana CFDI 4.0)
- **Configuración fiscal (entorno de pruebas SAT):**
  - **PAC:** `Solución Factible` · Modo **`Prueba`: Activado**.
  - **Régimen fiscal:** `General de Ley Personas Morales` · **Serie factura global:** `GINV/`.
  - **Certificados CSD de prueba SAT:** `CSD prueba SAT` + `Llave CSD prueba SAT` (RFC emisor de prueba SAT: **`EKU9003173C9`**, asunto `ESCUELA KEMPER ... SA DE CV`).
  - **IVA:** registrado con base en flujo de efectivo (pago), nativo de localización MX.
- **Claves SAT configuradas:**
  - **Clave UNSPSC (productos/servicios):** **`72151207`** (*Instalación y mantenimiento de sistemas de aire acondicionado, enfriamiento y calefacción*).
  - **Claves de unidad SAT:** **`H87`** (Unidades) y **`LH`** (Horas).
  - **Objeto de impuesto:** **`02`**.
- **Cliente fiscal configurado:**
  - **`FRIGORIFICOS DEL BAJIO`** · `Av. de la Luz 1500, C.P. 76120, Querétaro (MX), México` · Régimen: `General de Ley Personas Morales` · RFC: `FBA150310A...` *(últimos caracteres parcialmente borrosos en captura)*.
- **Factura emitida (`INV/2026/00001`):**
  - **Fecha:** `23/09/2026` · **Origen/Referencia:** `S00012` · **Moneda:** `MXN`.
  - **Uso CFDI:** `G03 - Gastos en general` · **Forma de pago:** `03 - Transferencia electrónica de fondos` · **Método de pago:** `PUE`.
  - **Conceptos (desde `S00012` sin recaptura):** `[SER-DIAG-001]` (`$ 850.00`) + `[SRV-TRASLADO]` (`$ 450.00`) + `Servicio externo` `0.25 h` (`$ 162.50`).
  - **Subtotal:** `$ 1,462.50 MXN` · **IVA 16%:** `$ 234.00 MXN` · **Total:** **`$ 1,696.50 MXN`** (*Mil seiscientos noventa y seis pesos 50/100 M.N.*).

---

### 3.10 Odoo Studio: Campos Personalizados, App Propia y Automatizaciones

#### A. Pestaña `Información técnica` en Productos/Servicios (`Inventario > Productos`)
Agregada al formulario de producto y 4 columnas incorporadas a la vista lista de `Servicios` (9 servicios registrados, p. ej. `Instalación eléctrica especializada`, `Instalación de aire acondicionado`, `Mantenimiento preventivo HVAC`, `Diagnóstico ...`):

| Campo personalizado | Tipo | Ejemplo capturado (`[SER-INST-ELEC-001]`) | Otros valores vistos |
| :--- | :--- | :--- | :--- |
| **Marca** *(en lista)* | Texto | `Schneider Electric` | `Siemens` |
| **Modelo** *(en lista)* | Texto | `EasyPact ...100` | — |
| **Número de serie** | Texto | Código alfanumérico *(ilegible en captura)* | — |
| **Tipo de equipo** *(en lista)* | Selección | `Equipo eléctrico` | `Aire acondicionado` |
| **Tipo de mantenimiento** *(en lista)* | Selección | `Instalación` | `Preventivo`, `Correctivo`, `Diagnóstico` |
| **Diagnóstico técnico** | Texto multilínea | *"Instalación realizada correctamente. Se verificaron conexiones, protecciones y funcionamiento general del equipo."* | — |
| **Próximo mantenimiento** | Fecha | `20 sept 2027` | — |

#### B. Pestaña `Control interno` en Compras (`Órdenes de compra`)
| Campo personalizado | Tipo | Valor en `P00001` | Valor en `P00002` |
| :--- | :--- | :--- | :--- |
| **Urgencia de compra** | Selección | `Alta` | `Alta` |
| **Motivo de compra** | Texto multilínea | *"Reabastecimiento de refacciones críticas para servicios de mantenimiento preventivo y correctivo."* | Reemplazo urgente de motor en campo |
| **Área solicitante** | Selección | `Mantenimiento` | `Mantenimiento` |
| **Tipo de material** | Selección | `HVAC` | `Consumible` |
| **Fecha requerida** | Fecha | `25 sept` | `25 sept` |
| **Compra por stock crítico** | Booleano | Activada (`True`) | Activada (`True`) |

#### C. Aplicación personalizada `Gestión de Equipos Infratech`
- **Flujo de estados (`X Studio Stage`, vista Kanban):** `Operativo` → `Requiere mantenimiento` → `En reparación` → `Fuera de servicio`.
- **Campos creados en el modelo `Equipos`:** `Fecha de instalación` (Date), `Técnico responsable` (Relacional), `Etiquetas` (Many2many), `Marca` (Char), `Modelo` (Char), `Número de serie` (Char), `Ubicación del equipo` (Char), `Tipo de equipo` (Selection), `Último mantenimiento` (Date), `Próximo mantenimiento` (Date), `Garantía vigente` (Boolean), `Fin de garantía` (Date), `Observaciones técnicas` (Text) + campo de fotografía del equipo.
- **Datos capturados:** 4 equipos (1 por cada estado en Kanban). Registro detallado en captura: **`Tablero eléctrico principal`** (estado `Requiere mantenimiento`, `Marca: Schneider Electric`, `Modelo: EasyPact ...100`, `Tipo de equipo: Equipo eléctrico`, `Garantía vigente: False`).

#### D. Automatizaciones y Controles (Studio)
1. **Generación automática de actividad de mantenimiento:**
   - **Disparador:** cambio de estado del equipo de `Operativo` → `Requiere mantenimiento` (`X Studio Stage`).
   - **Acción validada en `Tablero eléctrico principal`:** creó automáticamente una actividad `Actividades pendientes` con vencimiento al día siguiente (`Mañana`), asignada a `Luis Alberto`, con mensaje: *"Revisar el equipo y programar la visita de mantenimiento correspondiente."*
2. **Flujo de aprobación en Compras:**
   - **Regla:** paso de aprobación sobre la confirmación de orden de compra condicionado a `Urgencia de compra = Alta`, vinculado a usuario aprobador y grupo de administración de Compras.
   - **Validación en `P00002`:** exigió autorización antes de confirmar y registró `@Ana Sofía, Aprobado 👍` en el chatter al pasar a `Orden de compra`.

---

## 4. Hallazgos Clave, Riesgos y Viabilidad

### Hallazgos críticos observados en la prueba
1. **Cambio de arquitectura entre versiones:** En abril de 2026 Odoo retiró la aplicación independiente *Field Service* e integró sus funciones dentro de **Planeación**, dejando desactualizada documentación previa. Obliga a presupuestar recapacitación y revisión de personalizaciones en cada actualización.
2. **Roles y permisos en campo:** Con el nivel mínimo de Ventas, el técnico no pudo cerrar su visita ni generar líneas facturables (error de regla **`Personal Order Lines`**), exigiendo acceso a todos los documentos de Ventas o reglas de acceso personalizadas. Por el contrario, operar con todos como administradores provocó **duplicación de registros**.
3. **Integración real sin recaptura:** La visita técnica alimentó directamente `S00012` y la factura `INV/2026/00001` (diagnóstico, traslado y 0.25 h de servicio), y la recepción `WH/IN/00001` actualizó automáticamente el inventario en `Inventory`.
4. **Propagación de errores por calidad de datos:** Al estar integrados los módulos, un dato maestro incompleto, una clave SAT faltante o una salida de refacción sin registrar se propaga a existencias, costos y rechazos de CFDI.
5. **Riesgo de sobre-personalización en Studio:** Aunque Studio cubrió necesidades específicas sin código, crear campos/vistas sin gobierno genera deuda técnica y complica migraciones.

### Limitaciones relevantes para el negocio
- **Conectividad en campo:** Dependencia de internet en cuartos de máquinas, sótanos o cámaras frías.
- **Disciplina operativa:** Timesheets, inventario y triggers de automatización dependen de que el técnico registre horas, vincule órdenes de venta y actualice estados a tiempo.
- **Rigidez comercial en obra abierta:** Cambios o imprevistos en sitio requieren modificar manualmente la orden de venta o emitir cotizaciones complementarias.
- **Costos y requisitos externos de CFDI 4.0:** Requiere tramitar/renovar **CSD** ante el SAT, contratar un **PAC** externo y poblar claves SAT y datos fiscales de todo el catálogo y cartera antes de salir a producción.
- **Helpdesk es reactivo:** Gestiona incidencias ya ocurridas, no sustituye un planificador automático de mantenimiento preventivo.

### Estrategia de implementación, roles y costos (referencia del reporte)
- **5 roles definidos:** Dirección, Ventas y coordinación de servicio, Técnicos de campo, Almacén y compras, y Contabilidad.
- **Implementación en 6 fases:**
  1. *Preparación y datos* (BD de pruebas, limpieza/importación masiva XLSX/CSV con claves SAT, matriz de permisos, CSD y PAC).
  2. *Ciclo comercial y atención* (CRM, Ventas, Soporte, Facturación).
  3. *Operación de campo piloto* (Planeación/Servicio externo, Registro de horas, Inventario con grupo piloto de técnicos).
  4. *Abastecimiento* (Compras integrado a Inventario).
  5. *Personalización y automatización* (Studio, `Gestión de Equipos Infratech`, reglas documentadas).
  6. *Despliegue y estabilización* (capacitación general y salida a producción).
- **Licenciamiento de referencia (Odoo Enterprise):** Plan **Personalizado** (requerido por Studio y automatizaciones) a **$330 MXN/usuario/mes + IVA** (promoción primeros 12 meses; tarifa de referencia **$410 MXN/usuario/mes**), evaluado siempre bajo **TCO** (sumando PAC, migración, consultoría, capacitación y soporte).

### Recomendación final del reporte
**Sí se recomienda implementar Odoo (de forma condicionada)** porque conecta la operación en campo con la facturación CFDI 4.0 sin recaptura y cubre el giro mediante configuración estándar y Studio.

**Condiciones indispensables:** depurar datos maestros/fiscales antes de arrancar, diseñar matriz de permisos desde el inicio y mantener BD de pruebas separada.

**No se recomienda en dos escenarios:**
1. Si la mayoría del trabajo en campo ocurre sin conectividad y las pruebas confirman que el flujo móvil falla offline.
2. Si la empresa no asigna un responsable de datos maestros ni asesoría fiscal durante la implementación.
