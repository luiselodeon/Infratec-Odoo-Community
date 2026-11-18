# Prueba Piloto de Migración de Datos — Odoo 18 Community (`infratec`)

Guía práctica para ejecutar una **migración piloto controlada** con un subconjunto mínimo y exacto de datos de [hallazgos.md](hallazgos.md) sobre la base de datos `infratec` actual, validar qué funciona y qué falla en **Odoo 18 Community**, y corregir el mapeo antes de migrar el resto del catálogo y la operación.

---

## 1. Objetivo y Alcance de la Prueba Piloto

- **Propósito:** Probar de punta a punta el formato real de importación de Odoo 18 Community (nombres de campos, unidades de medida, impuestos `16%`, ubicación de almacén, etapas CRM y cálculo de ventas/facturación) sin arriesgar la base de datos ni perder tiempo limpiando decenas de registros si algo falla.
- **Alcance:** Solo datos del **Bloque A** de [guia_migracion_datos.md](guia_migracion_datos.md) que:
  1. Ya tienen tablas creadas en `infratec` (no requieren instalar módulos nuevos todavía).
  2. Tienen cifras **100% exactas** en [hallazgos.md](hallazgos.md) (sin valores borrosos ni `~`).
  3. Reproducen el flujo completo validado en la evaluación (`Cliente → Refacciones/Stock → CRM → Orden S00012 → Factura $1,696.50 MXN`).

---

## 2. Paso 0: Crear Punto de Retorno (Antes de Tocar Nada)

Antes de importar cualquier dato de prueba, guarda un respaldo limpio del estado actual para poder revertir si la prueba falla o deja registros sucios:

```bash
docker compose exec -T db pg_dump -U odoo -d infratec --clean --if-exists > db_dump/pre_piloto_backup.sql
```

> **Cómo revertir si la prueba sale mal:**
> Si necesitas deshacer los cambios del piloto sin borrar volúmenes a ciegas, restaura `pre_piloto_backup.sql` deteniendo `web`, recargando la BD en `db` y levantando `web` de nuevo:
> ```bash
> docker compose stop web
> docker compose exec -T db psql -U odoo -d infratec < db_dump/pre_piloto_backup.sql
> docker compose start web
> ```
> *(Elimina `db_dump/pre_piloto_backup.sql` cuando termines y no lo subas a Git; el snapshot oficial del repo es `db_dump/init.sql`.)*

---

## 3. Set Mínimo de Datos para el Piloto

Este lote de prueba contiene únicamente **14 registros maestros/transaccionales** en orden estricto de dependencia:

| Orden | Modelo Odoo | Cantidad | Registros exactos incluidos en el piloto | Qué valida |
| :---: | :--- | :---: | :--- | :--- |
| 1 | `res.company` | 1 | Actualizar `My Company` → `Infratech Soluciones` | Moneda `MXN` y nombre fiscal base |
| 2 | `product.category` | 2 | `Refacciones HVAC`, `Servicios técnicos` | Jerarquía de categorías |
| 3 | `res.partner` | 3 | `FRIGORIFICOS DEL BAJIO`, `Impresora Textil del Bajío` (contacto `Ing. Marco Saldaña`), `Refacciones Industriales del Bajío` | Clientes, contactos y proveedores |
| 4 | `product.template` | 5 | `Motor de ventilador 1/4 HP` (`$1,250` costo), `Termostato digital` (`$650` costo), `[SER-DIAG-001] Diagnóstico técnico en sitio` (`$850` venta), `[SRV-TRASLADO] Cargos por traslado` (`$450` venta / `$180` costo), `Servicio externo` (`$650/h` venta) | Diferencia Odoo 18 entre almacenable (`is_storable`) y servicio, UoM (`Unidades` vs `Horas`) e IVA `16%` |
| 5 | `stock.quant` | 2 | `Motor de ventilador 1/4 HP` (`2.00`), `Termostato digital` (`3.00`) en `WH/Existencias` | Carga de inventario inicial sin duplicar |
| 6 | `crm.lead` | 1 | `Impresora Textil del Bajío` — etapa `Ganado`, ingreso `$210,000.00`, prioridad `2` | Mapeo con las 4 etapas `crm_stage` existentes |
| 7 | `sale.order` | 1 | Orden `S00012` para `FRIGORIFICOS DEL BAJIO` (`2026-09-23`) con las 3 líneas de servicio | Cálculo exacto: Subtotal `$1,462.50`, IVA `$234.00`, Total `$1,696.50 MXN` |

> **Nota sobre el RFC de `FRIGORIFICOS DEL BAJIO`:** En `hallazgos.md` el RFC aparece truncado (`FBA150310A...`). En el piloto déjalo vacío (o usa un RFC genérico de prueba) para comprobar si `l10n_mx` bloquea o permite confirmar la factura en borrador sin `l10n_mx_edi`.

---

## 4. Ejecución Paso a Paso (Importación CSV con Botón "Probar")

Se recomienda ejecutar el piloto mediante la herramienta nativa **Importar registros** de Odoo (`Favoritos > Importar registros`), porque incluye el botón **`Probar`** que valida tipos, relaciones e idiomas **sin escribir en la base de datos**.

### Paso 1: Configurar compañía e idioma de sesión (UI)
1. Inicia sesión en `http://localhost:8069`.
2. Ve a `Ajustes > Empresas > My Company` y cámbiale el nombre a **`Infratech Soluciones`** (verifica país **México** y moneda **MXN**).
3. Anota en qué idioma está tu usuario (`es_MX` o `en_US`), porque los nombres de UoM (`Unidades` vs `Units`, `Horas` vs `Hours`) y etapas (`Ganado` vs `Won`) dependen del idioma activo al importar por CSV.

### Paso 2: Importar Categorías (`Inventario > Configuración > Categorías de productos`)
Guarda un CSV (`01_categorias.csv`) e impórtalo con **`Probar`** → **`Importar`**:
```csv
name,parent_id
Refacciones HVAC,All
Servicios técnicos,All
```

### Paso 3: Importar Contactos (`Contactos > Favoritos > Importar registros`)
Guarda `02_contactos.csv` (ajusta `country_id` / `state_id` según lo que sugiera el autocompletado del importador si tu interfaz está en inglés o español):
```csv
name,is_company,street,zip,city,state_id,country_id,supplier_rank,customer_rank
FRIGORIFICOS DEL BAJIO,True,Av. de la Luz 1500,76120,Querétaro,Querétaro (MX),México,0,1
Impresora Textil del Bajío,True,,,,Querétaro (MX),México,0,1
Refacciones Industriales del Bajío,True,,,,Querétaro (MX),México,1,0
```
*(Opcional: crear manualmente o en una segunda línea el contacto hijo `Ing. Marco Saldaña` ligado a `Impresora Textil del Bajío` para probar relación empresa-contacto.)*

### Paso 4: Importar Productos y Servicios (`Ventas > Productos > Productos > Importar registros`)
Guarda `03_productos.csv`. **Atención al cambio de Odoo 18:** los productos almacenables usan `type=consu` + `is_storable=True` (en versiones anteriores era `type=product`).
```csv
default_code,name,type,is_storable,categ_id,uom_id,uom_po_id,list_price,standard_price
,Motor de ventilador 1/4 HP,consu,True,Refacciones HVAC,Unidades,Unidades,0,1250
,Termostato digital,consu,True,Refacciones HVAC,Unidades,Unidades,0,650
SER-DIAG-001,Diagnóstico técnico en sitio,service,False,Servicios técnicos,Unidades,Unidades,850,0
SRV-TRASLADO,Cargos por traslado,service,False,Servicios técnicos,Unidades,Unidades,450,180
,Servicio externo,service,False,Servicios técnicos,Horas,Horas,650,0
```
- **Verificación clave tras importar:** abre `Motor de ventilador 1/4 HP` y confirma que tenga **Rastrear inventario** activado y el impuesto de cliente **`16%`** asignado (si no se asigna por defecto, agrega la columna `taxes_id` mapeada al impuesto `16%` de ventas).

### Paso 5: Importar Inventario Inicial (`Inventario > Operaciones > Ajustes de inventario > Importar`)
Guarda `04_inventario_inicial.csv`:
```csv
location_id,product_id,inventory_quantity
WH/Existencias,Motor de ventilador 1/4 HP,2
WH/Existencias,Termostato digital,3
```
- Después de importar, haz clic en **Aplicar** en el ajuste de inventario y verifica que las cantidades disponibles queden en `2.00` y `3.00`.

### Paso 6: Importar Oportunidad CRM (`CRM > Ventas > Mi flujo > Importar`)
Guarda `05_crm_piloto.csv`:
```csv
name,partner_id,stage_id,expected_revenue,priority
Impresora Textil del Bajío,Impresora Textil del Bajío,Ganado,210000,2
```

### Paso 7: Importar Orden de Venta `S00012` y Probar Facturación (`Ventas > Órdenes > Cotizaciones > Importar`)
Guarda `06_venta_piloto.csv` (una fila de cabecera + filas de detalle en el formato estándar de Odoo para órdenes multi-línea):
```csv
name,partner_id,date_order,order_line/product_id,order_line/product_uom_qty,order_line/price_unit
S00012,FRIGORIFICOS DEL BAJIO,2026-09-23 12:00:00,[SER-DIAG-001] Diagnóstico técnico en sitio,1,850
,,,[SRV-TRASLADO] Cargos por traslado,1,450
,,,Servicio externo,0.25,650
```
1. Ejecuta **`Probar`** y luego **`Importar`**.
2. Abre `S00012`, verifica que las líneas tengan impuesto **`16%`** y que los totales sean exactamente:
   - Base imponible: **`$ 1,462.50`**
   - IVA 16%: **`$ 234.00`**
   - Total: **`$ 1,696.50`**
3. Haz clic en **Confirmar** y luego en **Crear factura** (factura regular) para validar el paso a Contabilidad (`account.move`).

---

## 5. Bitácora de Resultados: Qué Funcionó y Qué No Funcionó

Llena esta tabla al terminar el piloto. Con base en las fallas detectadas aquí se corrige la plantilla antes de la migración completa:

| Prueba | Resultado (`OK` / `Falló`) | Error o comportamiento observado | Ajuste requerido antes de migrar todo |
| :--- | :---: | :--- | :--- |
| Importación de categorías (`01`) | `[ ]` | | |
| Importación de clientes/proveedor y estado `Querétaro` (`02`) | `[ ]` | | |
| Mapeo `type=consu` + `is_storable=True` en productos (`03`) | `[ ]` | | |
| Resolución de UoM (`Unidades` / `Horas`) según idioma (`03`) | `[ ]` | | |
| Asignación automática de impuesto `16%` de venta (sin duplicar con los de compra) | `[ ]` | | |
| Aplicación de ajuste en `WH/Existencias` (`04`) | `[ ]` | | |
| Etapa `Ganado` y prioridad `2` en CRM (`05`) | `[ ]` | | |
| Importación multi-línea de `S00012` y total `$1,696.50` (`06`) | `[ ]` | | |
| Confirmación de orden y creación de factura en `l10n_mx` | `[ ]` | | |

### Errores frecuentes en Odoo 18 al importar CSV (y cómo resolverlos)
- **`No se encontró registro coincidente para Unidad de medida 'Unidades'`:** cambia temporalmente tu usuario a Español (MX) o usa `Units` / `Hours` en el CSV.
- **`Múltiples impuestos encontrados para '16%'`:** en `infratec` existen dos impuestos llamados `16%` (id `12` de venta y id `22` de compra). Si el importador marca ambigüedad, asigna el impuesto por ID externo o en la configuración por defecto de Contabilidad antes de importar.
- **`El campo 'type' no acepta el valor 'product'`:** confirma que usas `consu` junto con `is_storable=True`.
- **Error de fecha en `date_order`:** usar formato ISO `YYYY-MM-DD HH:MM:SS`.

---

## 6. Decisión Post-Piloto: ¿Cuándo Pasar a la Migración Completa?

1. **Si las 9 filas de la tabla de validación quedan en `OK`:**
   - Conserva las plantillas CSV ya depuradas (o conviértelas en un **Seed Module** en `addons/` con `<data noupdate="1">` si el equipo quiere carga automática por código).
   - Procede con el resto del **Bloque A** de [guia_migracion_datos.md](guia_migracion_datos.md) (previa definición de precios faltantes y valores únicos donde `hallazgos.md` tiene rangos `~`).
   - Luego instala los módulos del Paso 1 de [plan_implementacion_modulos.md](plan_implementacion_modulos.md) (`purchase`, `hr`, `project`, `hr_timesheet`, `sale_timesheet`) y ejecuta un segundo mini-piloto para **Bloque B** (`P00001` + `6` empleados + `Servicio Externo`).
2. **Si alguna fila falla:**
   - No continúes con el resto de los datos.
   - Restaura `db_dump/pre_piloto_backup.sql`, corrige el CSV o la configuración detectada y vuelve a correr únicamente la prueba piloto hasta lograr `OK` completo.
3. **Al concluir la prueba exitosa (si se decide conservar los datos piloto):**
   - Exporta el nuevo estado limpio a `db_dump/init.sql` y registra la prueba en `bitacora.md`.
